#!/usr/bin/env python3
"""Puts the service on a Sail machine, or updates the one that is there.

    pip install sail-sdk
    SAIL_API_KEY=... python3 deploy.py

The first run builds an image with Stockfish (a few minutes) and creates the machine. The next
runs only send `server.py` and restart the service, so the address and the token stay the same.
The address and the token are written to the file named by --out.
"""

from __future__ import annotations

import argparse
import json
import os
import secrets
from pathlib import Path

import sail

HERE = Path(__file__).parent
PORT = 8080
# The release of Stockfish that the app has (see `multistockfish_chess`).
STOCKFISH_TAG = 'sf_19'
TOKEN_PATH = '/etc/stockfish-service/token'

BUILD_STOCKFISH = (
    f'git clone -q --depth 1 --branch {STOCKFISH_TAG} '
    'https://github.com/official-stockfish/Stockfish.git /tmp/stockfish'
    ' && cd /tmp/stockfish/src'
    ' && make -j"$(nproc)" profile-build ARCH=armv8-dotprod >/tmp/stockfish-build.log 2>&1'
    ' && install -D stockfish /opt/stockfish/stockfish'
    ' && rm -rf /tmp/stockfish'
)


def image() -> sail.ImageDefinition:
    return (
        sail.Image.debian('arm64', install_python=False)
        .with_systemd()
        .apt_install('ca-certificates', 'curl', 'git', 'make', 'g++', 'python3', 'python3-pip')
        .run_commands('pip3 install --break-system-packages chess==1.11.2')
        .run_commands(BUILD_STOCKFISH)
        .add_local_file(
            HERE / 'stockfish-service.service',
            '/etc/systemd/system/stockfish-service.service',
        )
        .run_commands('systemctl enable stockfish-service.service')
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--app', default='experiments', help='the Sail app of the machine')
    parser.add_argument('--name', default='chessdotstock-stockfish', help='the name of the machine')
    parser.add_argument('--cores', type=int, default=64)
    parser.add_argument('--memory-gib', type=int, default=32)
    parser.add_argument('--out', type=Path, required=True, help='where to write the address and token')
    args = parser.parse_args()

    app = sail.App.find(name=args.app, mint_if_missing=True)
    live = [
        box
        for box in sail.Sailbox.list(app_id=app, name=args.name, exclude_statuses=['terminated', 'terminating', 'failed'])
        if box.name == args.name
    ]
    if len(live) > 1:
        raise SystemExit(f'There are {len(live)} machines named {args.name}: remove the extra ones.')
    if live:
        box = live[0]
        print(f'Updating the machine {box.sailbox_id}')
    else:
        print('Building the image and creating the machine')
        box = sail.Sailbox.create(
            app=app,
            name=args.name,
            image=image(),
            vcpu_count=args.cores,
            memory_limit_gib=args.memory_gib,
            ingress_ports=[PORT],
            external_id=args.name,
        )
        print(f'Created the machine {box.sailbox_id}')

    saved = json.loads(args.out.read_text()) if args.out.exists() else {}
    token = saved.get('token')
    if not box.fs.exists(TOKEN_PATH) or not token:
        token = secrets.token_urlsafe(32)
        box.fs.write(TOKEN_PATH, token + '\n', mode=0o600)
        print('Made a new token')

    box.fs.write('/opt/stockfish-service/server.py', (HERE / 'server.py').read_bytes())
    box.run('systemctl daemon-reload && systemctl restart stockfish-service', check=True, timeout=120)
    url = box.wait_for_listener(PORT, timeout=120).endpoint.url.rstrip('/')

    args.out.write_text(json.dumps({'url': url, 'token': token, 'sailbox': box.sailbox_id}, indent=2) + '\n')
    os.chmod(args.out, 0o600)
    print(f'The service is at {url}')
    print(box.run('journalctl -u stockfish-service -n 3 --no-pager -o cat').stdout.strip())


if __name__ == '__main__':
    main()
