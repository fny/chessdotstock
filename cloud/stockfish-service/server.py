#!/usr/bin/env python3
"""A queue of Stockfish analyses behind an HTTP API.

A client posts a game (its moves and a number of nodes per position) and gets a job. The job is
cut into chunks of consecutive positions. Each core has one single-threaded Stockfish that takes
chunks from the queue and searches their positions from the last to the first, so that what the
engine learned about a position is still in its memory for the one before.

Everything is in one SQLite file: jobs, chunks, results, and a cache of the positions that were
searched. A chunk whose engine dies goes back to the queue.

Only the standard library and `chess` (python-chess) are needed.
"""

from __future__ import annotations

import hashlib
import hmac
import json
import math
import os
import sqlite3
import subprocess
import threading
import time
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

import chess


def _env_int(name: str, default: int) -> int:
    return int(os.environ.get(name, default))


PORT = _env_int('PORT', 8080)
DB_PATH = os.environ.get('DB_PATH', '/var/lib/stockfish-service/queue.db')
STOCKFISH = os.environ.get('STOCKFISH', '/opt/stockfish/stockfish')
TOKEN_FILE = os.environ.get('TOKEN_FILE', '/etc/stockfish-service/token')
WORKERS = _env_int('WORKERS', os.cpu_count() or 1)
HASH_MB = _env_int('HASH_MB', 64)
# The smallest chunk a game is cut into. With bigger chunks an engine sees more positions in a row
# and learns more from one for the next, with smaller ones the cores are used more evenly.
MIN_CHUNK = _env_int('MIN_CHUNK', 1)
# How many chunks per worker a long game is cut into, for the workers to end at the same time.
CHUNKS_PER_WORKER = 4
MIN_NODES = _env_int('MIN_NODES', 1_000)
MAX_NODES = _env_int('MAX_NODES', 50_000_000)
MAX_MOVES = _env_int('MAX_MOVES', 1_000)
MAX_BODY_BYTES = 512 * 1024
# How many jobs may wait or run at the same time.
MAX_ACTIVE_JOBS = _env_int('MAX_ACTIVE_JOBS', 500)
# How many times a chunk is tried before its job fails.
MAX_ATTEMPTS = 3
# An idle worker stops its engine after this long, to give its memory back. 0 keeps the engines.
ENGINE_IDLE_SECONDS = _env_int('ENGINE_IDLE_SECONDS', 20)
JOB_TTL_SECONDS = _env_int('JOB_TTL_DAYS', 7) * 86400
MAX_WAIT_SECONDS = 60

PRIORITIES = {'interactive': 0, 'bulk': 1}
ACTIVE = ('queued', 'running')


class BadRequest(Exception):
    """A request that the client must change."""


class EngineError(Exception):
    """The engine died, or did not answer in time."""


