#!/usr/bin/env bash
# Skyveil - one-command Telegram MTProto proxy installer (fake-TLS, powered by mtg v2 + Docker)
# Usage:
#   bash install.sh                      # interactive
#   bash install.sh -p 8443 -d google.com
#   bash install.sh link | status | restart | remove

set -euo pipefail

NAME="skyveil"
IMAGE="nineseconds/mtg:2"
CONF_DIR="/etc/skyveil"
CONF="$CONF_DIR/config.env"

C0=$'\e[0m'; C1=$'\e[1;36m'; C2=$'\e[1;32m'; C3=$'\e[1;31m'; C4=$'\e[1;33m'
say()  { echo -e "${C1}[*]${C0} $*"; }
ok()   { echo -e "${C2}[✔]${C0} $*"; }
warn() { echo -e "${C4}[!]${C0} $*"; }
die()  { echo -e "${C3}[✘]${C0} $*" >&2; exit 1; }

banner() {
cat <<'EOF'

 ███████╗██╗  ██╗██╗   ██╗██╗   ██╗███████╗██╗██╗
 ██╔════╝██║ ██╔╝╚██╗ ██╔╝██║   ██║██╔════╝██║██║
 ███████╗█████╔╝  ╚████╔╝ ██║   ██║█████╗  ██║██║     
 ╚════██║██╔═██╗   ╚██╔╝  ╚██╗ ██╔╝██╔══╝  ██║██║     
 ███████║██║  ██╗   ██║    ╚████╔╝ ███████╗██║███████╗
 ╚══════╝╚═╝  ╚═╝   ╚═╝     ╚═══╝  ╚══════╝╚═╝╚══════╝
        Telegram MTProto Proxy  •  github.com/Agravix/Skyveil

EOF
}

need_root() { [[ $EUID -eq 0 ]] || die "Run as root (use: sudo bash install.sh)"; }

get_ip() {
  curl -4 -fsS --max-time 8 https://api.ipify.org 2>/dev/null \
  || curl -4 -fsS --max-time 8 https://ifconfig.me 2>/dev/null \
  || hostname -I | awk '{print $1}'
}

port_in_use() { ss -lnt 2>/dev/null | awk '{print $4}' | grep -qE "[:.]$1\$"; }

install_docker() {
  if command -v docker >/dev/null 2>&1; then return; fi
  say "Installing Docker..."
  curl -fsSL https://get.docker.com | sh >/dev/null
  systemctl enable --now docker >/dev/null 2>&1 || true
}

open_firewall() {
  local p=$1
  if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
    ufw allow "$p"/tcp >/dev/null && ok "ufw: port $p opened"
  elif command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active -q firewalld; then
    firewall-cmd --permanent --add-port="$p"/tcp >/dev/null && firewall-cmd --reload >/dev/null && ok "firewalld: port $p opened"
  else
    warn "No active firewall detected. If your provider has a cloud firewall, open TCP $p there."
  fi
}

show_link() {
  [[ -f $CONF ]] || die "Not installed yet."
  # shellcheck disable=SC1090
  source "$CONF"
  local ip; ip=$(get_ip)
  echo
  echo -e "${C2}════════════ YOUR PROXY ════════════${C0}"
  echo -e " Server : ${C1}$ip${C0}"
  echo -e " Port   : ${C1}$PORT${C0}"
  echo -e " Secret : ${C1}$SECRET${C0}"
  echo
  echo -e " ${C4}tg://proxy?server=$ip&port=$PORT&secret=$SECRET${C0}"
  echo -e " ${C4}https://t.me/proxy?server=$ip&port=$PORT&secret=$SECRET${C0}"
  echo -e "${C2}════════════════════════════════════${C0}"
  echo
}

do_install() {
  local port="" domain=""
  while getopts "p:d:" o; do
    case $o in p) port=$OPTARG ;; d) domain=$OPTARG ;; *) ;; esac
  done

  banner
  need_root
  install_docker

  if [[ -z $port ]]; then
    read -rp "Port (Enter = 443): " port
    port=${port:-443}
  fi
  [[ $port =~ ^[0-9]+$ && $port -ge 1 && $port -le 65535 ]] || die "Invalid port"

  # remove old container first so its port is free
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  port_in_use "$port" && die "Port $port is already in use. Choose another one."

  if [[ -z $domain ]]; then
    read -rp "Fake-TLS domain (Enter = google.com): " domain
    domain=${domain:-google.com}
  fi

  say "Pulling image..."
  docker pull -q "$IMAGE" >/dev/null
  say "Generating secret..."
  local secret; secret=$(docker run --rm "$IMAGE" generate-secret --hex "$domain" | tr -d '\r\n')
  [[ -n $secret ]] || die "Secret generation failed"

  say "Starting proxy..."
  docker run -d --name "$NAME" --restart always \
    -p "$port":3128 "$IMAGE" \
    simple-run -n 1.1.1.1 -i prefer-ipv4 0.0.0.0:3128 "$secret" >/dev/null

  mkdir -p "$CONF_DIR"
  printf 'PORT=%s\nSECRET=%s\nDOMAIN=%s\n' "$port" "$secret" "$domain" > "$CONF"
  chmod 600 "$CONF"

  open_firewall "$port"
  sleep 2
  docker ps --format '{{.Names}}' | grep -qx "$NAME" || die "Container failed. Check: docker logs $NAME"
  ok "Proxy is running."
  show_link
}

case "${1:-}" in
  link)    show_link ;;
  status)  docker ps -a --filter "name=$NAME" --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' ;;
  restart) need_root; docker restart "$NAME" && ok "Restarted" ;;
  remove)  need_root; docker rm -f "$NAME" >/dev/null 2>&1 || true; rm -rf "$CONF_DIR"; ok "Removed" ;;
  *)       do_install "$@" ;;
esac
