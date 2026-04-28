#!/usr/bin/env bash
set -euo pipefail

python3 -m venv /opt/jupyter-venv
/opt/jupyter-venv/bin/pip install --no-cache-dir --upgrade pip setuptools wheel
/opt/jupyter-venv/bin/pip install --no-cache-dir jupyterlab notebook ipykernel
ln -sf /opt/jupyter-venv/bin/jupyter /usr/local/bin/jupyter

npm config set registry "${NPM_CONFIG_REGISTRY:-https://registry.npmmirror.com}"
npm install -g --unsafe-perm \
  @agent-infra/mcp-hub@1.1.0 \
  @agent-infra/mcp-server-browser@1.2.21 \
  chrome-devtools-mcp@0.9.0
npm cache clean --force
