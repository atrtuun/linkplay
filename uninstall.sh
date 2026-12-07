#!/usr/bin/env bash
# Remove gdrive-play (and its Linux .chunks desktop handler if installed).

set -euo pipefail

BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
MIME_DIR="$DATA_DIR/mime"
APP_DIR="$DATA_DIR/applications"

rm -f "$BIN_DIR/gdrive-play"

HAD_HANDLER=0
if [ -e "$APP_DIR/gdrive-play.desktop" ] || [ -e "$MIME_DIR/packages/gdrive-play.xml" ]; then
  HAD_HANDLER=1
  rm -f "$APP_DIR/gdrive-play.desktop"
  rm -f "$MIME_DIR/packages/gdrive-play.xml"
  if [ -d "$MIME_DIR" ] && command -v update-mime-database >/dev/null 2>&1; then
    update-mime-database "$MIME_DIR" >/dev/null 2>&1 || true
  fi
  if [ -d "$APP_DIR" ] && command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
  fi
fi

if [ "$HAD_HANDLER" -eq 1 ]; then
  printf 'Removed %s/gdrive-play and .chunks handler\n' "$BIN_DIR"
else
  printf 'Removed %s/gdrive-play\n' "$BIN_DIR"
fi