class Engine:
    """One Stockfish process, started when it is first needed."""

    def __init__(self) -> None:
        self._proc: subprocess.Popen[str] | None = None
        self._write_lock = threading.Lock()
        self.name = ''

    @property
    def is_running(self) -> bool:
        return self._proc is not None and self._proc.poll() is None

    def _send(self, line: str) -> None:
        proc = self._proc
        if proc is None or proc.stdin is None:
            raise EngineError('the engine is not running')
        try:
            with self._write_lock:
                proc.stdin.write(line + '\n')
                proc.stdin.flush()
        except (OSError, ValueError) as error:
            raise EngineError(f'could not write to the engine: {error}') from error

    def _read_until(self, prefix: str, timeout: float) -> list[str]:
        """The lines up to the one that starts with [prefix]. The engine is killed when late."""
        proc = self._proc
        if proc is None or proc.stdout is None:
            raise EngineError('the engine is not running')
        timer = threading.Timer(timeout, proc.kill)
        timer.daemon = True
        timer.start()
        try:
            lines = []
            while True:
                line = proc.stdout.readline()
                if not line:
                    raise EngineError('the engine stopped')
                line = line.strip()
                lines.append(line)
                if line.startswith(prefix):
                    return lines
        finally:
            timer.cancel()

    def start(self) -> None:
        if self.is_running:
            return
        self.kill()
        try:
            self._proc = subprocess.Popen(
                [STOCKFISH],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
                bufsize=1,
            )
        except OSError as error:
            raise EngineError(f'could not start the engine: {error}') from error
        self._send('uci')
        for line in self._read_until('uciok', 30):
            if line.startswith('id name '):
                self.name = line[len('id name ') :]
        self._send('setoption name Threads value 1')
        self._send(f'setoption name Hash value {HASH_MB}')
        self._send('isready')
        self._read_until('readyok', 60)

    def new_game(self, *, chess960: bool) -> None:
        self.start()
        self._send(f'setoption name UCI_Chess960 value {"true" if chess960 else "false"}')
        self._send('ucinewgame')
        self._send('isready')
        self._read_until('readyok', 60)

    def search(self, fen: str, moves: list[str], nodes: int) -> dict[str, object]:
        """The evaluation of the position after [moves], for the side to move."""
        self._send(f'position fen {fen}' + (f' moves {" ".join(moves)}' if moves else ''))
        self._send(f'go nodes {nodes}')
        result: dict[str, object] = {}
        for line in self._read_until('bestmove', 60 + nodes / 100_000):
            if not line.startswith('info ') or ' pv ' not in line or ' score ' not in line:
                continue
            tokens = line.split()
            if 'lowerbound' in tokens or 'upperbound' in tokens:
                continue
            if 'multipv' in tokens and tokens[tokens.index('multipv') + 1] != '1':
                continue
            score = tokens.index('score')
            result = {
                tokens[score + 1]: int(tokens[score + 2]),
                'pv': tokens[tokens.index('pv') + 1 :],
                'depth': int(tokens[tokens.index('depth') + 1]),
                'nodes': int(tokens[tokens.index('nodes') + 1]),
            }
        if not result:
            raise EngineError('the engine gave no evaluation')
        return result

    def stop(self) -> None:
        """Ends the search that is running. Its result is still delivered."""
        try:
            self._send('stop')
        except EngineError:
            pass

    def kill(self) -> None:
        proc, self._proc = self._proc, None
        if proc is None:
            return
        try:
            proc.kill()
            proc.wait(timeout=5)
        except (OSError, subprocess.TimeoutExpired):
            pass
        for stream in (proc.stdin, proc.stdout):
            try:
                if stream is not None:
                    stream.close()
            except OSError:
                pass


def prepare(body: object) -> dict[str, object]:
    """Checks a request for a job and plays its moves."""
    if not isinstance(body, dict):
        raise BadRequest('the body must be a JSON object')
    nodes = body.get('nodes')
    if not isinstance(nodes, int) or isinstance(nodes, bool):
        raise BadRequest('"nodes" must be an integer')
    if not MIN_NODES <= nodes <= MAX_NODES:
        raise BadRequest(f'"nodes" must be from {MIN_NODES} to {MAX_NODES}')
    priority = body.get('priority', 'interactive')
    if priority not in PRIORITIES:
        raise BadRequest(f'"priority" must be one of: {", ".join(PRIORITIES)}')
    chess960 = body.get('chess960', False)
    if not isinstance(chess960, bool):
        raise BadRequest('"chess960" must be true or false')
    moves = body.get('moves', [])
    if isinstance(moves, str):
        moves = moves.split()
    if not isinstance(moves, list) or not all(isinstance(move, str) for move in moves):
        raise BadRequest('"moves" must be a list of moves in UCI notation')
    if len(moves) > MAX_MOVES:
        raise BadRequest(f'a game can have {MAX_MOVES} moves at most')
    fen = body.get('fen') or chess.STARTING_FEN
    if not isinstance(fen, str):
        raise BadRequest('"fen" must be a string')
    try:
        board = chess.Board(fen, chess960=chess960)
    except ValueError as error:
        raise BadRequest(f'"fen" is not a position: {error}') from error
    if not board.is_valid():
        raise BadRequest('"fen" is not a legal position')

    start_fen = board.fen()
    seen: set[str] = set()
    positions = []
    played = []

    def add_position() -> None:
        key = ('960:' if chess960 else '') + board.epd()
        if board.is_checkmate():
            rule: dict[str, object] | None = {'mate': 0, 'pv': []}
        elif board.is_stalemate() or board.is_insufficient_material():
            rule = {'cp': 0, 'pv': []}
        else:
            rule = None
        # What the engine says of a repeated position depends on the game, so it is not shared.
        cacheable = key not in seen and board.halfmove_clock < 80
        seen.add(key)
        positions.append({'key': key, 'rule': rule, 'cacheable': cacheable})

    add_position()
    for index, uci in enumerate(moves):
        try:
            move = board.parse_uci(uci)
        except ValueError as error:
            raise BadRequest(f'move {index + 1} ("{uci[:10]}") is not legal') from error
        played.append(board.uci(move))
        board.push(move)
        add_position()

    key = hashlib.sha256(
        json.dumps([start_fen, played, nodes, chess960]).encode(),
    ).hexdigest()
    return {
        'key': key,
        'nodes': nodes,
        'priority': PRIORITIES[priority],
        'chess960': chess960,
        'fen': start_fen,
        'white_first': start_fen.split()[1] == 'w',
        'moves': played,
        'positions': positions,
    }


