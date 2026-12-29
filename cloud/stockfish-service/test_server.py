"""Tests of the service with a real Stockfish.

    STOCKFISH=/path/to/stockfish python3 -m unittest test_server -v
"""

from __future__ import annotations

import json
import os
import stat
import tempfile
import threading
import time
import unittest
import urllib.error
import urllib.request

os.environ.setdefault('HASH_MB', '16')
os.environ.setdefault('ENGINE_IDLE_SECONDS', '2')
os.environ.setdefault('MIN_CHUNK', '2')

import server  # noqa: E402

TOKEN = 'test-token'
NODES = 20_000
# White wins a queen, then the game goes on for a few moves.
QUEEN_UP = 'd2d4 e7e5 d4e5 d8h4 g1f3 h4f2 e1f2 b8c6 b1c3 g8e7'.split()
FOOLS_MATE = 'f2f3 e7e5 g2g4 d8h4'.split()


def has_engine() -> bool:
    return os.path.isfile(server.STOCKFISH) and os.access(server.STOCKFISH, os.X_OK)


class PrepareTest(unittest.TestCase):
    def test_castling_is_written_the_standard_way(self) -> None:
        moves = 'e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 e1h1'.split()
        self.assertEqual(server.prepare({'moves': moves, 'nodes': NODES})['moves'][-1], 'e1g1')

    def test_moves_can_be_one_string(self) -> None:
        prepared = server.prepare({'moves': 'e2e4 e7e5', 'nodes': NODES})
        self.assertEqual(len(prepared['positions']), 3)

    def test_illegal_moves_are_refused(self) -> None:
        for body in (
            {'moves': ['e2e5'], 'nodes': NODES},
            {'moves': ['nonsense'], 'nodes': NODES},
            {'moves': [], 'nodes': 10},
            {'moves': [], 'nodes': '1000000'},
            {'moves': [], 'nodes': NODES, 'fen': 'not a fen'},
            {'moves': [], 'nodes': NODES, 'priority': 'urgent'},
            {'moves': 5, 'nodes': NODES},
            [],
        ):
            with self.subTest(body=body), self.assertRaises(server.BadRequest):
                server.prepare(body)

    def test_finished_positions_need_no_engine(self) -> None:
        prepared = server.prepare({'moves': FOOLS_MATE, 'nodes': NODES})
        self.assertEqual(prepared['positions'][-1]['rule'], {'mate': 0, 'pv': []})
        self.assertIsNone(prepared['positions'][0]['rule'])
        stalemate = server.prepare({'fen': '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1', 'nodes': NODES})
        self.assertEqual(stalemate['positions'][0]['rule'], {'cp': 0, 'pv': []})

    def test_repeated_positions_are_not_shared(self) -> None:
        moves = 'g1f3 g8f6 f3g1 f6g8 g1f3'.split()
        cacheable = [p['cacheable'] for p in server.prepare({'moves': moves, 'nodes': NODES})['positions']]
        self.assertEqual(cacheable, [True, True, True, True, False, False])

    def test_the_same_game_has_the_same_key(self) -> None:
        a = server.prepare({'moves': 'e2e4 e7e5', 'nodes': NODES})
        b = server.prepare({'moves': ['e2e4', 'e7e5'], 'nodes': NODES, 'priority': 'bulk'})
        c = server.prepare({'moves': 'e2e4 e7e5', 'nodes': NODES + 1})
        self.assertEqual(a['key'], b['key'])
        self.assertNotEqual(a['key'], c['key'])


class ServiceCase(unittest.TestCase):
    workers = 4

    def setUp(self) -> None:
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        server.TOKEN_FILE = os.path.join(self.dir.name, 'token')
        with open(server.TOKEN_FILE, 'w', encoding='utf-8') as file:
            file.write(TOKEN + '\n')
        self.db = os.path.join(self.dir.name, 'queue.db')
        self.start()

    def start(self) -> None:
        self.http = server.serve(port=0, db_path=self.db, workers=self.workers)
        self.url = f'http://127.0.0.1:{self.http.server_address[1]}'
        threading.Thread(target=self.http.serve_forever, daemon=True).start()
        self.addCleanup(self.http.server_close)
        self.addCleanup(self.http.shutdown)

    def call(
        self,
        method: str,
        path: str,
        body: object = None,
        token: str | None = TOKEN,
    ) -> tuple[int, dict[str, object]]:
        request = urllib.request.Request(
            self.url + path,
            method=method,
            data=json.dumps(body).encode() if body is not None else None,
            headers={'Authorization': f'Bearer {token}'} if token else {},
        )
        try:
            with urllib.request.urlopen(request, timeout=90) as response:
                return response.status, json.load(response)
        except urllib.error.HTTPError as error:
            return error.code, json.load(error)

    def finish(self, job: dict[str, object]) -> dict[str, object]:
        while job['state'] in server.ACTIVE:
            _, job = self.call('GET', f'/jobs/{job["id"]}?wait=30&done={job["done"]}')
        return job


