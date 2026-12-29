#!/usr/bin/env python3
"""Sends a game to the service and prints the evaluation of each position.

    python3 analyze.py --config service.json --nodes 1000000 e2e4 e7e5 g1f3
    python3 analyze.py --config service.json --pgn game.pgn

The config file is the one `deploy.py` writes: {"url": ..., "token": ...}. Reading a PGN needs
`chess` (python-chess).
"""

from __future__ import annotations

import argparse
import json
import time
import urllib.error
import urllib.request
from pathlib import Path


class Client:
    def __init__(self, url: str, token: str) -> None:
        self.url = url.rstrip('/')
        self.token = token

    def call(self, method: str, path: str, body: object = None) -> dict:
        request = urllib.request.Request(
            self.url + path,
            method=method,
            data=json.dumps(body).encode() if body is not None else None,
            headers={
                'Authorization': f'Bearer {self.token}',
                'Content-Type': 'application/json',
                'User-Agent': 'stockfish-service-client',
            },
        )
        try:
            with urllib.request.urlopen(request, timeout=120) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            raise SystemExit(f'{error.code}: {error.read().decode(errors="replace")}') from error

    def analyze(self, moves: list[str], nodes: int, *, fen: str | None = None, priority: str = 'interactive', on_progress=None) -> dict:
        """Waits for the analysis of a game and returns the job."""
        body = {'moves': moves, 'nodes': nodes, 'priority': priority}
        if fen:
            body['fen'] = fen
        job = self.call('POST', '/jobs', body)
        while job['state'] in ('queued', 'running'):
            if on_progress:
                on_progress(job)
            job = self.call('GET', f'/jobs/{job["id"]}?wait=25&done={job["done"]}')
        return job


def moves_of_pgn(path: Path) -> tuple[str | None, list[str]]:
    import chess.pgn

    with path.open(encoding='utf-8') as file:
        game = chess.pgn.read_game(file)
    if game is None:
        raise SystemExit(f'No game in {path}')
    board = game.board()
    fen = None if board.fen() == chess.STARTING_FEN else board.fen()
    return fen, [move.uci() for move in game.mainline_moves()]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('moves', nargs='*', help='the moves in UCI notation')
    parser.add_argument('--pgn', type=Path, help='a PGN file: its first game is analyzed')
    parser.add_argument('--fen', help='the first position, when it is not the usual one')
    parser.add_argument('--nodes', type=int, default=1_000_000, help='nodes per position')
    parser.add_argument('--priority', default='interactive', choices=['interactive', 'bulk'])
    parser.add_argument('--config', type=Path, required=True)
    parser.add_argument('--json', action='store_true', help='print the whole answer')
    args = parser.parse_args()

    config = json.loads(args.config.read_text())
    client = Client(config['url'], config['token'])
    fen, moves = moves_of_pgn(args.pgn) if args.pgn else (args.fen, args.moves)

    started = time.monotonic()
    job = client.analyze(moves, args.nodes, fen=fen, priority=args.priority)
    seconds = time.monotonic() - started
    if args.json:
        print(json.dumps(job, indent=2))
        return
    for index, evaluation in enumerate(job['evals']):
        if evaluation is None:
            score = '?'
        elif 'mate' in evaluation:
            score = f'#{evaluation["mate"]}'
        else:
            score = f'{evaluation["cp"] / 100:+.2f}'
        played = moves[index - 1] if index else 'start'
        best = evaluation['pv'][0] if evaluation and evaluation['pv'] else ''
        source = evaluation['source'] if evaluation else ''
        print(f'{index:3} {played:6} {score:>7}  best {best:6} {source}')
    print(f'{job["state"]}: {job["done"]}/{job["total"]} positions, {job["engine"]}, {job["nodes"]} nodes, {seconds:.1f} s')


if __name__ == '__main__':
    main()
