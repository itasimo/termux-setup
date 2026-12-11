#!/data/data/com.termux/files/usr/bin/bash
# install.sh — set up a fresh Termux with my tools, themes, prompt and tmux.
#
#   bash install.sh            full setup (downloads a Nerd Font for icons)
#   bash install.sh --no-font  skip the Nerd Font download
#
# Safe to re-run: it backs up anything it replaces to ~/.termux-setup-backup/<time>/.
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/config"
TS="$(date +%Y%m%d-%H%M%S)"
BK="$HOME/.termux-setup-backup/$TS"
NO_FONT=0; [ "${1:-}" = "--no-font" ] && NO_FONT=1

c()   { printf '\n\033[1;36m▶ %s\033[0m\n' "$*"; }
ok()  { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn(){ printf '  \033[33m!\033[0m %s\n' "$*"; }

case "${PREFIX:-}" in
  *com.termux*) : ;;
  *) warn "This doesn't look like Termux. It's built for Termux — continuing anyway." ;;
esac

backup() {  # back up a file/dir before we overwrite it
  [ -e "$1" ] || return 0
  local rel="${1#$HOME/}"
  mkdir -p "$BK/$(dirname "$rel")"
  cp -r "$1" "$BK/$rel" 2>/dev/null || true
}

# ── 1. packages ──────────────────────────────────────────────────────────────
c "Installing packages (a few minutes on a fresh install)…"
pkg update -y >/dev/null 2>&1 || warn "pkg update had issues (continuing)"
CORE="zsh git tmux python nodejs-lts termux-api openssh fzf curl unzip"
if pkg install -y $CORE >/dev/null 2>&1; then ok "core packages"; else
  warn "core install failed; trying 'nodejs' instead of 'nodejs-lts'"
  pkg install -y zsh git tmux python nodejs termux-api openssh fzf curl unzip >/dev/null 2>&1 \
    && ok "core packages" || warn "some core packages failed — re-run after 'pkg update'"
fi
# nice-to-haves used by individual tools (best effort — not all exist everywhere)
EXTRA="chafa eza zoxide fd croc rclone yt-dlp lazygit btop mosquitto socat picocom tealdeer zip"
for p in $EXTRA; do
  pkg install -y "$p" >/dev/null 2>&1 && ok "$p" || warn "skipped $p (optional)"
done

# ── 2. zsh + oh-my-zsh + plugins ─────────────────────────────────────────────
c "Setting up oh-my-zsh + plugins…"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended \
    >/dev/null 2>&1 && ok "oh-my-zsh" || warn "oh-my-zsh install failed (prompt/plugins may be reduced)"
else
  ok "oh-my-zsh already present"
fi
ZC="$HOME/.oh-my-zsh/custom/plugins"; mkdir -p "$ZC"
clone(){ if [ -d "$ZC/$1" ]; then ok "$1 (present)"; else
  git clone --depth=1 "$2" "$ZC/$1" >/dev/null 2>&1 && ok "$1" || warn "plugin $1 skipped"; fi; }
clone zsh-autosuggestions     https://github.com/zsh-users/zsh-autosuggestions
clone zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting
clone zsh-fzf-history-search  https://github.com/joshskidmore/zsh-fzf-history-search
clone zsh-autocomplete        https://github.com/marlonrichert/zsh-autocomplete

# ── 3. deploy configs ────────────────────────────────────────────────────────
c "Deploying configs (backing up anything replaced)…"
mkdir -p "$HOME/.config" "$HOME/.termux"
for d in termux-tools termux-themes; do
  backup "$HOME/.config/$d"; rm -rf "$HOME/.config/$d"; cp -r "$SRC/$d" "$HOME/.config/$d"
done
backup "$HOME/.config/termux-powerup.zsh"; cp "$SRC/termux-powerup.zsh" "$HOME/.config/termux-powerup.zsh"
backup "$HOME/.tmux.conf";                  cp "$SRC/tmux.conf"          "$HOME/.tmux.conf"
backup "$HOME/.termux/termux.properties";   cp "$SRC/termux/termux.properties" "$HOME/.termux/termux.properties"
backup "$HOME/.zshrc";                       cp "$SRC/zshrc"              "$HOME/.zshrc"
backup "$HOME/.autostart";                   cp "$SRC/autostart"          "$HOME/.autostart"
chmod +x "$HOME/.config/termux-tools/bin/"* 2>/dev/null
chmod +x "$HOME/.config/termux-themes/theme" "$HOME/.config/termux-themes/themes/"*/greeting.sh 2>/dev/null
ok "configs in place"
printf '  \033[90mbackup of replaced files: %s\033[0m\n' "$BK"

# ── 4. Node libraries (serve --seed / QR / torrent helpers) ──────────────────
c "Installing Node libraries for serve + helpers…"
if command -v node >/dev/null 2>&1; then
  ( cd "$HOME/.config/termux-tools/lib" \
    && node "$PREFIX/lib/node_modules/npm/bin/npm-cli.js" install --no-audit --no-fund >/dev/null 2>&1 ) \
    && ok "node libs" || warn "npm install failed — 'serve --seed' and QR codes need it"
else
  warn "node missing; skipped (install nodejs, then: cd ~/.config/termux-tools/lib && npm install)"
fi

# ── 5. Nerd Font (icons, powerline arrows) ───────────────────────────────────
if [ "$NO_FONT" = 0 ] && [ ! -f "$HOME/.termux/font.ttf" ]; then
  c "Fetching a Nerd Font (icons + powerline)…"
  tmp="$(mktemp -d)"
  if curl -fsSL -o "$tmp/f.zip" "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.3.0/Hack.zip" \
     && unzip -oq "$tmp/f.zip" -d "$tmp/font" 2>/dev/null; then
    f="$(find "$tmp/font" -iname '*NerdFontMono-Regular.ttf' | head -1)"
    [ -z "$f" ] && f="$(find "$tmp/font" -iname '*.ttf' | head -1)"
    [ -n "$f" ] && cp "$f" "$HOME/.termux/font.ttf" && ok "Nerd Font installed" || warn "font extract failed"
  else
    warn "font download failed — set a Nerd Font later via Termux Style, or re-run"
  fi
  rm -rf "$tmp"
else
  [ -f "$HOME/.termux/font.ttf" ] && ok "font already present (kept)"
fi

# ── 6. apply theme + shell + settings ────────────────────────────────────────
c "Applying theme and settings…"
bash "$HOME/.config/termux-themes/theme" set call-of-the-night >/dev/null 2>&1 \
  && ok "theme: call-of-the-night (change with: theme set <name>)" || warn "theme apply failed"
if command -v chsh >/dev/null 2>&1; then
  chsh -s zsh >/dev/null 2>&1 && ok "default shell → zsh" || warn "couldn't set zsh (run: chsh -s zsh)"
fi
command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings || true

c "Done."
cat <<'EOF'
  Restart Termux (or run:  exec zsh) to enter your setup.

  First things to try:
    theme help            list / switch colour themes
    tmenu   (or Ctrl-O)   menu of all the tools
    serve                 render the current folder in the browser
    nightwatch            full-screen screensaver (clock/weather/stocks)

  Session switching in tmux: tap the bottom bar, or Alt + ← / →.
  Note: battery/Wi-Fi info needs the "Termux:API" app (F-Droid/Play), not just
  the termux-api package.
EOF
