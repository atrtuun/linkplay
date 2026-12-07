#!/usr/bin/env bash
# Install gdrive-play into ~/.local/bin (and register .chunks double-click resume on Linux).

set -euo pipefail

OS="$(uname -s)"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
MIME_DIR="$DATA_DIR/mime"
APP_DIR="$DATA_DIR/applications"

mkdir -p "$BIN_DIR"
install -m 0755 "$REPO_DIR/bin/gdrive-play" "$BIN_DIR/gdrive-play"

printf 'Installed gdrive-play to %s/gdrive-play\n' "$BIN_DIR"

if [ "$OS" = "Linux" ]; then
  # Register .chunks file handler so double-clicking a .chunks file resumes playback
  # (only binds .chunks — does not touch video files or your default video player).
  mkdir -p "$MIME_DIR/packages" "$APP_DIR"

  cat > "$MIME_DIR/packages/gdrive-play.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-gdrive-play-chunks">
    <comment>gdrive-play resumable download</comment>
    <glob pattern="*.chunks"/>
  </mime-type>
</mime-info>
EOF

  cat > "$APP_DIR/gdrive-play.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=gdrive-play
Comment=Resume and watch a partial Google Drive video download
Exec="$BIN_DIR/gdrive-play" %f
Terminal=true
NoDisplay=true
Categories=AudioVideo;Video;
MimeType=application/x-gdrive-play-chunks;
EOF

  if command -v update-mime-database >/dev/null 2>&1; then
    update-mime-database "$MIME_DIR" >/dev/null 2>&1 || true
  fi
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
  fi
  if command -v xdg-mime >/dev/null 2>&1; then
    xdg-mime default gdrive-play.desktop application/x-gdrive-play-chunks >/dev/null 2>&1 || true
  fi

  printf 'Registered .chunks double-click handler.\n'
elif [ "$OS" = "Darwin" ]; then
  printf 'Note: On macOS, resume unfinished downloads by running: gdrive-play /path/to/video.chunks\n'
fi

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *)
    if [ "$BIN_DIR" = "$HOME/.local/bin" ]; then
      PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'
    else
      PATH_LINE="export PATH=\"$BIN_DIR:\$PATH\""
    fi

    PROFILE=""
    case "$(basename "${SHELL:-}")" in
      zsh)  PROFILE="$HOME/.zshrc" ;;
      bash)
        if [ "$OS" = "Darwin" ] && [ ! -f "$HOME/.bashrc" ]; then
          PROFILE="$HOME/.bash_profile"
        else
          PROFILE="$HOME/.bashrc"
        fi
        ;;
    esac

    if [ -n "$PROFILE" ]; then
      if [ -f "$PROFILE" ] && grep -Fq "$PATH_LINE" "$PROFILE"; then
        printf '\n%s is already configured in %s.\n' "$BIN_DIR" "$PROFILE"
      else
        printf '\n# Added by gdrive-play installer\n%s\n' "$PATH_LINE" >> "$PROFILE"
        printf '\nAdded %s to PATH in %s.\n' "$BIN_DIR" "$PROFILE"
      fi
      printf 'Open a new terminal, or run this now to start using gdrive-play:\n'
      printf '  source %s\n' "$PROFILE"
    else
      printf '\nNote: %s is not in your PATH. Add this to your shell profile:\n' "$BIN_DIR"
      printf '  %s\n' "$PATH_LINE"
    fi
    ;;
esac
