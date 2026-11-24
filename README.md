# Termux setup

My personal Termux environment — tools, colour themes, a theme-aware prompt,
tmux, and a screensaver — in one `install.sh`.

<p align="center">
  <img src="docs/nightwatch.png" width="620" alt="nightwatch screensaver">
</p>

## Screenshots

A greeting from the active theme on every new shell:

<p align="center"><img src="docs/greeting.png" width="560" alt="shell greeting"></p>

Everything is **theme-responsive** — here's the same `nightwatch` screensaver
under Call of the Night, Nord and Dracula (colours come from your active theme):

<p align="center"><img src="docs/themes.png" width="900" alt="nightwatch under three themes"></p>

## Install

On a fresh Termux:

```bash
pkg install -y git
git clone https://github.com/itasimo/termux-setup
cd termux-setup
bash install.sh            # add --no-font to skip the Nerd Font download
```

Then restart Termux (or `exec zsh`).

> Battery / Wi-Fi / notification features need the **Termux:API app** (from
> F-Droid or Play) in addition to the `termux-api` package the installer adds.

## What you get

**Commands** (all on your `PATH`, plus a `Ctrl-O` fuzzy menu — `tmenu`):

| command | what it does |
|---|---|
| `serve` | serve a folder over HTTP so HTML renders (live reload); `--share` gives a public URL, `--seed` makes a magnet/.torrent |
| `nightwatch` | low-power full-screen screensaver: clock, battery, weather, moon, Wi-Fi, stocks — themed to your palette |
| `theme` | colour-theme switcher (`theme help`, `theme set nord`, `theme font …`) |
| `tmenu` | fuzzy menu of every tool (bound to **Ctrl-O**) |
| `sshm` | fuzzy-pick an SSH host and connect (`-m` = mosh) |
| `ytm` | yt-dlp download menu |
| `fkill` | fuzzy-pick and kill processes |
| `battwatch` | background battery watcher → notifies on full/low |
| `backup` | dotfiles / croc send-pull / rsync photos / rclone cloud presets |
| `sermon`, `mqttdash`, `mqtt-broker` | serial-over-TCP + MQTT tools for an IoT/serial lab |

**Styles**
- ~28 colour themes; switch live with `theme set <name>`.
- A prompt that follows the active theme (no fixed colours).
- A greeting shown on each new shell (night-sky ASCII; `theme greet`).
- **tmux** with a theme-responsive status bar and touch/keyboard window
  switching (tap the bar, or **Alt + ← / →**).

## Configure

- Stocks / weather location for `nightwatch`:
  `~/.config/termux-tools/nightwatch.conf`
  ```
  STOCKS=NVDA,LITE
  LAT=45.46
  LON=9.19
  CITY=Milano
  ```
- Backup targets live at the top of `~/.config/termux-tools/bin/backup`.

## tmux cheatsheet

Prefix is **Ctrl-b** (on a tablet: **Volume-Down + B**).

- New window: `Alt+↑` or `Ctrl-b c` · switch: tap the bar or `Alt+←/→`
- Picker (sessions + windows): `Alt+↓` · rename window: `Ctrl-b ,`
- New session: `tmux new -s work` · detach: `Ctrl-b d` · reattach: `tmux attach`
- Reload tmux config: `Ctrl-b r`

## Uninstall / revert

The installer backs up everything it replaces to
`~/.termux-setup-backup/<timestamp>/`. To revert, copy those files back, e.g.:

```bash
cp ~/.termux-setup-backup/<timestamp>/.zshrc  ~/.zshrc
cp ~/.termux-setup-backup/<timestamp>/.tmux.conf ~/.tmux.conf
```

## Notes

- Node libraries for `serve --seed` and QR codes are installed into
  `~/.config/termux-tools/lib` by the installer (`create-torrent`,
  `parse-torrent`, `qrcode-terminal`) — not committed here.
- The image-based greeting style needs you to drop your own PNG in; the default
  (night-sky ASCII) needs nothing.
- `serve --share` tunnels through `localhost.run` / `serveo.net`; `--seed` uses
  free public BitTorrent trackers. Weather/stocks use Open-Meteo, ip-api.com and
  Yahoo Finance (all free, keyless).
