#!/usr/bin/env bash
# Call of the Night greeting. Two styles:
#   city   moon over the city (ASCII art)
#   image  greeting.png drawn with chafa (cropped from wallpaper.png)
# Switch with:  theme style city  /  theme style image
# (the choice is saved in greeting.style next to this file)

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMG="$DIR/greeting.png"
STYLE="$(cat "$DIR/greeting.style" 2>/dev/null || echo city)"
MAX_WIDTH=70   # max image width in columns (height is fitted to the screen automatically)

e=$'\e'
moon="${e}[38;2;255;217;138m"
star="${e}[38;2;207;198;232m"
city="${e}[38;2;74;66;112m"
pink="${e}[38;2;255;95;162m"
cyan="${e}[38;2;94;224;240m"
dim="${e}[38;2;107;95;153m"
r="${e}[0m"
i_moon=$''; i_clock=$''

hour=$(date +%H); hour=$((10#$hour))
if (( hour >= 22 || hour < 4 )); then
  msg="The night is still young — let's not waste it."
elif (( hour < 6 )); then
  msg="Dawn is coming. Just a little longer in the dark."
elif (( hour >= 19 )); then
  msg="The sun is gone. The night belongs to us now."
else
  msg="Daylight is for sleeping. Come back when the stars are out."
fi

show_city() {
  cat <<EOF
${star}   ✦        ·            ·  ${moon}  ▄▄▄▄${r}
${star}       ·          ✧         ${moon}▄██▀▀${r}
${star}  ·         ✦               ${moon}██${r}
${star}      ·            ·        ${moon}▀██▄▄${r}
${star}   ✧          ·        ✦    ${moon}  ▀▀▀▀${r}
${city}      ▄▄▄           ▄▄▄${r}
${city}  ▄▄▄ █${pink}▪${city}█  ▄▄▄▄     █${cyan}▪${city}█    ▄▄▄${r}
${city}  █${cyan}▪${city}█ ███  █${pink}▪${city}${cyan}▪${city}█ ▄▄▄ ███    █${pink}▪${city}█${r}
${city}▄▄███▄███▄▄████▄█${cyan}▪${city}█▄███▄▄▄▄███▄▄${r}
EOF
}

show_image() {
# Measure the terminal: rows, columns and its size in pixels.
# The pixel size tells us the real shape of a character cell, so the
# image isn't stretched (cells are taller/wider on different devices).
read -r rows cols xpix ypix < <(python3 - <<'PY' 2>/dev/null
import fcntl, termios, struct, os
for fd in (1, 0, 2):
    try:
        print(*struct.unpack('HHHH', fcntl.ioctl(fd, termios.TIOCGWINSZ, b'\0' * 8))); break
    except OSError:
        pass
else:
    fd = os.open('/dev/tty', os.O_RDONLY)
    print(*struct.unpack('HHHH', fcntl.ioctl(fd, termios.TIOCGWINSZ, b'\0' * 8)))
PY
)
(( ${rows:-0} > 0 )) || rows=$(tput lines 2>/dev/null || echo 24)
(( ${cols:-0} > 0 )) || cols=$(tput cols 2>/dev/null || echo 80)

# Cell width / cell height. If the terminal doesn't report pixels, use
# FONT_RATIO (set it by hand if the image still looks stretched: lower = wider).
if (( ${xpix:-0} > 0 && ${ypix:-0} > 0 )); then
  font_ratio="$(( xpix * rows ))/$(( ypix * cols ))"
else
  font_ratio="${FONT_RATIO:-1/2}"
fi

# Fit inside the screen, leaving room for the text below the image
w=$(( cols - 4 < MAX_WIDTH ? cols - 4 : MAX_WIDTH ))
h=$(( rows - 7 ))
(( h < 8 )) && h=8

chafa --format symbols --colors full --symbols block+border+space \
      --probe off --font-ratio "$font_ratio" -s "${w}x${h}" "$IMG" | sed 's/^/  /'
}

clear
echo
if [[ "$STYLE" == image ]] && command -v chafa >/dev/null && [[ -f "$IMG" ]]; then
  show_image
else
  show_city   # also the fallback if chafa or the image is missing
fi

cat <<EOF

  ${dim}${msg}${r}
  ${moon}${i_moon}${r} $(date '+%a %d %b  %H:%M')   ${cyan}${i_clock}${r} $(uptime -p | sed 's/^up //')

EOF
