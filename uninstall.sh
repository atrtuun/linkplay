#!/usr/bin/env bash
# Remove gdrive-play from ~/.local/bin.

set -euo pipefail

BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
rm -f "$BIN_DIR/gdrive-play"

printf 'Removed %s/gdrive-play\n' "$BIN_DIR"
