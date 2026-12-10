# gdrive-play

Watch Google Drive videos in VLC or mpv while they download — no waiting for the full file, no blurry browser player, and no account or API setup.

Paste a public Google Drive link, wait a few seconds for the initial buffer (~12 MiB), and your video player opens automatically while the rest of the file finishes downloading in the background.

## Before You Start

Please note what this tool needs and what it cannot do:

- **Linux, macOS, or Windows with Python 3 installed:** Only uses Python's built-in standard library (no `pip install` needed).
- **A desktop video player:** Works best with `vlc` or `mpv` installed (auto-detected from `PATH` as well as standard macOS `/Applications` and Windows `Program Files` locations).
- **Public links only:** The file must be shared as **Anyone with the link**. Private or login-required Google Drive files will not work.
- **Saves the full video to disk:** Videos are downloaded and kept in `~/Downloads/gdrive-play` by default, so make sure you have enough free disk space for the whole file.
- **Google Drive limits still apply:** If Google Drive blocks a file due to its daily download quota, `gdrive-play` cannot bypass it.

## Install

### Linux & macOS

Open your terminal, paste the lines below, and press Enter:

```bash
git clone https://github.com/atrtuun/gdrive-play.git
cd gdrive-play
./install.sh
```

What `./install.sh` does for you automatically:

- Creates `~/.local/bin` if it does not exist yet and copies `gdrive-play` there.
- Checks whether `~/.local/bin` is already in your `PATH`, and if not, adds it to your shell profile (`~/.bashrc`, `~/.bash_profile`, or `~/.zshrc`).
- **Linux only:** Registers `.chunks` files so you can double-click an unfinished video's `.chunks` file to resume downloading and watching.

> **Important:** If the installer says it added `~/.local/bin` to your `PATH`, **close and open a new terminal** (or run the `source ...` command it prints) before running `gdrive-play`.

### Windows (PowerShell)

Open PowerShell, paste the lines below, and press Enter:

```powershell
git clone https://github.com/atrtuun/gdrive-play.git
cd gdrive-play
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

What `install.ps1` does for you automatically:

- Installs `gdrive-play` into `%LOCALAPPDATA%\gdrive-play` with a `gdrive-play.cmd` launcher (no admin privileges required).
- Adds `%LOCALAPPDATA%\gdrive-play` to your user `PATH`.
- Registers `.chunks` files for your user account so you can double-click an unfinished video's `.chunks` file to resume downloading and watching.

> **Important:** After installation, **close and open a new PowerShell or Command Prompt window** so your terminal picks up the updated `PATH`.

### Run Without Installing (Optional)

Prefer not to run an installer? After cloning the repository (`git clone ...` and `cd gdrive-play`), you can run the script directly from inside your cloned `gdrive-play` folder:

```bash
# Linux & macOS
./bin/gdrive-play "<GOOGLE_DRIVE_MOVIE_SHARE_LINK>"