class Store:
    """The jobs, their chunks and results, and the cache. Safe to use from many threads."""

    def __init__(self, path: str, *, workers: int) -> None:
        self.workers = workers
        self.engine = ''
        self.busy = 0
        self.changed = threading.Condition(threading.RLock())
        self._searching: dict[str, set[Engine]] = {}
        directory = os.path.dirname(path)
        if directory:
            os.makedirs(directory, exist_ok=True)
        self._db = sqlite3.connect(path, check_same_thread=False, isolation_level=None)
        self._db.row_factory = sqlite3.Row
        self._db.executescript(
            """
            PRAGMA journal_mode = WAL;
            PRAGMA synchronous = NORMAL;
            CREATE TABLE IF NOT EXISTS jobs (
              id TEXT PRIMARY KEY, key TEXT NOT NULL, created REAL NOT NULL, finished REAL,
              priority INTEGER NOT NULL, nodes INTEGER NOT NULL, chess960 INTEGER NOT NULL,
              fen TEXT NOT NULL, white_first INTEGER NOT NULL, moves TEXT NOT NULL,
              total INTEGER NOT NULL, state TEXT NOT NULL, error TEXT);
            CREATE INDEX IF NOT EXISTS jobs_key ON jobs (key);
            CREATE INDEX IF NOT EXISTS jobs_state ON jobs (state);
            CREATE TABLE IF NOT EXISTS positions (
              job_id TEXT NOT NULL, idx INTEGER NOT NULL, key TEXT NOT NULL,
              cacheable INTEGER NOT NULL, result TEXT, source TEXT,
              PRIMARY KEY (job_id, idx));
            CREATE TABLE IF NOT EXISTS chunks (
              job_id TEXT NOT NULL, idx INTEGER NOT NULL, first INTEGER NOT NULL,
              last INTEGER NOT NULL, state TEXT NOT NULL, attempts INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (job_id, idx));
            CREATE INDEX IF NOT EXISTS chunks_state ON chunks (state);
            CREATE TABLE IF NOT EXISTS cache (
              key TEXT NOT NULL, engine TEXT NOT NULL, nodes INTEGER NOT NULL,
              result TEXT NOT NULL, created REAL NOT NULL,
              PRIMARY KEY (key, engine));
            """,
        )
        # The chunks that were running when the server stopped.
        self._db.execute("UPDATE chunks SET state = 'queued' WHERE state = 'running'")
        self.purge()

    def purge(self) -> None:
        """Forgets the jobs that ended long ago. The cache keeps what they found."""
        with self.changed:
            self._purged = time.time()
            old = self._purged - JOB_TTL_SECONDS
            where = "SELECT id FROM jobs WHERE state NOT IN ('queued', 'running') AND finished < ?"
            self._db.execute('BEGIN')
            self._db.execute(f'DELETE FROM positions WHERE job_id IN ({where})', (old,))
            self._db.execute(f'DELETE FROM chunks WHERE job_id IN ({where})', (old,))
            self._db.execute(
                "DELETE FROM jobs WHERE state NOT IN ('queued', 'running') AND finished < ?",
                (old,),
            )
            self._db.execute('COMMIT')

    def create_job(self, prepared: dict[str, object]) -> tuple[str, bool]:
        """The id of the job, and whether it is new."""
        positions: list[dict[str, object]] = prepared['positions']  # type: ignore[assignment]
        nodes: int = prepared['nodes']  # type: ignore[assignment]
        with self.changed:
            if time.time() - self._purged > 3600:
                self.purge()
            existing = self._db.execute(
                "SELECT id FROM jobs WHERE key = ? AND state IN ('queued', 'running', 'done') "
                'ORDER BY created DESC LIMIT 1',
                (prepared['key'],),
            ).fetchone()
            if existing is not None:
                return existing['id'], False
            active = self._db.execute(
                "SELECT COUNT(*) FROM jobs WHERE state IN ('queued', 'running')",
            ).fetchone()[0]
            if active >= MAX_ACTIVE_JOBS:
                raise OverflowError('too many jobs are waiting')

            job_id = uuid.uuid4().hex[:20]
            now = time.time()
            rows = []
            pending = []
            for index, position in enumerate(positions):
                result, source = position['rule'], 'rule'
                if result is None and position['cacheable']:
                    cached = self._db.execute(
                        'SELECT result FROM cache WHERE key = ? AND engine = ? AND nodes >= ?',
                        (position['key'], self.engine, nodes),
                    ).fetchone()
                    if cached is not None:
                        result, source = json.loads(cached['result']), 'cache'
                if result is None:
                    pending.append(index)
                rows.append(
                    (
                        job_id,
                        index,
                        position['key'],
                        int(bool(position['cacheable'])),
                        json.dumps(result) if result is not None else None,
                        source if result is not None else None,
                    ),
                )

            # Runs of positions that follow each other, cut so that one game can use every core.
            size = max(MIN_CHUNK, math.ceil(len(pending) / (self.workers * CHUNKS_PER_WORKER)))
            chunks: list[list[int]] = []
            for index in pending:
                if chunks and chunks[-1][-1] == index - 1 and len(chunks[-1]) < size:
                    chunks[-1].append(index)
                else:
                    chunks.append([index])

            self._db.execute('BEGIN')
            self._db.execute(
                'INSERT INTO jobs (id, key, created, finished, priority, nodes, chess960, fen, '
                'white_first, moves, total, state) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                (
                    job_id,
                    prepared['key'],
                    now,
                    None if pending else now,
                    prepared['priority'],
                    nodes,
                    int(bool(prepared['chess960'])),
                    prepared['fen'],
                    int(bool(prepared['white_first'])),
                    json.dumps(prepared['moves']),
                    len(positions),
                    'queued' if pending else 'done',
                ),
            )
            self._db.executemany('INSERT INTO positions VALUES (?, ?, ?, ?, ?, ?)', rows)
            self._db.executemany(
                "INSERT INTO chunks (job_id, idx, first, last, state) VALUES (?, ?, ?, ?, 'queued')",
                [(job_id, n, chunk[0], chunk[-1]) for n, chunk in enumerate(chunks)],
            )
            self._db.execute('COMMIT')
            self.changed.notify_all()
            print(
                f'job {job_id}: {len(positions)} positions, {len(pending)} to search in '
                f'{len(chunks)} chunks, {nodes} nodes',
                flush=True,
            )
            return job_id, True

    def take_chunk(self, timeout: float | None) -> dict[str, object] | None:
        """The next chunk to search: the jobs that are served the least go first."""
        with self.changed:
            deadline = None if timeout is None else time.monotonic() + timeout
            while True:
                row = self._db.execute(
                    """
                    SELECT c.job_id, c.idx, c.first, c.last, j.nodes, j.chess960, j.fen,
                           j.white_first, j.moves
                    FROM chunks c JOIN jobs j ON j.id = c.job_id
                    WHERE c.state = 'queued' AND j.state IN ('queued', 'running')
                    ORDER BY j.priority,
                      (SELECT COUNT(*) FROM chunks r
                       WHERE r.job_id = c.job_id AND r.state = 'running'),
                      j.created, c.idx DESC
                    LIMIT 1
                    """,
                ).fetchone()
                if row is not None:
                    break
                remaining = None if deadline is None else deadline - time.monotonic()
                if remaining is not None and remaining <= 0:
                    return None
                self.changed.wait(remaining)
            self._db.execute('BEGIN')
            self._db.execute(
                "UPDATE chunks SET state = 'running', attempts = attempts + 1 "
                'WHERE job_id = ? AND idx = ?',
                (row['job_id'], row['idx']),
            )
            self._db.execute(
                "UPDATE jobs SET state = 'running' WHERE id = ? AND state = 'queued'",
                (row['job_id'],),
            )
            self._db.execute('COMMIT')
            self.busy += 1
            todo = [
                r['idx']
                for r in self._db.execute(
                    'SELECT idx FROM positions WHERE job_id = ? AND idx BETWEEN ? AND ? '
                    'AND result IS NULL ORDER BY idx DESC',
                    (row['job_id'], row['first'], row['last']),
                )
            ]
            return {**dict(row), 'moves': json.loads(row['moves']), 'todo': todo}

    def is_active(self, job_id: str) -> bool:
        with self.changed:
            row = self._db.execute('SELECT state FROM jobs WHERE id = ?', (job_id,)).fetchone()
            return row is not None and row['state'] in ACTIVE

    def searching(self, job_id: str, engine: Engine, *, started: bool) -> None:
        """Records which engines work for a job, for a cancellation to stop them."""
        with self.changed:
            engines = self._searching.setdefault(job_id, set())
            if started:
                engines.add(engine)
            else:
                engines.discard(engine)
                if not engines:
                    del self._searching[job_id]

    def set_result(self, chunk: dict[str, object], index: int, result: dict[str, object]) -> None:
        job_id = chunk['job_id']
        encoded = json.dumps(result)
        with self.changed:
            self._db.execute('BEGIN')
            self._db.execute(
                "UPDATE positions SET result = ?, source = 'engine' "
                'WHERE job_id = ? AND idx = ? AND result IS NULL',
                (encoded, job_id, index),
            )
            position = self._db.execute(
                'SELECT key, cacheable FROM positions WHERE job_id = ? AND idx = ?',
                (job_id, index),
            ).fetchone()
            if position['cacheable']:
                self._db.execute(
                    'INSERT INTO cache (key, engine, nodes, result, created) VALUES (?, ?, ?, ?, ?) '
                    'ON CONFLICT (key, engine) DO UPDATE SET nodes = excluded.nodes, '
                    'result = excluded.result, created = excluded.created '
                    'WHERE excluded.nodes >= cache.nodes',
                    (position['key'], self.engine, chunk['nodes'], encoded, time.time()),
                )
            self._finish_if_complete(job_id)
            self._db.execute('COMMIT')
            self.changed.notify_all()

    def _finish_if_complete(self, job_id: object) -> None:
        left = self._db.execute(
            'SELECT COUNT(*) FROM positions WHERE job_id = ? AND result IS NULL',
            (job_id,),
        ).fetchone()[0]
        if left == 0:
            done = self._db.execute(
                "UPDATE jobs SET state = 'done', finished = ? "
                "WHERE id = ? AND state IN ('queued', 'running')",
                (time.time(), job_id),
            )
            if done.rowcount:
                print(f'job {job_id}: done', flush=True)

    def end_chunk(self, chunk: dict[str, object], *, error: str | None) -> None:
        """Marks a chunk as done, or puts it back in the queue after an engine failure."""
        job_id, idx = chunk['job_id'], chunk['idx']
        with self.changed:
            self.busy -= 1
            self._db.execute('BEGIN')
            if error is None:
                self._db.execute(
                    "UPDATE chunks SET state = 'done' WHERE job_id = ? AND idx = ?",
                    (job_id, idx),
                )
            else:
                attempts = self._db.execute(
                    'SELECT attempts FROM chunks WHERE job_id = ? AND idx = ?',
                    (job_id, idx),
                ).fetchone()['attempts']
                retry = attempts < MAX_ATTEMPTS
                self._db.execute(
                    'UPDATE chunks SET state = ? WHERE job_id = ? AND idx = ?',
                    ('queued' if retry else 'failed', job_id, idx),
                )
                if not retry:
                    self._db.execute(
                        "UPDATE jobs SET state = 'failed', finished = ?, error = ? "
                        "WHERE id = ? AND state IN ('queued', 'running')",
                        (time.time(), error, job_id),
                    )
                print(f'job {job_id}: chunk {idx} failed ({error}), retry: {retry}', flush=True)
            self._db.execute('COMMIT')
            self.changed.notify_all()

    def cancel(self, job_id: str) -> bool:
        with self.changed:
            done = self._db.execute(
                "UPDATE jobs SET state = 'cancelled', finished = ? "
                "WHERE id = ? AND state IN ('queued', 'running')",
                (time.time(), job_id),
            )
            for engine in self._searching.get(job_id, ()):
                engine.stop()
            self.changed.notify_all()
            return bool(done.rowcount)

    def job(self, job_id: str) -> dict[str, object] | None:
        with self.changed:
            row = self._db.execute('SELECT * FROM jobs WHERE id = ?', (job_id,)).fetchone()
            if row is None:
                return None
            evals: list[dict[str, object] | None] = []
            for position in self._db.execute(
                'SELECT result, source FROM positions WHERE job_id = ? ORDER BY idx',
                (job_id,),
            ):
                if position['result'] is None:
                    evals.append(None)
                else:
                    evals.append({**json.loads(position['result']), 'source': position['source']})
            return {
                'id': row['id'],
                'state': row['state'],
                'error': row['error'],
                'engine': self.engine,
                'nodes': row['nodes'],
                'total': row['total'],
                'done': sum(1 for e in evals if e is not None),
                'created': row['created'],
                'finished': row['finished'],
                'evals': evals,
            }

    def wait_for_job(self, job_id: str, *, done: int, timeout: float) -> dict[str, object] | None:
        """The job, once more than [done] positions have a result, or it ended, or after [timeout]."""
        with self.changed:
            deadline = time.monotonic() + timeout
            while True:
                job = self.job(job_id)
                if job is None or job['state'] not in ACTIVE or job['done'] > done:  # type: ignore[operator]
                    return job
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    return job
                self.changed.wait(remaining)

    def stats(self) -> dict[str, object]:
        with self.changed:
            jobs = {
                row['state']: row['n']
                for row in self._db.execute('SELECT state, COUNT(*) AS n FROM jobs GROUP BY state')
            }
            chunks = self._db.execute(
                "SELECT COUNT(*) FROM chunks c JOIN jobs j ON j.id = c.job_id "
                "WHERE c.state = 'queued' AND j.state IN ('queued', 'running')",
            ).fetchone()[0]
            cache = self._db.execute('SELECT COUNT(*) FROM cache').fetchone()[0]
            return {
                'engine': self.engine,
                'workers': self.workers,
                'busy': self.busy,
                'queued_chunks': chunks,
                'jobs': jobs,
                'cached_positions': cache,
            }


