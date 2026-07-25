#!/usr/bin/env bash
set -euo pipefail

RENTRY_URL="${POINTA_RENTRY_URL:-https://rentry.co/pointa-re-88b1756c7cc50cf8}"
SSH_CONFIG="${POINTA_SSH_CONFIG:-/home/user/.ssh/config}"
SSH_HOST="${POINTA_SSH_HOST:-pointa-local}"
LOCAL_URL="${POINTA_LOCAL_URL:-localhost:2222}"
CLOUDFLARED="${POINTA_CLOUDFLARED:-/tmp/cloudflared}"

err() { printf 'pointa-status: %s\n' "$*" >&2; }
need() { command -v "$1" >/dev/null 2>&1 || { err "required command not found: $1"; exit 127; }; }
resolve_endpoint() {
  need sed; need grep; need head
  local page host
  if command -v curl >/dev/null 2>&1; then
    page=$(curl -fsSL --max-time 20 "$RENTRY_URL") || return 1
  elif command -v wget >/dev/null 2>&1; then
    page=$(wget -qO- --timeout=20 "$RENTRY_URL") || return 1
  else
    err "required command not found: curl or wget"; exit 127
  fi
  host=$(printf '%s\n' "$page" | tr '[:space:]<>"\047(){}' '\n' | sed 's/&amp;/\\&/g' | grep -Eio '([a-z0-9-]+\.)*trycloudflare\.com' | head -n1 || true)
  [ -n "$host" ] || return 2
  printf '%s\n' "$host"
}

[ -x "$CLOUDFLARED" ] || { err "cloudflared executable not found or not executable: $CLOUDFLARED"; exit 127; }
[ -r "$SSH_CONFIG" ] || { err "SSH config not readable: $SSH_CONFIG (set POINTA_SSH_CONFIG)"; exit 2; }
need ssh
host=$(resolve_endpoint) || { err "could not resolve a *.trycloudflare.com hostname from $RENTRY_URL"; exit 3; }
err "using endpoint: $host"
"$CLOUDFLARED" access ssh --hostname "$host" --url "$LOCAL_URL" >/tmp/pointa-cloudflared-status.$$.log 2>&1 &
proxy_pid=$!
cleanup(){ if kill -0 "$proxy_pid" 2>/dev/null; then kill "$proxy_pid" 2>/dev/null || true; wait "$proxy_pid" 2>/dev/null || true; fi; }
trap cleanup EXIT INT TERM
sleep "${POINTA_PROXY_START_DELAY:-2}"
if ! kill -0 "$proxy_pid" 2>/dev/null; then err "cloudflared proxy exited early; log follows:"; sed 's/^/  /' /tmp/pointa-cloudflared-status.$$.log >&2 || true; exit 4; fi
ssh -F "$SSH_CONFIG" -o BatchMode=yes -o ConnectTimeout=15 "$SSH_HOST" 'printf "hostname: "; hostname; printf "uptime: "; uptime; printf "cloudflared-notifier: "; (systemctl is-active cloudflared-notifier 2>/dev/null || true); systemctl --no-pager --plain status cloudflared-notifier 2>/dev/null | sed -n "1,5p"'
