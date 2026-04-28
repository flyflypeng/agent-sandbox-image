# Agent Sandbox Image

An open-source all-in-one container image for running AI agents and agent tools. The project aims to provide an experience close to `agent-infra/sandbox` AIO Sandbox while keeping the Dockerfile, scripts, configuration, and runtime assets fully visible and maintainable.

> [!NOTE]
> This is the minimum usable release. Core services, the web entrypoint, and MCP/browser tooling are available. The full upstream `/v1` Sandbox API is not open source, so this image currently ships a lightweight compatibility API.

## Features

- Ubuntu 24.04 base image
- Google Chrome + Chrome DevTools Protocol
- TigerVNC, noVNC, and openbox desktop
- code-server web IDE
- JupyterLab / Notebook Python environment
- ttyd web terminal
- MCP Hub, Browser MCP, and Chrome DevTools MCP
- Obsidian desktop app through noVNC
- nginx as a single public HTTP entrypoint on port `8080`
- Open Dockerfile, scripts, config templates, static UI, and lightweight API

## Quick Start

Build the image:

```bash
docker build -t agent-sandbox-image:ubuntu24 .
```

Run the container:

```bash
docker run --rm -d \
  --name agent-sandbox \
  --security-opt seccomp=unconfined \
  --shm-size=2g \
  -p 8080:8080 \
  agent-sandbox-image:ubuntu24
```

Open the services:

| Path | Description |
|---|---|
| `http://localhost:8080/` | Unified dashboard |
| `http://localhost:8080/healthz` | Health check |
| `http://localhost:8080/vnc/` | noVNC desktop |
| `http://localhost:8080/code-server/` | code-server |
| `http://localhost:8080/terminal/` | Web terminal |
| `http://localhost:8080/jupyter/` | JupyterLab |
| `http://localhost:8080/json/version` | Chrome CDP metadata |
| `http://localhost:8080/mcp` | MCP Hub endpoint |

## Repository Layout

```text
.
├── Dockerfile
├── config/
│   ├── apt-retries.conf
│   ├── mcp-hub.json.template
│   ├── nginx.conf.template
│   └── supervisord.conf
├── scripts/
│   ├── build/
│   │   ├── install-agent-tools.sh
│   │   ├── install-system-packages.sh
│   │   └── setup-sandbox-user.sh
│   └── runtime/
│       ├── entrypoint.sh
│       ├── start-browser.sh
│       ├── start-code-server.sh
│       ├── start-jupyter.sh
│       ├── start-mcp-hub.sh
│       └── start-obsidian.sh
├── src/
│   └── sandbox_lite_api.py
└── web/
    └── homepage.html
```

The Dockerfile now focuses on image stages, dependency installation, asset copying, permissions, and the entrypoint. Runtime scripts and configuration files live in first-class project files and are copied into the image during build.

## Build Design

The image uses two stages:

| Stage | Purpose |
|---|---|
| `deb-downloader` | Downloads Obsidian and code-server `.deb` packages |
| `runtime` | Installs system packages and agent tools, then copies runtime assets |

Override package versions:

```bash
docker build \
  --build-arg OBSIDIAN_VERSION=1.12.7 \
  --build-arg CODE_SERVER_VERSION=4.106.3 \
  -t agent-sandbox-image:ubuntu24 .
```

Use internal artifact mirrors:

```bash
docker build \
  --build-arg OBSIDIAN_DEB_URL=https://example.com/obsidian.deb \
  --build-arg CODE_SERVER_DEB_URL=https://example.com/code-server.deb \
  -t agent-sandbox-image:ubuntu24 .
```

## Runtime Services

Startup flow:

```text
entrypoint.sh -> tini -> supervisord -> runtime services
```

Main supervised services:

| Service | Purpose | Default port |
|---|---|---:|
| `xvnc` | Virtual desktop | `5900` |
| `websockify` | noVNC WebSocket proxy | `6080` |
| `browser` | Chrome browser and CDP | `9222` |
| `nginx` | Public HTTP entrypoint | `8080` |
| `sandbox-api` | Lightweight `/v1` compatibility API | `8091` |
| `gem-api` | Lightweight compatibility service | `8088` |
| `code-server` | Web IDE | `8200` |
| `terminal` | Web terminal | `7681` |
| `jupyter` | JupyterLab | `8888` |
| `mcp-server-browser` | Browser MCP service | `8100` |
| `mcp-hub` | MCP aggregation endpoint | `8079` |
| `obsidian` | Obsidian GUI app | - |

## Common Environment Variables

| Variable | Default | Description |
|---|---|---|
| `WORKSPACE` | `/home/gem` | Workspace directory |
| `DISPLAY_WIDTH` | `1280` | Virtual desktop width |
| `DISPLAY_HEIGHT` | `1024` | Virtual desktop height |
| `PROXY_SERVER` | empty | Chrome proxy server |
| `DNS_OVER_HTTPS_TEMPLATES` | empty | Chrome DoH templates |
| `HOMEPAGE` | empty | Chrome startup page |
| `BROWSER_EXTRA_ARGS` | empty | Extra Chrome arguments |
| `DISABLE_JUPYTER` | `false` | Disable Jupyter autostart |
| `DISABLE_CODE_SERVER` | `false` | Disable code-server autostart |
| `ENABLE_OBSIDIAN` | `false` | Autostart Obsidian |

## Compatibility Scope

This project follows the runtime conventions used by `/home/flyflypeng/AI/sandbox/aio-sandbox`, including user, directory, port, and common environment-variable defaults. The current minimum usable image includes:

- Unified dashboard
- noVNC GUI desktop
- Chrome CDP endpoint
- code-server
- JupyterLab
- ttyd web terminal
- MCP Hub and Browser MCP
- Obsidian GUI launch endpoint
- Lightweight `/healthz`, `/v1/healthz`, `/v1/sandbox`, and `/v1/docs` APIs

The full upstream backend APIs are not implemented yet:

- `/v1/shell/*`
- `/v1/file/*`
- `/v1/jupyter/execute`
- `/v1/nodejs/execute`
- `/v1/browser/*`
- `/v1/mcp/*`

Those APIs depend on upstream `python-server` / `gem-server` components whose implementations are not publicly available. Full SDK compatibility should start with implementing the `/v1` control-plane API on port `8091`.

## Verification

Basic checks:

```bash
curl -fsS http://localhost:8080/healthz
curl -fsS http://localhost:8080/json/version
curl -fsS http://localhost:8080/v1/sandbox
```

Inspect supervised services:

```bash
docker exec agent-sandbox supervisorctl -c /opt/gem/supervisord.conf status
```

MCP initialize example:

```bash
curl -X POST http://localhost:8080/mcp \
  -H 'Accept: application/json, text/event-stream' \
  -H 'Content-Type: application/json' \
  --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"client","version":"0.0.0"}}}'
```

## Roadmap

- Implement the full `/v1` Sandbox API
- Add automated smoke tests
- Add GitHub Actions image build and publish workflows
- Add optional tool layers such as document parsing, cloud storage CLIs, and more MCP servers
- Provide a docker-compose example