def work(store: Store) -> None:
    """The loop of one worker: one engine, one chunk at a time."""
    engine = Engine()
    last_job = None
    while True:
        chunk = store.take_chunk(ENGINE_IDLE_SECONDS if ENGINE_IDLE_SECONDS and engine.is_running else None)
        if chunk is None:
            engine.kill()
            continue
        job_id: str = chunk['job_id']  # type: ignore[assignment]
        moves: list[str] = chunk['moves']  # type: ignore[assignment]
        error = None
        try:
            # An engine that goes on with the same game keeps what it learned about it.
            if not engine.is_running or job_id != last_job:
                engine.new_game(chess960=bool(chunk['chess960']))
            last_job = job_id
            store.searching(job_id, engine, started=True)
            for index in chunk['todo']:  # type: ignore[attr-defined]
                if not store.is_active(job_id):
                    break
                result = engine.search(chunk['fen'], moves[:index], chunk['nodes'])  # type: ignore[arg-type]
                if not store.is_active(job_id):
                    break
                # For White, like the evaluations of Lichess.
                white_to_move = bool(chunk['white_first']) == (index % 2 == 0)
                for score in ('cp', 'mate'):
                    if score in result and not white_to_move:
                        result[score] = -result[score]  # type: ignore[operator]
                store.set_result(chunk, index, result)
        except EngineError as failure:
            error = str(failure)
            engine.kill()
        except Exception as failure:  # noqa: BLE001 - a worker must not die
            error = f'{type(failure).__name__}: {failure}'
            engine.kill()
        finally:
            store.searching(job_id, engine, started=False)
            store.end_chunk(chunk, error=error)


