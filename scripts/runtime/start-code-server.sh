#!/usr/bin/env bash
set -euo pipefail

exec /usr/bin/code-server \
  --bind-addr "0.0.0.0:${CODE_SERVER_PORT}" \
  --disable-update-check \
  --disable-getting-started-override \
  --trusted-origins "*" \
  --auth=none \
  --user-data-dir="${HOME}/.config/code-server/vscode" \
  --disable-telemetry \
  --disable-workspace-trust \
  "${WORKSPACE}"
