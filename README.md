# gdrive-play

Zero-dependency play-while-caching CLI for Google Drive video links on Linux — no `rclone`, no OAuth, and no Google Cloud project required.

## Features

- **Direct share-link support:** Paste any Google Drive share link (`https://drive.google.com/file/d/<ID>/view...`), direct download link, or raw file ID — no manual URL editing.
- **Concurrent chunk caching:** Downloads 1 MiB chunks in parallel (4 workers by default, configurable via `-j/--workers`) for faster startup and higher throughput.
- **Tail-first & seek-aware pre-caching:** Downloads the last **4 MiB** first (so MKV `Cues`/`Tags` and MP4 trailing `moov` atoms are cached immediately) plus an initial **8 MiB** head buffer, then automatically follows your current playback position whenever you seek ahead before wrapping around to finish the full file.
- **Auto-launch player & auto-exit:** Automatically opens `vlc` or `mpv` once the initial buffer is ready (or opens the local file directly if already 100% cached), then shuts down and releases `systemd-inhibit` automatically once caching finishes and the player closes.
- **Instant local streaming:** Serves the partially cached file via a local HTTP Range server (`http://127.0.0.1:<port>/...`) so your player sees the full duration, supports seeking ahead on demand, and never stops at a growing-file EOF.
- **Clear error diagnosis & live ETA:** Detects common Google Drive issues (download quota exceeded, private/unshared file, HTTP 404/429) with concise messages, and displays rolling-window download speed with live ETA.
- **Resilient resume:** Automatically retries stalled/interrupted chunks every 3 seconds and tracks completed 1 MiB chunks in `<file>.chunks` so `Ctrl+C` and restarting picks up right where it left off.
- **Automatic sleep inhibition:** Automatically wraps execution with `systemd-inhibit --what=idle:sleep` when available so your laptop does not sleep mid-download.
- **Zero external dependencies:** Uses only Python 3's standard library.

## Install

```bash
./install.sh
```

This installs `gdrive-play` into `~/.local/bin/gdrive-play`.

To uninstall:

```bash
./uninstall.sh
```

## Usage

Copy a Google Drive share link (shared as **Anyone with the link**) and run:

```bash
gdrive-play "https://drive.google.com/file/d/11UpPD1sOotnz7sy35UfQe-HGhqH7Nhla/view?usp=drive_link"
```

By default, files are cached into `~/Downloads/gdrive-play` (created automatically if it does not exist). To save into a custom directory:

```bash
gdrive-play "https://drive.google.com/file/d/11UpPD1sOotnz7sy35UfQe-HGhqH7Nhla/view?usp=drive_link" /path/to/folder
```

Once the tail 4 MiB and initial 8 MiB are cached, `gdrive-play` automatically launches `vlc` (or `mpv`) with the local stream URL and prints it in the terminal:

```text
Ready to play! Launching vlc...
  Stream URL: http://127.0.0.1:41235/Movie.mkv
```

If you prefer to open the URL manually (or run headlessly), pass `--no-play`:

```bash
gdrive-play --no-play "https://drive.google.com/file/d/11UpPD1sOotnz7sy35UfQe-HGhqH7Nhla/view?usp=drive_link"
```

### Options

| Flag | Description |
| --- | --- |
| `-j`, `--workers N` | Number of concurrent download workers (default: `4`) |
| `-p`, `--player CMD` | Video player command to auto-launch (e.g. `vlc`, `mpv`, or `none`) |
| `--no-play` | Do not auto-launch a player; print the local stream URL only |
| `--no-inhibit` | Disable automatic `systemd-inhibit` sleep prevention |

## Configuration

| Environment Variable | Default | Description |
| --- | --- | --- |
| `GDRIVE_PLAY_DIR` | `~/Downloads/gdrive-play` | Default directory for cached files |
| `GDRIVE_PLAY_WORKERS` | `4` | Default number of concurrent download workers |
| `GDRIVE_PLAY_PLAYER` | auto (`vlc`, `mpv`) | Video player command to launch (`none` to disable) |
| `GDRIVE_PLAY_NO_INHIBIT` | unset | Set to `1` to disable automatic `systemd-inhibit` |

## License

[MIT](LICENSE)
