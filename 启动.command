#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PATH="$HOME/.elan/bin:$PATH"
exec python3 run.py --open
