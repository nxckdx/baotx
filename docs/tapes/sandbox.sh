#!/usr/bin/env bash
# Starts two throwaway OpenBao dev servers ("prod" and "staging") with made-up
# data and writes a demo HOME with a baotx config pointing at them.
# Nothing here touches your real config or tokens.
# Usage: docs/tapes/sandbox.sh start <dir> | stop <dir>
set -euo pipefail
cmd=${1:?start|stop}; dir=${2:?dir}

if [ "$cmd" = stop ]; then
  for p in "$dir"/*.pid; do [ -f "$p" ] && kill "$(cat "$p")" 2>/dev/null || true; done
  exit 0
fi

mkdir -p "$dir/home"
i=0
for name in prod staging; do
  port=$((18200 + 100 * i)); i=$((i + 1))  # dev mode also binds port+1
  bao server -dev -dev-root-token-id=root -dev-listen-address="127.0.0.1:$port" \
    >"$dir/$name.log" 2>&1 &
  echo $! >"$dir/$name.pid"
  export BAO_ADDR="http://127.0.0.1:$port" BAO_TOKEN=root
  for _ in $(seq 50); do bao status >/dev/null 2>&1 && break; sleep 0.2; done
  bao auth enable userpass >/dev/null
  bao policy write app - >/dev/null <<POL
path "secret/*" { capabilities = ["read", "list"] }
POL
  bao write auth/userpass/users/jane password=demo policies=app >/dev/null
  bao kv put secret/app/db username="app_$name" password="not-a-real-password" >/dev/null
done

cat >"$dir/home/.baoconfig.yaml" <<CFG
cli_tool: "bao"
token_storage: "plain"
clusters:
  prod:
    address: "http://127.0.0.1:18200"
    login: "userpass"
    username: "jane"
  staging:
    address: "http://127.0.0.1:18300"
    login: "userpass"
    username: "jane"
CFG
