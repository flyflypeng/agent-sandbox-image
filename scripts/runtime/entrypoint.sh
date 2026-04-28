#!/usr/bin/env bash
set -euo pipefail

export USER="${USER:-gem}"
export HOME="/home/${USER}"
export WORKSPACE="${WORKSPACE:-${HOME}}"
export DISPLAY="${DISPLAY:-:99.0}"
export DISPLAY_WIDTH="${DISPLAY_WIDTH:-1280}"
export DISPLAY_HEIGHT="${DISPLAY_HEIGHT:-1024}"
export DISPLAY_DEPTH="${DISPLAY_DEPTH:-24}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/runtime-${USER}}"
export LOG_DIR="${LOG_DIR:-/var/log/gem}"
export PUBLIC_PORT="${PUBLIC_PORT:-8080}"
export VNC_SERVER_PORT="${VNC_SERVER_PORT:-5900}"
export WEBSOCKET_PROXY_PORT="${WEBSOCKET_PROXY_PORT:-6080}"
export GEM_SERVER_PORT="${GEM_SERVER_PORT:-8088}"
export SANDBOX_SRV_PORT="${SANDBOX_SRV_PORT:-8091}"
export MCP_HUB_PORT="${MCP_HUB_PORT:-8079}"
export MCP_SERVER_BROWSER_PORT="${MCP_SERVER_BROWSER_PORT:-8100}"
export JUPYTER_LAB_PORT="${JUPYTER_LAB_PORT:-8888}"
export CODE_SERVER_PORT="${CODE_SERVER_PORT:-8200}"
export TERMINAL_PORT="${TERMINAL_PORT:-7681}"
export BROWSER_REMOTE_DEBUGGING_PORT="${BROWSER_REMOTE_DEBUGGING_PORT:-9222}"
export BROWSER_EXECUTABLE_PATH="${BROWSER_EXECUTABLE_PATH:-/usr/local/bin/browser}"
export BROWSER_EXTRA_ARGS="${BROWSER_EXTRA_ARGS:-}"
export BROWSER_USER_AGENT="${BROWSER_USER_AGENT:-Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36}"
export PROXY_SERVER="${PROXY_SERVER:-}"
export DNS_OVER_HTTPS_TEMPLATES="${DNS_OVER_HTTPS_TEMPLATES:-}"
export HOMEPAGE="${HOMEPAGE:-}"
export AUTOSTART_JUPYTER="$([ "${DISABLE_JUPYTER:-false}" != "true" ] && echo true || echo false)"
export AUTOSTART_CODE_SERVER="$([ "${DISABLE_CODE_SERVER:-false}" != "true" ] && echo true || echo false)"
export AUTOSTART_OBSIDIAN="$([ "${ENABLE_OBSIDIAN:-false}" = "true" ] && echo true || echo false)"

mkdir -p "${WORKSPACE}" "${LOG_DIR}" "${XDG_RUNTIME_DIR}" "${HOME}/.config/browser" "${HOME}/.config/code-server"
chown -R "${USER}:${USER}" "${WORKSPACE}" "${LOG_DIR}" "${XDG_RUNTIME_DIR}" "${HOME}"
chmod 0700 "${XDG_RUNTIME_DIR}"

envsubst '${MCP_SERVER_BROWSER_PORT} ${BROWSER_REMOTE_DEBUGGING_PORT}' \
  < /opt/gem/templates/mcp-hub.json.template \
  > /opt/gem/mcp-hub.json

envsubst '${PUBLIC_PORT} ${SANDBOX_SRV_PORT} ${WEBSOCKET_PROXY_PORT} ${CODE_SERVER_PORT} ${TERMINAL_PORT} ${JUPYTER_LAB_PORT} ${MCP_HUB_PORT} ${BROWSER_REMOTE_DEBUGGING_PORT}' \
  < /opt/gem/templates/nginx.conf.template \
  > /opt/gem/nginx.conf

exec /usr/bin/tini -- /usr/bin/supervisord -n -c /opt/gem/supervisord.conf