def read_token() -> str | None:
    try:
        with open(TOKEN_FILE, encoding='utf-8') as file:
            return file.read().strip() or None
    except OSError:
        return None


class Handler(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    server_version = 'stockfish-service'
    store: Store

    def log_message(self, format: str, *args: object) -> None:  # noqa: A002
        pass

    def _reply(self, status: int, body: object) -> None:
        data = json.dumps(body, separators=(',', ':')).encode()
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _authorized(self) -> bool:
        token = read_token()
        if token is None:
            self._reply(503, {'error': 'the service has no token yet'})
            return False
        given = self.headers.get('Authorization', '')
        if not hmac.compare_digest(given.encode(), f'Bearer {token}'.encode()):
            self._reply(401, {'error': 'a valid token is needed'})
            return False
        return True

    def _job_id(self, path: str) -> str | None:
        parts = path.strip('/').split('/')
        return parts[1] if len(parts) == 2 and parts[0] == 'jobs' else None

    def do_GET(self) -> None:  # noqa: N802
        url = urlparse(self.path)
        if url.path == '/health':
            self._reply(200, {'ok': True})
            return
        if not self._authorized():
            return
        if url.path == '/stats':
            self._reply(200, self.store.stats())
            return
        job_id = self._job_id(url.path)
        if job_id is None:
            self._reply(404, {'error': 'not found'})
            return
        query = parse_qs(url.query)
        try:
            wait = min(float(query.get('wait', ['0'])[0]), MAX_WAIT_SECONDS)
            done = int(query.get('done', ['-1'])[0])
        except ValueError:
            self._reply(400, {'error': '"wait" and "done" must be numbers'})
            return
        if wait > 0:
            job = self.store.wait_for_job(job_id, done=done, timeout=wait)
        else:
            job = self.store.job(job_id)
        if job is None:
            self._reply(404, {'error': 'no such job'})
        else:
            self._reply(200, job)

    def do_POST(self) -> None:  # noqa: N802
        length = int(self.headers.get('Content-Length') or 0)
        if length > MAX_BODY_BYTES:
            self.close_connection = True
            self._reply(413, {'error': 'the request is too big'})
            return
        raw = self.rfile.read(length)
        if not self._authorized():
            return
        if urlparse(self.path).path != '/jobs':
            self._reply(404, {'error': 'not found'})
            return
        try:
            prepared = prepare(json.loads(raw or b'null'))
            job_id, created = self.store.create_job(prepared)
        except (BadRequest, json.JSONDecodeError, UnicodeDecodeError) as error:
            self._reply(400, {'error': str(error)})
            return
        except OverflowError as error:
            self._reply(429, {'error': str(error)})
            return
        self._reply(201 if created else 200, self.store.job(job_id))

    def do_DELETE(self) -> None:  # noqa: N802
        if not self._authorized():
            return
        job_id = self._job_id(urlparse(self.path).path)
        if job_id is None or self.store.job(job_id) is None:
            self._reply(404, {'error': 'no such job'})
            return
        self.store.cancel(job_id)
        self._reply(200, self.store.job(job_id))


class Server(ThreadingHTTPServer):
    daemon_threads = True
    request_queue_size = 128


def serve(port: int = PORT, db_path: str = DB_PATH, workers: int = WORKERS) -> Server:
    """Starts the workers and returns the server, ready for `serve_forever`."""
    store = Store(db_path, workers=workers)
    probe = Engine()
    probe.start()
    store.engine = probe.name
    probe.kill()
    for _ in range(workers):
        threading.Thread(target=work, args=(store,), daemon=True).start()
    handler = type('BoundHandler', (Handler,), {'store': store})
    server = Server(('0.0.0.0', port), handler)
    print(f'{store.engine}: {workers} workers on port {server.server_address[1]}', flush=True)
    return server


if __name__ == '__main__':
    serve().serve_forever()
