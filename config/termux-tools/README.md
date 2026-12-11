# termux-tools

Small, self-contained automation helpers. Each is one script in `bin/`, put on
your PATH by `tools.zsh` (sourced from `~/.zshrc`).

| command | what it does |
|---|---|
| `tmenu`  | fzf palette of all the tools — also bound to **Ctrl-O** |
| `sshm`   | fuzzy-pick an SSH host from `~/.ssh/config` and connect (`sshm -m` = mosh) |
| `ytm`    | yt-dlp download menu (audio mp3 / video / playlist), saves to Downloads |
| `fkill`  | fuzzy-pick processes and kill them (`fkill -9` = SIGKILL) |
| `battwatch` | background battery watcher → notifies on full / low (Termux:API) |
| `backup` | presets: `dotfiles`, `send <files>`, `pull <code>`, `photos`, `cloud <path>` |
| `sermon` | serial monitor over a tcpuart TCP bridge — timestamps + logs + send |
| `mqttdash` | live MQTT dashboard: latest value per topic in a table |
| `mqtt-broker` | start a local mosquitto broker on :1883 for testing (`-d` = background) |
| `serve` | serve a folder over HTTP: HTML renders + live reload, plus `--share` (public URL) and `--seed` (magnet) |
| `share` | open Android's share sheet to send a file/folder to someone (WhatsApp, email, Bluetooth, Nearby…) |
| `nightwatch` | low-power full-screen night-sky screensaver: clock, battery, weather, moon, stocks |

## Rendering HTML folders
`open file.html` hands the file to Android, which downloads it and breaks
relative image paths. Use `serve` instead:
```
serve                 render ./ in the browser on :8080, live-reloads on save
serve ./site 3000     a specific folder / port
serve -n              don't auto-open the browser
```
It injects a tiny poller that reloads the page whenever any file changes, and
also prints a `http://<lan-ip>:port/` URL you can open from your PC.

The links/QR are a status block that **repaints to fit when you resize the
terminal**. It catches `SIGWINCH`, reads the real width, and redraws from an
absolute origin (home + clear screen, explicit CR+LF) so it can never drift or
"staircase" down the screen the way a one-shot print does when you resize it.
Per-request logs are off by default — add `-v` to see them (they scroll, so they
interrupt the repaint). The QR is only drawn when it fits the current width;
otherwise you get the plain link and a hint to zoom out.

Regression test for the resize behaviour (runs `serve` in a pty, resizes it to
many widths, and checks the output never drifts):
```
python ~/.config/termux-tools/lib/test-serve.py
```

## Sharing off the tablet (public URL)
Give someone a link that opens your local site on *their* machine, anywhere —
no root, no port-forwarding. It opens an ssh reverse tunnel to localhost.run
(fallback serveo.net), so it works even behind mobile/carrier NAT:
```
serve --share            serve ./ and also print a temporary https://… URL + QR
serve -s ./site 3000     share a specific folder / port
```
The public URL (and QR code) live only while `serve` is running. Ctrl-C and the
tunnel is gone. Anyone with the link can reach the folder meanwhile — don't
share a directory with secrets in it.

On the https public URL, browsers block any `http://` resources a page pulls in
("mixed content"), which shows up as a page where only the background loads.
When a request comes through the tunnel, `serve` injects
`upgrade-insecure-requests` so the browser retries those over https — this is
only added on tunneled requests, so the local http page is unaffected. If a
page still loads half-empty, its images are referenced by an absolute
`http://…` or a device-local path; make them relative (`img/x.png`, not
`http://127.0.0.1:8080/img/x.png`).

## Seeding a file or folder (magnet link / .torrent)
Hand someone a **magnet link** or **.torrent** for a file or whole folder. Your
tablet is the source: the data is served over the public tunnel as a BEP-19
*webseed*, so any torrent app (qBittorrent, Transmission, …) can pull it — and
because it rides the HTTPS tunnel it works through NAT, unlike raw P2P from a
phone.
```
serve --seed movie.mp4     magnet + .torrent + direct link + QR
serve --seed ./album       seed a whole folder
```
You get three ways to share the same content:
- **Direct link** — `https://…/name`, for anyone with just a browser.
- **.torrent** — `https://…/name.torrent`, resumable and integrity-checked.
- **Magnet** — paste into a torrent client.

Keep `serve` running until the other side finishes; stopping it ends the share.
Only the item you seed is exposed (it's symlinked into a throwaway folder), not
its neighbours.

**What powers these:** `ssh` (tunnel, already installed), and for seeding the
pure-JS `create-torrent`/`parse-torrent` in `../lib/` (no native code, no root)
plus the `qrcode-terminal` command for QR codes. If `node` or those libs are
missing, `--seed` says so and the other modes still work.

## Screensaver (`nightwatch`)
A full-screen, low-power night-sky display (twinkling stars, crescent moon, a
glowing block clock) to leave running when the tablet is idle.
```
nightwatch            big clock + live info (Ctrl-C to quit)
nightwatch --no-net   clock + battery + system only, no network
```
Shows, in a framed panel: big clock + date, battery (level / temp / charging),
moon phase + **sunrise/sunset countdown**, weather (temp / conditions / feels-like
/ humidity), system (RAM / disk / cpu), **Wi-Fi** (SSID / signal / band / speed /
IP), and your stocks. Data comes from **free, keyless APIs** — Open-Meteo
(weather), ip-api.com (locates you), Yahoo Finance (quotes) — plus
`termux-battery-status` / `termux-wifi-connectioninfo` locally.

**It matches your theme.** All colours are read from the active Termux palette
(`~/.termux/colors.properties`) and reload every few seconds, so when you switch
themes with `theme set …` the screensaver re-colours to match — no longer locked
to one look. It uses the terminal's alternate screen (restored on exit),
repaints ~once a second (mostly asleep), and only touches the network every few
minutes, so it's easy on the battery.

Optional config `~/.config/termux-tools/nightwatch.conf`:
```
STOCKS=NVDA,LITE      # tickers (Yahoo symbols)
LAT=45.46             # fix your location (skips IP geolocation)
LON=9.19
CITY=Milano
```

## IoT / serial lab
- `sermon <port>` connects to tcpuart on `127.0.0.1:<port>`; `sermon <host> <port>`
  for a remote bridge. Type a line + Enter to send; logs go to `~/serial-logs/`.
- `mqtt-broker -d` starts a test broker, then `mqttdash '#'` watches every topic.
  Publish with `mqtt-pub topic -m msg` (alias from your power-up file).
- These complement the lighter `uart` / `mqtt-sub` / `mqtt-pub` shell helpers in
  `~/.config/termux-powerup.zsh`.

## Notes
- **battwatch**: run `battwatch & disown`, or add it to `~/.autostart`. It holds
  a wake-lock while running so Android doesn't pause it. Stop it with `fkill`.
- **backup photos / cloud**: edit `REMOTE_SSH` / `RCLONE_REMOTE` at the top of
  `bin/backup` first. `cloud` needs `rclone config` done once.
- **backup send/pull**: uses croc — `send` prints a code, `pull <code>` receives.

## Add your own
Drop a script in `bin/`, `chmod +x` it, and add a line to `tmenu` if you want it
in the palette. That's it.
