# Termux power-up — sourced from ~/.zshrc. Everything added in one place.

# --- zoxide: smarter cd. `z partialname` jumps to a frequent dir, `zi` picks interactively.
eval "$(zoxide init zsh)"

# --- modern replacements / shortcuts (your eza/bat aliases stay as they are)
alias top='btop'
alias du-tui='ncdu'
alias disktree='dust'
alias df='duf'
alias lg='lazygit'
alias find='fd'          # fd is faster; real find still at $(which find)
alias serialports='ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null; echo "(USB serial — needs termux-usb for direct access)"'

# =====================================================================
#  External modules over serial / tcpuart
# =====================================================================
# tcpuart (the Android app) bridges your USB-serial adapter to a TCP port.
# These helpers talk to it, with a timestamped log saved under ~/serial-logs/.

# uart <port> [host]   interactive terminal to a tcpuart bridge (default host 127.0.0.1)
#   Ctrl-D to quit. Everything you see is also logged.
uart() {
  local port="${1:?usage: uart <port> [host]}" host="${2:-127.0.0.1}"
  local log=~/serial-logs; mkdir -p "$log"
  log="$log/uart_${host}_${port}_$(date +%Y%m%d_%H%M%S).log"
  print -P "%F{cyan}▶ connecting to $host:$port  (Ctrl-D to quit, logging to ${log/#$HOME/~})%f"
  socat -v -d STDIO,cfmakeraw TCP:"$host":"$port" 2>&1 | tee "$log"
}

# usbserial [baud] [device]   direct USB serial via picocom (prompts Android for USB permission)
#   e.g. usbserial 115200
usbserial() {
  local baud="${1:-115200}" dev="${2:-}"
  if [[ -z "$dev" ]]; then dev=$(ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null | head -1); fi
  [[ -n "$dev" ]] || { echo "no /dev/ttyUSB*|ttyACM* found — use termux-usb -l to list, or use 'uart' via tcpuart"; return 1; }
  print -P "%F{cyan}▶ picocom $dev @ $baud  (Ctrl-A Ctrl-X to quit)%f"
  picocom -b "$baud" "$dev"
}

# send <port> <text...>   fire one line to a tcpuart bridge and show the reply for 2s
send() {
  local port="${1:?usage: send <port> <text>}"; shift
  { print -r -- "$*"; sleep 2; } | socat -t2 STDIO TCP:127.0.0.1:"$port"
}

# --- MQTT (mosquitto) quick helpers for IoT modules
alias mqtt-sub='mosquitto_sub -h 127.0.0.1 -v -t'   # mqtt-sub '#'
alias mqtt-pub='mosquitto_pub -h 127.0.0.1 -t'      # mqtt-pub topic -m msg