@unittest.skipUnless(has_engine(), 'set STOCKFISH to a Stockfish binary')
class ServiceTest(ServiceCase):
    def test_a_game_is_analyzed_for_white(self) -> None:
        status, job = self.call('POST', '/jobs', {'moves': QUEEN_UP, 'nodes': NODES})
        self.assertEqual(status, 201)
        self.assertEqual(job['total'], len(QUEEN_UP) + 1)
        job = self.finish(job)
        self.assertEqual(job['state'], 'done')
        self.assertEqual(job['done'], job['total'])
        self.assertIn('Stockfish', job['engine'])
        evals = job['evals']
        self.assertTrue(all(e['source'] == 'engine' and e['pv'] and e['depth'] > 0 for e in evals))
        self.assertLess(abs(evals[0]['cp']), 100)
        # White is a queen up, whoever is to move.
        for index in (7, 8, 9, 10):
            self.assertGreater(evals[index]['cp'], 500, index)

    def test_mates_are_counted_for_white(self) -> None:
        _, job = self.call('POST', '/jobs', {'moves': FOOLS_MATE, 'nodes': NODES})
        evals = self.finish(job)['evals']
        self.assertEqual(evals[4], {'mate': 0, 'pv': [], 'source': 'rule'})
        # Black to move mates in one.
        self.assertEqual(evals[3]['mate'], -1)
        self.assertEqual(evals[3]['pv'][0], 'd8h4')

    def test_the_same_game_is_the_same_job_and_known_positions_are_not_searched_again(self) -> None:
        _, first = self.call('POST', '/jobs', {'moves': QUEEN_UP, 'nodes': NODES})
        status, again = self.call('POST', '/jobs', {'moves': QUEEN_UP, 'nodes': NODES})
        self.assertEqual((status, again['id']), (200, first['id']))
        self.finish(first)

        other = [*QUEEN_UP[:6], 'e1d2']
        status, job = self.call('POST', '/jobs', {'moves': other, 'nodes': NODES})
        self.assertEqual(status, 201)
        self.assertEqual(job['done'], 7)
        sources = [e['source'] for e in self.finish(job)['evals']]
        self.assertEqual(sources, ['cache'] * 7 + ['engine'])

        _, stats = self.call('GET', '/stats')
        self.assertEqual(stats['jobs'], {'done': 2})
        self.assertEqual(stats['busy'], 0)
        self.assertGreaterEqual(stats['cached_positions'], 12)

    def test_a_token_is_needed(self) -> None:
        self.assertEqual(self.call('GET', '/health', token=None), (200, {'ok': True}))
        for token in (None, 'wrong'):
            self.assertEqual(self.call('GET', '/stats', token=token)[0], 401)
            self.assertEqual(self.call('POST', '/jobs', {'moves': [], 'nodes': NODES}, token)[0], 401)
        os.remove(server.TOKEN_FILE)
        self.assertEqual(self.call('GET', '/stats')[0], 503)

    def test_bad_requests(self) -> None:
        status, body = self.call('POST', '/jobs', {'moves': ['e2e5'], 'nodes': NODES})
        self.assertEqual(status, 400)
        self.assertIn('move 1', body['error'])
        self.assertEqual(self.call('GET', '/jobs/unknown')[0], 404)
        self.assertEqual(self.call('DELETE', '/jobs/unknown')[0], 404)
        self.assertEqual(self.call('GET', '/elsewhere')[0], 404)

    def test_a_job_can_be_cancelled(self) -> None:
        _, job = self.call('POST', '/jobs', {'moves': QUEEN_UP, 'nodes': 30_000_000})
        status, cancelled = self.call('DELETE', f'/jobs/{job["id"]}')
        self.assertEqual((status, cancelled['state']), (200, 'cancelled'))
        # The engines are free again soon, far sooner than the searches would take.
        status, quick = self.call('POST', '/jobs', {'moves': FOOLS_MATE, 'nodes': NODES})
        self.assertEqual(self.finish(quick)['state'], 'done')
        _, stats = self.call('GET', '/stats')
        self.assertEqual(stats['jobs'], {'cancelled': 1, 'done': 1})

    def test_interactive_jobs_go_before_bulk_jobs(self) -> None:
        bulk = {'moves': QUEEN_UP, 'nodes': 400_000, 'priority': 'bulk'}
        _, slow = self.call('POST', '/jobs', bulk)
        _, quick = self.call('POST', '/jobs', {'moves': QUEEN_UP[:8], 'nodes': NODES})
        self.assertEqual(self.finish(quick)['state'], 'done')
        _, slow = self.call('GET', f'/jobs/{slow["id"]}')
        self.assertEqual(slow['state'], 'running')
        self.assertEqual(self.finish(slow)['state'], 'done')

    def test_waiting_jobs_survive_a_restart(self) -> None:
        _, job = self.call('POST', '/jobs', {'moves': QUEEN_UP, 'nodes': 300_000})
        self.http.shutdown()
        self.http.server_close()
        self.start()
        self.assertEqual(self.finish(job)['state'], 'done')


class BrokenEngineTest(ServiceCase):
    workers = 2

    def setUp(self) -> None:
        self.engine = server.STOCKFISH
        self.addCleanup(setattr, server, 'STOCKFISH', self.engine)
        super().setUp()

    def start(self) -> None:
        # An engine that starts well, then dies at the first search.
        fake = os.path.join(self.dir.name, 'engine.sh')
        with open(fake, 'w', encoding='utf-8') as file:
            file.write(
                '#!/bin/sh\n'
                'while read line; do case "$line" in\n'
                '  uci) echo "id name Broken"; echo uciok;;\n'
                '  isready) echo readyok;;\n'
                '  go*) exit 1;;\n'
                'esac; done\n',
            )
        os.chmod(fake, os.stat(fake).st_mode | stat.S_IEXEC)
        server.STOCKFISH = fake
        super().start()

    def test_a_job_fails_after_a_few_tries(self) -> None:
        _, job = self.call('POST', '/jobs', {'moves': 'e2e4 e7e5', 'nodes': NODES})
        job = self.finish(job)
        self.assertEqual(job['state'], 'failed')
        self.assertIn('engine', job['error'])
        # The other chunk may still be at its last try.
        for _ in range(50):
            _, stats = self.call('GET', '/stats')
            if stats['busy'] == 0:
                break
            time.sleep(0.1)
        self.assertEqual(stats['busy'], 0)


if __name__ == '__main__':
    unittest.main()
