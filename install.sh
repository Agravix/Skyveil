#!/usr/bin/env bash
# Skyveil - one-command Telegram MTProto proxy installer (Fake-TLS, mtg v2 + Docker)
#
#   bash install.sh                        interactive install
#   bash install.sh -p 8443 -d google.com  non-interactive (custom port / domain)
#   bash install.sh link|status|restart|remove

set -euo pipefail

NAME="skyveil"
IMAGE="nineseconds/mtg:2"
CONF_DIR="/etc/skyveil"
CONF="$CONF_DIR/config.env"
LOG="/tmp/skyveil.log"

# ---------- colors ----------
R=$'\e[0m'; B=$'\e[1m'; DIM=$'\e[2m'
RED=$'\e[38;5;203m'; GRN=$'\e[38;5;84m'; YEL=$'\e[38;5;221m'
CYN=$'\e[38;5;51m'; BLU=$'\e[38;5;75m'; PUR=$'\e[38;5;141m'; PNK=$'\e[38;5;213m'

STEP=0; TOTAL=6
step() { STEP=$((STEP+1)); echo -e "\n${B}${PUR}[${STEP}/${TOTAL}]${R} ${B}$*${R}"; }
ok()   { echo -e "  ${GRN}✔${R} $*"; }
warn() { echo -e "  ${YEL}⚠${R} $*"; }
die()  { echo -e "\n  ${RED}✘ $*${R}\n" >&2; exit 1; }

# run a command with a spinner; output goes to $LOG
run() {
  local msg=$1; shift
  ( "$@" >>"$LOG" 2>&1 ) &
  local pid=$! i=0 f=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  while kill -0 "$pid" 2>/dev/null; do
    printf "\r  ${CYN}%s${R} %s" "${f[i++ % 10]}" "$msg"; sleep 0.1
  done
  if wait "$pid"; then printf "\r  ${GRN}✔${R} %-50s\n" "$msg"
  else printf "\r  ${RED}✘${R} %-50s\n" "$msg"; die "Failed. See log: $LOG"; fi
}

banner() {
  clear 2>/dev/null || true
  local c=(51 45 81 111 141 177)
  local L=(
' ███████╗██╗  ██╗██╗   ██╗██╗   ██╗███████╗██╗██╗     '
' ██╔════╝██║ ██╔╝╚██╗ ██╔╝██║   ██║██╔════╝██║██║     '
' ███████╗█████╔╝  ╚████╔╝ ██║   ██║█████╗  ██║██║     '
' ╚════██║██╔═██╗   ╚██╔╝  ╚██╗ ██╔╝██╔══╝  ██║██║     '
' ███████║██║  ██╗   ██║    ╚████╔╝ ███████╗██║███████╗'
' ╚══════╝╚═╝  ╚═╝   ╚═╝     ╚═══╝  ╚══════╝╚═╝╚══════╝')
  echo
  for i in "${!L[@]}"; do echo -e "\e[1;38;5;${c[i]}m${L[i]}${R}"; done
  echo -e "\n  ${B}${BLU}Telegram MTProto Proxy${R} ${DIM}•${R} ${PNK}Fake-TLS${R} ${DIM}•${R} ${GRN}One Command${R}"
  echo -e "  ${DIM}github.com/Agravix/Skyveil${R}\n"
}

need_root() { [[ $EUID -eq 0 ]] || die "Run as root:  sudo bash install.sh"; }

get_ip() {
  curl -4 -fsS --max-time 8 https://api.ipify.org 2>/dev/null \
  || curl -4 -fsS --max-time 8 https://ifconfig.me 2>/dev/null \
  || hostname -I | awk '{print $1}'
}

port_in_use() { ss -lnt 2>/dev/null | awk '{print $4}' | grep -qE "[:.]$1\$"; }

install_docker() {
  command -v docker >/dev/null 2>&1 && { ok "Docker already installed"; return; }
  run "Installing Docker" bash -c 'curl -fsSL https://get.docker.com | sh'
  systemctl enable --now docker >/dev/null 2>&1 || true
}

