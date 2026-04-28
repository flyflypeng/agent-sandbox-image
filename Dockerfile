FROM ubuntu:24.04 AS deb-downloader

ARG DEBIAN_FRONTEND=noninteractive
ARG TARGETARCH
ARG OBSIDIAN_VERSION=1.12.7
ARG OBSIDIAN_DEB_URL=
ARG CODE_SERVER_VERSION=4.106.3
ARG CODE_SERVER_DEB_URL=

RUN test "${TARGETARCH:-amd64}" = "amd64"
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl python3 \
    && rm -rf /var/lib/apt/lists/*
RUN if [ -z "${OBSIDIAN_DEB_URL}" ]; then \
        OBSIDIAN_DEB_URL="https://github.com/obsidianmd/obsidian-releases/releases/download/v${OBSIDIAN_VERSION}/obsidian_${OBSIDIAN_VERSION}_amd64.deb"; \
    fi \
    && curl -fL --retry 8 --retry-all-errors --retry-delay 5 --connect-timeout 30 --max-time 600 "${OBSIDIAN_DEB_URL}" -o /tmp/obsidian.deb \
    && if [ -z "${CODE_SERVER_DEB_URL}" ]; then \
        CODE_SERVER_DEB_URL="https://github.com/coder/code-server/releases/download/v${CODE_SERVER_VERSION}/code-server_${CODE_SERVER_VERSION}_amd64.deb"; \
    fi \
    && curl -fL --retry 8 --retry-all-errors --retry-delay 5 --connect-timeout 30 --max-time 600 "${CODE_SERVER_DEB_URL}" -o /tmp/code-server.deb

FROM ubuntu:24.04 AS runtime

ARG DEBIAN_FRONTEND=noninteractive
ARG SANDBOX_USER=gem
ARG SANDBOX_UID=1000
ARG SANDBOX_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    USER=${SANDBOX_USER} \
    USER_UID=${SANDBOX_UID} \
    USER_GID=${SANDBOX_GID} \
    HOME=/home/${SANDBOX_USER} \
    WORKSPACE=/home/${SANDBOX_USER} \
    DISPLAY=:99.0 \
    DISPLAY_WIDTH=1280 \
    DISPLAY_HEIGHT=1024 \
    DISPLAY_DEPTH=24 \
    XDG_RUNTIME_DIR=/tmp/runtime-${SANDBOX_USER} \
    BROWSER_EXECUTABLE_PATH=/usr/local/bin/browser \
    BROWSER_REMOTE_DEBUGGING_PORT=9222 \
    BROWSER_EXTRA_ARGS= \
    BROWSER_NO_SANDBOX= \
    BROWSER_USER_AGENT="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36" \
    PROXY_SERVER= \
    DNS_OVER_HTTPS_TEMPLATES= \
    HOMEPAGE= \
    JWT_PUBLIC_KEY= \
    LOG_DIR=/var/log/gem \
    VNC_SERVER_PORT=5900 \
    WEBSOCKET_PROXY_PORT=6080 \
    GEM_SERVER_PORT=8088 \
    MCP_SERVER_PORT=8089 \
    PUBLIC_PORT=8080 \
    AUTH_BACKEND_PORT=8081 \
    MCP_HUB_PORT=8079 \
    SANDBOX_SRV_PORT=8091 \
    CODE_SERVER_PORT=8200 \
    MCP_SERVER_BROWSER_PORT=8100 \
    TERMINAL_PORT=7681 \
    TINYPROXY_PORT=8118 \
    MAX_SHELL_SESSIONS=50 \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8 \
    TZ=Asia/Singapore \
    PUPPETEER_EXECUTABLE_PATH=/usr/local/bin/browser \
    PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true \
    DISABLE_JUPYTER=false \
    DISABLE_CODE_SERVER=false \
    ENABLE_OBSIDIAN=false

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

COPY --from=deb-downloader /tmp/obsidian.deb /tmp/obsidian.deb
COPY --from=deb-downloader /tmp/code-server.deb /tmp/code-server.deb
COPY config/apt-retries.conf /etc/apt/apt.conf.d/80-retries
COPY scripts/build/ /opt/gem-build/

RUN chmod +x /opt/gem-build/*.sh \
    && /opt/gem-build/install-system-packages.sh \
    && /opt/gem-build/install-agent-tools.sh \
    && /opt/gem-build/setup-sandbox-user.sh \
    && rm -rf /opt/gem-build

COPY scripts/runtime/ /opt/gem/
COPY config/nginx.conf.template config/mcp-hub.json.template /opt/gem/templates/
COPY config/supervisord.conf /opt/gem/supervisord.conf
COPY src/sandbox_lite_api.py /opt/gem/sandbox_lite_api.py
COPY web/homepage.html /opt/gem/homepage.html

RUN chmod +x \
        /opt/gem/entrypoint.sh \
        /opt/gem/start-browser.sh \
        /opt/gem/start-code-server.sh \
        /opt/gem/start-jupyter.sh \
        /opt/gem/start-mcp-hub.sh \
        /opt/gem/start-obsidian.sh \
        /opt/gem/sandbox_lite_api.py \
    && chown -R "${SANDBOX_USER}:${SANDBOX_USER}" /opt/gem

EXPOSE 8080 5900 6080 8088 8079 8091 8888 8200 8100 7681 8118 9222

HEALTHCHECK --interval=10s --timeout=5s --retries=8 CMD nc -z localhost "${BROWSER_REMOTE_DEBUGGING_PORT}" || exit 1

ENTRYPOINT ["/opt/gem/entrypoint.sh"]
