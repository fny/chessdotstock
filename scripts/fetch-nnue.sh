#!/bin/sh
# Downloads the network of Stockfish 19 to assets/nnue, and checks it.
set -eu

name=nn-1a298aa575a0.nnue
dir="$(dirname "$0")/../assets/nnue"

# The name of a network has the first 12 digits of its SHA-256.
check() {
  [ "nn-$(shasum -a 256 "$1" | cut -c1-12).nnue" = "$name" ]
}

if [ -f "$dir/$name" ] && check "$dir/$name"; then
  echo "$name is already there."
  exit 0
fi

mkdir -p "$dir"
curl -fL --progress-bar -o "$dir/$name.part" "https://tests.stockfishchess.org/api/nn/$name"
if ! check "$dir/$name.part"; then
  rm "$dir/$name.part"
  echo "The download is corrupted." >&2
  exit 1
fi
mv "$dir/$name.part" "$dir/$name"