open_firewall() {
  local p=$1
  if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
    ufw allow "$p"/tcp >/dev/null && ok "ufw: opened TCP $p"
  elif command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active -q firewalld; then
    firewall-cmd --permanent --add-port="$p"/tcp >/dev/null && firewall-cmd --reload >/dev/null && ok "firewalld: opened TCP $p"
  else
    warn "No active local firewall. If your provider has a cloud firewall, open TCP $p there."
  fi
}

box() {  # box <ip> <port> <secret>
  local ip=$1 port=$2 sec=$3
  local tg="tg://proxy?server=$ip&port=$port&secret=$sec"
  local web="https://t.me/proxy?server=$ip&port=$port&secret=$sec"
  echo
  echo -e "  ${B}${GRN}╭──────────────────────────────────────────────╮${R}"
  echo -e "  ${B}${GRN}│${R}   ${B}✅  Your proxy is ready${R}                      ${B}${GRN}│${R}"
  echo -e "  ${B}${GRN}╰──────────────────────────────────────────────╯${R}"
  echo -e "  ${CYN}Server${R}  ${B}$ip${R}"
  echo -e "  ${CYN}Port  ${R}  ${B}$port${R}"
  echo -e "  ${CYN}Secret${R}  ${DIM}$sec${R}"
  echo
  echo -e "  ${PNK}${B}Tap to connect:${R}"
  echo -e "  ${BLU}$web${R}"
  echo -e "  ${DIM}$tg${R}"
  echo
  echo -e "  ${DIM}Show again:  bash install.sh link   |   Remove:  bash install.sh remove${R}\n"
}

show_link() {
  [[ -f $CONF ]] || die "Skyveil is not installed yet."
  # shellcheck disable=SC1090
  source "$CONF"
  box "$(get_ip)" "$PORT" "$SECRET"
}

do_install() {
  local port="" domain=""
  while getopts "p:d:" o; do
    case $o in p) port=$OPTARG ;; d) domain=$OPTARG ;; *) ;; esac
  done
  : > "$LOG"
  banner
  need_root

  step "Settings"
  if [[ -z $port ]]; then
    read -rp "  ${CYN}?${R} Port ${DIM}(Enter = 443)${R}: " port; port=${port:-443}
  fi
  [[ $port =~ ^[0-9]+$ && $port -ge 1 && $port -le 65535 ]] || die "Invalid port"
  if [[ -z $domain ]]; then
    read -rp "  ${CYN}?${R} Fake-TLS domain ${DIM}(Enter = google.com)${R}: " domain; domain=${domain:-google.com}
  fi
  ok "Port ${B}$port${R}  •  Domain ${B}$domain${R}"

  step "Docker"
  need_root; install_docker

  step "Preparing port"
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  port_in_use "$port" && die "Port $port is already in use. Pick another one."
  ok "Port $port is free"

  step "Downloading & generating secret"
  run "Pulling mtg image" docker pull "$IMAGE"
  local secret; secret=$(docker run --rm "$IMAGE" generate-secret --hex "$domain" | tr -d '\r\n')
  [[ -n $secret ]] || die "Secret generation failed"
  ok "Secret generated"

  step "Starting proxy"
  run "Launching container" docker run -d --name "$NAME" --restart always \
      -p "$port":3128 "$IMAGE" \
      simple-run -n 1.1.1.1 -i prefer-ipv4 0.0.0.0:3128 "$secret"
  mkdir -p "$CONF_DIR"
  printf 'PORT=%s\nSECRET=%s\nDOMAIN=%s\n' "$port" "$secret" "$domain" > "$CONF"
  chmod 600 "$CONF"

  step "Firewall"
  open_firewall "$port"
  sleep 2
  docker ps --format '{{.Names}}' | grep -qx "$NAME" || die "Container not running. Check: docker logs $NAME"

  box "$(get_ip)" "$port" "$secret"
}

case "${1:-}" in
  link)    show_link ;;
  status)  docker ps -a --filter "name=$NAME" --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' ;;
  restart) need_root; docker restart "$NAME" >/dev/null && echo -e "${GRN}✔ Restarted${R}" ;;
  remove)  need_root; docker rm -f "$NAME" >/dev/null 2>&1 || true; rm -rf "$CONF_DIR"; echo -e "${GRN}✔ Removed${R}" ;;
  *)       do_install "$@" ;;
esac