# Windows (PowerShell or Command Prompt)
python .\bin\gdrive-play "<GOOGLE_DRIVE_MOVIE_SHARE_LINK>"
```

### Uninstall

- **Linux & macOS (installed with `./install.sh`):** run `./uninstall.sh` inside your cloned folder (or delete `~/.local/bin/gdrive-play`, `~/.local/share/applications/gdrive-play.desktop`, and `~/.local/share/mime/packages/gdrive-play.xml` manually).
- **Windows (installed with `install.ps1`):** run `powershell -ExecutionPolicy Bypass -File .\uninstall.ps1` inside your cloned folder.
- **If you never ran an installer:** nothing was installed to your system — just delete the cloned `gdrive-play` folder.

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

To pick up where you left off later — **no need to remember or re-copy the Google Drive link** — you can:

- **Just run `gdrive-play` in your terminal** (all OSes: Linux, macOS, Windows): running `gdrive-play` (or `gdrive-play --resume`) automatically finds your unfinished downloads in `~/Downloads/gdrive-play`. If there is one unfinished video, it resumes right away; if there are several, it shows a numbered list so you can pick one with a single keypress. *(Saved in a custom folder? Run `gdrive-play --resume ~/Videos`.)*
- **Double-click the `.chunks` file** in your file manager (Linux and Windows, when installed with `./install.sh` or `install.ps1`): opens a terminal, resumes downloading in the background, and launches your video player automatically.
- **Drag and drop into your terminal** (handy on macOS too): type `gdrive-play ` (with a trailing space), drag the `.chunks` file — or even the unfinished video file itself — into the terminal window, and press Enter.

Once the download reaches 100%, the `.chunks` file disappears automatically and you can double-click the video file itself like any normal video. *(Note: clicking an unfinished video file directly only plays what is already on your computer and will not resume downloading — resume with `gdrive-play` or its `.chunks` file instead.)*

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
| `-r`, `--resume` | Resume an unfinished download from the cache folder (also the default when running `gdrive-play` with no arguments) |
| `-j`, `--workers N` | Number of parallel download connections (default: `4`) |
| `-p`, `--player CMD` | Video player to auto-launch (e.g. `vlc`, `mpv`, or `none`) |
| `--no-play` | Don't launch a player; just print the local stream URL |
| `--no-inhibit` | Allow your computer to sleep while downloading (disables automatic sleep prevention) |

#### Environment Variables

Want to change the defaults permanently so you don't have to type flags every time? Set any of these in your shell profile (`~/.bashrc` / `~/.zshrc` on Linux & macOS, e.g. `export GDRIVE_PLAY_DIR="$HOME/Videos"`) or Windows Environment Variables, then open a new terminal:

| Variable | Default | Description |
| --- | --- | --- |
| `GDRIVE_PLAY_DIR` | `~/Downloads/gdrive-play` | Folder where downloaded videos are saved |
| `GDRIVE_PLAY_WORKERS` | `4` | Default number of parallel download connections |
| `GDRIVE_PLAY_PLAYER` | auto (`vlc`, then `mpv`) | Default player command (`none` to disable) |
| `GDRIVE_PLAY_NO_INHIBIT` | unset | Set to `1` to disable sleep prevention |

## Troubleshooting

- **`gdrive-play: command not found` / not recognized** — If you just installed `gdrive-play`, close and open a new terminal window (on Linux/macOS you can also run `source ~/.bashrc` or `source ~/.zshrc`) so your terminal picks up the updated `PATH`.
- **"Access denied: this Google Drive file is private"** — Make sure the file's sharing setting in Google Drive is set to **Anyone with the link**.
- **"Google Drive download quota exceeded"** — Too many people have downloaded this file recently. Try again later, or copy the file to your own Google Drive and share the copy.
- **Video player didn't open automatically** — Make sure `vlc` or `mpv` is installed (or pass `--player "<path-to-player>"` if installed in a custom folder), or copy the printed `http://127.0.0.1:...` URL and open it manually (in VLC: `Ctrl+N` on Linux/Windows, `Cmd+N` on macOS).
- **Stalled chunks** — Interrupted downloads are retried automatically every 3 seconds. If your connection drops completely, stop with `Ctrl+C` and run `gdrive-play` (or double-click the `.chunks` file on Linux/Windows) to resume.

### VLC freezes or waits until 100% downloaded on Ubuntu 26.04 (`.mkv` files)

If you are on **Ubuntu 26.04** (or another Linux distro using `libtag2` `2.2.x` / TagLib `2.2.1`) and VLC freezes or refuses to start playing an `.mkv` movie until the entire download finishes, you are hitting a bug in one of VLC's metadata plugins (`libtaglib_plugin.so`).

**Why this happens:** When VLC opens an `.mkv` file, that buggy plugin scans through the entire movie from start to finish before playback begins — forcing `gdrive-play` to download the whole file from Google Drive instead of playing right away.

**How to fix it (safe & reversible):** VLC already has its own built-in `.mkv` reader for video titles, duration, chapters, subtitles, audio tracks, and tags, so disabling `libtaglib_plugin.so` will not affect `.mkv` playback. Open a terminal and run these two commands (this stays disabled even after `apt upgrade`):

```bash
sudo dpkg-divert --local --rename --add /usr/lib/x86_64-linux-gnu/vlc/plugins/meta_engine/libtaglib_plugin.so
sudo /usr/lib/x86_64-linux-gnu/vlc/vlc-cache-gen /usr/lib/x86_64-linux-gnu/vlc/plugins
```

Once you run those commands, partially downloaded `.mkv` files will start playing in VLC immediately.

**To undo this later** (once Ubuntu releases a fixed `libtag2` update), run the same commands with `--remove`:

```bash
sudo dpkg-divert --local --rename --remove /usr/lib/x86_64-linux-gnu/vlc/plugins/meta_engine/libtaglib_plugin.so
sudo /usr/lib/x86_64-linux-gnu/vlc/vlc-cache-gen /usr/lib/x86_64-linux-gnu/vlc/plugins
```

*(Quick alternative: if you prefer not to change VLC's system plugins, you can watch with `mpv` instead by running `gdrive-play --player mpv "<LINK>"`.)*

## How It Works (Under the Hood)

For those curious about why seeking works before the download finishes:

- **Tail-first + head buffer:** Downloads 1 MiB chunks in parallel (4 workers by default), starting with the last 4 MiB (where MKV `Cues` and MP4 `moov` metadata often live) and the first 8 MiB.
- **Local HTTP Range server:** Serves the partially downloaded file from `http://127.0.0.1:<port>/...` so your player sees the full duration and can jump ahead on demand; background workers shift to fetch chunks ahead of your playback position.
- **Resumable cache:** Tracks the source URL and finished chunks in a temporary `<video>.chunks` file next to the video (allowing double-click resume on Linux and Windows) and deletes it once the download reaches 100%.
- **Sleep prevention:** Prevents idle sleep while downloading using `systemd-inhibit` on Linux, `caffeinate` on macOS, and `SetThreadExecutionState` on Windows.

## License

[MIT](LICENSE)
