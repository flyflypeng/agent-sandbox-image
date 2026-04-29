# Agent Sandbox Image

Agent Sandbox Image 是一个完全开源的为 Claw 系列 Agent 量身设计的运行环境容器镜像，用户可以将自己的Claw Agent运行在该容器镜像对应的运行环境中，对标 [agent-infra/sandbox](https://github.com/agent-infra/sandbox) 的 AIO Sandbox 沙箱环境体验，提供浏览器、远程桌面、Web IDE、Jupyter、Web Terminal、MCP 与轻量兼容 API。

提供完全开源的 Dockerfile 容器镜像构建文件，支持用户灵活自定义 Agent Sandbox Image 容器镜像中内置的组件和服务。

> [!NOTE]
> 当前版本是最小可用镜像：基础服务、Web 入口和 MCP/浏览器工具链可用；官方镜像中未公开源码的完整 `/v1` Sandbox API 仍以轻量兼容实现替代。

## 功能特性

- Ubuntu 24.04 基础镜像
- Google Chrome + Chrome DevTools Protocol
- TigerVNC、noVNC、openbox 远程桌面
- code-server 浏览器版 VS Code
- JupyterLab / Notebook Python 环境
- ttyd Web Terminal
- MCP Hub、Browser MCP、Chrome DevTools MCP
- Obsidian 桌面应用，可通过 noVNC 使用
- nginx 统一入口，默认只需暴露 `8080`
- Dockerfile、脚本、配置、静态页面全部开源且可维护

## 快速开始

构建镜像：

```bash
docker build -t agent-sandbox-image:ubuntu24 .
```

运行容器：

```bash
docker run --rm -d \
  --name agent-sandbox \
  --security-opt seccomp=unconfined \
  --shm-size=2g \
  -p 8080:8080 \
  agent-sandbox-image:ubuntu24
```

访问入口：

| 路径 | 说明 |
|---|---|
| `http://localhost:8080/` | 统一 Dashboard |
| `http://localhost:8080/healthz` | 健康检查 |
| `http://localhost:8080/vnc/` | noVNC 桌面 |
| `http://localhost:8080/code-server/` | code-server |
| `http://localhost:8080/terminal/` | Web Terminal |
| `http://localhost:8080/jupyter/` | JupyterLab |
| `http://localhost:8080/json/version` | Chrome CDP 信息 |
| `http://localhost:8080/mcp` | MCP Hub endpoint |

## 项目结构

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
├── web/
│   └── homepage.html
└── README-en.md
```

Dockerfile 只负责镜像阶段、依赖安装、资源拷贝、权限设置和入口声明；脚本与配置均独立维护，构建时按需复制进镜像。

## 镜像构建设计

镜像使用两个阶段：

| 阶段 | 作用 |
|---|---|
| `deb-downloader` | 下载 Obsidian 与 code-server `.deb` 包 |
| `runtime` | 安装系统依赖、Agent 工具、复制运行配置并声明入口 |

可覆盖的构建参数：

```bash
docker build \
  --build-arg OBSIDIAN_VERSION=1.12.7 \
  --build-arg CODE_SERVER_VERSION=4.106.3 \
  -t agent-sandbox-image:ubuntu24 .
```

如需使用内部制品库或镜像源：

```bash
docker build \
  --build-arg OBSIDIAN_DEB_URL=https://example.com/obsidian.deb \
  --build-arg CODE_SERVER_DEB_URL=https://example.com/code-server.deb \
  -t agent-sandbox-image:ubuntu24 .
```

## 运行时服务

容器启动链路：

```text
entrypoint.sh -> tini -> supervisord -> runtime services
```

`supervisord` 管理的主要进程：

| 服务 | 作用 | 默认端口 |
|---|---|---:|
| `xvnc` | 虚拟桌面 | `5900` |
| `websockify` | noVNC WebSocket 代理 | `6080` |
| `browser` | Chrome 浏览器与 CDP | `9222` |
| `nginx` | 统一 HTTP 入口 | `8080` |
| `sandbox-api` | 轻量 `/v1` 兼容 API | `8091` |
| `gem-api` | 轻量兼容服务 | `8088` |
| `code-server` | Web IDE | `8200` |
| `terminal` | Web Terminal | `7681` |
| `jupyter` | JupyterLab | `8888` |
| `mcp-server-browser` | Browser MCP 服务 | `8100` |
| `mcp-hub` | MCP 聚合入口 | `8079` |
| `obsidian` | Obsidian GUI 应用 | - |

## 常用环境变量

| 变量 | 默认值 | 说明 |
|---|---|---|
| `WORKSPACE` | `/home/gem` | 工作目录 |
| `DISPLAY_WIDTH` | `1280` | 虚拟桌面宽度 |
| `DISPLAY_HEIGHT` | `1024` | 虚拟桌面高度 |
| `PROXY_SERVER` | 空 | Chrome 代理 |
| `DNS_OVER_HTTPS_TEMPLATES` | 空 | Chrome DoH 配置 |
| `HOMEPAGE` | 空 | Chrome 启动页 |
| `BROWSER_EXTRA_ARGS` | 空 | 追加 Chrome 参数 |
| `DISABLE_JUPYTER` | `false` | 是否禁用 Jupyter 自启 |
| `DISABLE_CODE_SERVER` | `false` | 是否禁用 code-server 自启 |
| `ENABLE_OBSIDIAN` | `false` | 是否启动时自启 Obsidian |

## 与 AIO Sandbox 的兼容范围

本项目对齐参考项目 [agent-infra/sandbox](https://github.com/agent-infra/sandbox) 的运行约定，包括用户、目录、端口和常见环境变量。当前最小可用版本已提供：

- Dashboard 统一入口
- noVNC GUI 桌面
- Chrome CDP endpoint
- code-server
- JupyterLab
- ttyd Web Terminal
- MCP Hub 与 Browser MCP
- Obsidian GUI 启动入口
- `/healthz`、`/v1/healthz`、`/v1/sandbox`、`/v1/docs` 轻量 API

尚未实现官方完整后端中的高级 API：

- `/v1/shell/*`
- `/v1/file/*`
- `/v1/jupyter/execute`
- `/v1/nodejs/execute`
- `/v1/browser/*`
- `/v1/mcp/*`

这些接口依赖上游镜像中未公开的 `python-server` / `gem-server` 实现。后续如需完整 SDK 兼容，应优先补齐 `8091` 上的 `/v1` 控制面 API。

## 验证命令

基础健康检查：

```bash
curl -fsS http://localhost:8080/healthz
curl -fsS http://localhost:8080/json/version
curl -fsS http://localhost:8080/v1/sandbox
```

检查容器内服务：

```bash
docker exec agent-sandbox supervisorctl -c /opt/gem/supervisord.conf status
```

MCP 初始化示例：

```bash
curl -X POST http://localhost:8080/mcp \
  -H 'Accept: application/json, text/event-stream' \
  -H 'Content-Type: application/json' \
  --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"client","version":"0.0.0"}}}'
```

## 后续路线

- 补齐完整 `/v1` Sandbox API
- 增加自动化 smoke test
- 提供 GitHub Actions 镜像构建与发布流程
- 增加可选工具包层，如文档解析、云存储 CLI、更多 MCP server
- [x] 提供 docker-compose 示例
