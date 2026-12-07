# gdrive-play

Watch Google Drive videos in VLC or mpv while they download — no waiting for the full file, no blurry browser player, and no account or API setup.

Paste a public Google Drive link, wait a few seconds for the initial buffer (~12 MiB), and your video player opens automatically while the rest of the file finishes downloading in the background.

## Before You Start

Please note what this tool needs and what it cannot do:

- **A Linux computer with Python 3 installed:** Python 3 is already commonly included in most Linux distros, and this tool only uses its built-in standard library (no `pip install` needed).
- **A desktop video player:** Works best with `vlc` or `mpv` installed (you can install VLC from your Linux software center if you don't have it yet).
- **Public links only:** The file must be shared as **Anyone with the link**. Private or login-required Google Drive files will not work.
- **Saves the full video to disk:** Videos are downloaded and kept in `~/Downloads/gdrive-play` by default, so make sure you have enough free disk space for the whole file.
- **Google Drive limits still apply:** If Google Drive blocks a file due to its daily download quota, `gdrive-play` cannot bypass it.

## Install

Open your terminal, paste the lines below, and press Enter. This downloads the repository to your computer, goes inside your local `gdrive-play` folder, and runs the install script from there:

```bash
git clone https://github.com/atrtuun/gdrive-play.git
cd gdrive-play
./install.sh
```

What `./install.sh` does for you automatically:

- Creates `~/.local/bin` if it does not exist yet and copies `gdrive-play` there.
- Checks whether `~/.local/bin` is already in your `PATH`, and if not, adds it to your `~/.bashrc` (or `~/.zshrc`) for you.
- Registers `.chunks` files so you can double-click an unfinished video's `.chunks` file to resume downloading and watching.

> **Important:** If the installer says it added `~/.local/bin` to your `PATH`, **close and open a new terminal** (or run the `source ...` command it prints) before running `gdrive-play`.

### Run Without Installing (Optional)

Prefer not to run `./install.sh`? After cloning the repository (`git clone ...` and `cd gdrive-play`), you can run the script directly from inside your cloned `gdrive-play` folder:

```bash
./bin/gdrive-play "<GOOGLE_DRIVE_MOVIE_SHARE_LINK>"
```

### Uninstall

- **If you installed with `./install.sh`:** go into your cloned `gdrive-play` repository folder and run:

  ```bash
  ./uninstall.sh
  ```

  If you already deleted the cloned folder, run this instead:

  ```bash
  rm -f ~/.local/bin/gdrive-play ~/.local/share/applications/gdrive-play.desktop ~/.local/share/mime/packages/gdrive-play.xml
  ```

- **If you never ran `./install.sh`:** nothing was installed to your system — just delete the cloned `gdrive-play` folder.

## Quick Start (After Installation)

Copy a public Google Drive share link (or just the file ID), paste the command below in your terminal with your link inside the quotes, and press Enter:

```bash
gdrive-play "https://drive.google.com/file/d/YOUR_FILE_ID/view?usp=drive_link"
```

*(Keep the quotes `"..."` around the link so your terminal doesn't get confused by `?` or `&` characters in the URL.)*

What happens next:

1. `gdrive-play` checks the file and starts downloading it into `~/Downloads/gdrive-play`.
2. Once the first ~12 MiB is ready, it opens `vlc` (or `mpv`) automatically and also prints the local stream URL in the terminal.
3. You can skip/seek ahead in the player while the rest of the video downloads in the background.
4. When the download finishes and you close the player, `gdrive-play` exits cleanly and leaves the finished video file on your computer.

### Pausing and Resuming

Press `Ctrl+C` (or simply close the terminal window) at any time to pause downloading. While a video is still incomplete, you will see a small `<video>.chunks` file right next to it (for example `movie.mkv.chunks`).

To pick up where you left off later, you can either:

- **Double-click the `.chunks` file** in your file manager (if you installed with `./install.sh`) — no need to find the Google Drive link again! It opens a terminal, resumes downloading in the background, and launches your video player automatically.
- **Or run the command in your terminal** with the same Google Drive link (or the path to the `.chunks` file, for example `gdrive-play ~/Downloads/gdrive-play/movie.mkv.chunks`).

Once the download reaches 100%, the `.chunks` file disappears automatically and you can double-click the video file itself like any normal video. *(Note: clicking an unfinished video file directly only plays what is already on your computer and will not resume downloading — double-click its `.chunks` file instead.)*

## For Advanced Users

### Common Usage Examples

Save the video to a different folder (instead of `~/Downloads/gdrive-play`):

```bash
gdrive-play "https://drive.google.com/file/d/YOUR_FILE_ID/view" ~/Videos
```

Choose a specific video player:

```bash
gdrive-play --player mpv "https://drive.google.com/file/d/YOUR_FILE_ID/view"
```

Print the stream URL only (handy if you want to open the stream manually in another player or on a server without a desktop):

```bash
gdrive-play --no-play "https://drive.google.com/file/d/YOUR_FILE_ID/view"
```

### Options & Environment Variables

#### Command-line Flags

| Flag | Description |
| --- | --- |
| `-j`, `--workers N` | Number of parallel download connections (default: `4`) |
| `-p`, `--player CMD` | Video player to auto-launch (e.g. `vlc`, `mpv`, or `none`) |
| `--no-play` | Don't launch a player; just print the local stream URL |
| `--no-inhibit` | Allow your computer to sleep while downloading (disables `systemd-inhibit`) |

#### Environment Variables

Want to change the defaults permanently so you don't have to type flags every time? Add any of these to your `~/.bashrc` (or `~/.zshrc`) — for example `export GDRIVE_PLAY_DIR="$HOME/Videos"` — and open a new terminal:

| Variable | Default | Description |
| --- | --- | --- |
| `GDRIVE_PLAY_DIR` | `~/Downloads/gdrive-play` | Folder where downloaded videos are saved |
| `GDRIVE_PLAY_WORKERS` | `4` | Default number of parallel download connections |
| `GDRIVE_PLAY_PLAYER` | auto (`vlc`, then `mpv`) | Default player command (`none` to disable) |
| `GDRIVE_PLAY_NO_INHIBIT` | unset | Set to `1` to disable sleep prevention |

## Troubleshooting

- **`gdrive-play: command not found`** — If you just installed `gdrive-play`, open a new terminal window (or run `source ~/.bashrc` / `source ~/.zshrc`) so your terminal picks up the updated `PATH`. If you use a different shell, add `export PATH="$HOME/.local/bin:$PATH"` to its config file.
- **"Access denied: this Google Drive file is private"** — Make sure the file's sharing setting in Google Drive is set to **Anyone with the link**.
- **"Google Drive download quota exceeded"** — Too many people have downloaded this file recently. Try again later, or copy the file to your own Google Drive and share the copy.
- **Video player didn't open automatically** — Make sure `vlc` or `mpv` is installed, or copy the printed `http://127.0.0.1:...` URL and open it manually (in VLC: `Ctrl+N`).
- **Stalled chunks** — Interrupted downloads are retried automatically every 3 seconds. If your connection drops completely, stop with `Ctrl+C` and re-run the command (or double-click the `.chunks` file) to resume.

## How It Works (Under the Hood)

For those curious about why seeking works before the download finishes:

- **Tail-first + head buffer:** Downloads 1 MiB chunks in parallel (4 workers by default), starting with the last 4 MiB (where MKV `Cues` and MP4 `moov` metadata often live) and the first 8 MiB.
- **Local HTTP Range server:** Serves the partially downloaded file from `http://127.0.0.1:<port>/...` so your player sees the full duration and can jump ahead on demand; background workers shift to fetch chunks ahead of your playback position.
- **Resumable cache:** Tracks the source URL and finished chunks in a temporary `<video>.chunks` file next to the video (allowing double-click resume via a `.chunks`-only desktop handler) and deletes it once the download reaches 100%.
- **Sleep prevention:** Automatically runs under `systemd-inhibit` when available so your laptop doesn't suspend mid-download.

## License

[MIT](LICENSE)
