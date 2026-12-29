# Stockfish service

A queue of Stockfish analyses behind an HTTP API, made to run on one [Sail](https://docs.sailresearch.com) machine with many cores. It analyzes a whole game in seconds, with the same Stockfish release as the app.

The app does not use it yet.

## How it works

- A client posts a game: its moves and a number of nodes per position. It gets a job, and asks for the job until it is done.
- The job is cut into chunks of positions that follow each other. Each core has one single-threaded Stockfish. A free engine takes the next chunk and searches its positions from the last to the first, so what it learned about a position helps with the one before.
- Jobs with the priority `interactive` go before the `bulk` ones. Among jobs of the same priority, the one with the fewest engines at work is served first, so a long game does not block a short one.
- A chunk whose engine dies or does not answer goes back to the queue. After three tries its job fails.
- Every result goes into a cache. A position that was searched with at least as many nodes is not searched again, so openings cost nothing after a while. Repeated positions of a game are left out of the cache, because their evaluation depends on the game.
- The same game with the same nodes is the same job: posting it twice does not search twice.
- Jobs, chunks, results and the cache are in one SQLite file, so a restart loses nothing.
- When the queue is empty the engines stop, and Sail puts the machine to sleep after about 30 seconds. A sleeping machine costs nothing. The next request wakes it in a few seconds.

## API

Every request but `/health` needs the header `Authorization: Bearer <token>`.

### `POST /jobs`

```json
{"moves": ["e2e4", "e7e5", "g1f3"], "nodes": 1000000}
```

| Field | |
| - | - |
| `moves` | The moves in UCI notation, as a list or as one string with spaces. Castling can be `e1g1` or `e1h1`. |
| `nodes` | Nodes per position, from 1,000 to 50,000,000. |
| `fen` | The first position, when it is not the usual one. |
| `chess960` | `true` for a Chess960 game. |
| `priority` | `interactive` (default) or `bulk`. |

The answer is the job (see below), with status 201 for a new job and 200 for one that exists. Status 400 means the request is wrong (the `error` says why), 429 that too many jobs are waiting.

### `GET /jobs/{id}`

```json
{
  "id": "0f3c…", "state": "running", "engine": "Stockfish 19", "nodes": 1000000,
  "total": 4, "done": 2,
  "evals": [
    null,
    null,
    {"cp": 31, "pv": ["g1f3", "b8c6"], "depth": 22, "nodes": 1000213, "source": "engine"},
    {"cp": 28, "pv": ["b8c6", "f1b5"], "depth": 21, "nodes": 1000047, "source": "cache"}
  ]
}
```

- `state` is `queued`, `running`, `done`, `failed` or `cancelled`.
- `evals` has one entry per position: the first is the position before the first move. An entry is `null` until it is known.
- `cp` and `mate` are for White, like the evaluations of Lichess. A position where the game is over has `"mate": 0` (checkmate) or `"cp": 0` (draw) and the source `rule`.
- To wait for news without asking again and again, add `?wait=25&done=2`: the answer comes when more than 2 positions are known, when the job ends, or after 25 seconds (60 at most).

### `DELETE /jobs/{id}`

Cancels the job and stops its searches.

### `GET /stats`

The engine, the number of workers and how many are busy, the chunks that wait, the jobs by state, and the size of the cache.

## Run and test it on your computer

```bash
pip install chess
STOCKFISH=/path/to/stockfish python3 -m unittest test_server -v
STOCKFISH=/path/to/stockfish DB_PATH=/tmp/queue.db TOKEN_FILE=/tmp/token python3 server.py
```

The settings are environment variables at the top of `server.py`.

## Deploy

```bash
pip install sail-sdk
SAIL_API_KEY=... python3 deploy.py --out service.json
```

The first run builds an image with Stockfish 19 (`sf_19`, compiled for the ARM cores of Sail with a profile build) and creates a machine named `chessdotstock-stockfish` in the Sail app `experiments`. The next runs only send `server.py` and restart the service: the address and the token do not change. `service.json` gets the address and the token; keep it out of git.

Then:

```bash
python3 analyze.py --config service.json --nodes 1000000 e2e4 e7e5 g1f3
python3 analyze.py --config service.json --pgn game.pgn
```

On the machine, the service is the systemd unit `stockfish-service` (`journalctl -u stockfish-service`), the queue is in `/var/lib/stockfish-service`, and the token is in `/etc/stockfish-service/token`.

## Limits

- One machine. To grow, the plan is more machines of the same image that take chunks from the first one.
- One token for everybody.
- Standard chess and Chess960 only.
