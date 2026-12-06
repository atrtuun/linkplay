# gdrive-play

Zero-dependency play-while-caching CLI for Google Drive video links on Linux — no `rclone`, no OAuth, and no Google Cloud project required.

## Features

- **Direct share-link support:** Paste any Google Drive share link (`https://drive.google.com/file/d/<ID>/view...`), direct download link, or raw file ID — no manual URL editing.
- **Tail-first pre-caching:** Downloads the last **4 MiB** first (so MKV `Cues`/`Tags` and MP4 trailing `moov` atoms are cached immediately), then streams sequentially from byte 0.
- **Instant local streaming:** Serves the partially cached file via a local HTTP Range server (`http://127.0.0.1:<port>/...`) so VLC (or any player) sees the full duration, supports seeking ahead on demand, and never stops at a growing-file EOF.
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

Once the tail 4 MiB and initial 8 MiB are cached, `gdrive-play` prints the local stream URL:

```text
Ready to play! Open this URL in VLC (Ctrl+N) or run:
  vlc "http://127.0.0.1:41235/Movie.mkv"
```

Open that URL in VLC whenever you are ready to watch while `gdrive-play` finishes caching to disk in the background.

## Configuration

| Environment Variable | Default | Description |
| --- | --- | --- |
| `GDRIVE_PLAY_DIR` | `~/Downloads/gdrive-play` | Default directory for cached files |
| `GDRIVE_PLAY_NO_INHIBIT` | unset | Set to `1` to disable automatic `systemd-inhibit` |

## License

[MIT](LICENSE)
