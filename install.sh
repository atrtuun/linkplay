#!/usr/bin/env bash
# Install gdrive-play into ~/.local/bin.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"

mkdir -p "$BIN_DIR"
install -m 0755 "$REPO_DIR/bin/gdrive-play" "$BIN_DIR/gdrive-play"

printf 'Installed gdrive-play to %s/gdrive-play\n' "$BIN_DIR"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *)
    printf '\nNote: %s is not in your PATH. Add this to your shell profile (~/.bashrc or ~/.zshrc):\n' "$BIN_DIR"
    printf '  export PATH="%s:$PATH"\n' "$BIN_DIR"
    ;;
esac
