#!/usr/bin/env bash
set -euo pipefail

exec /usr/bin/mcp-hub --port "${MCP_HUB_PORT}" --stateless --config /opt/gem/mcp-hub.json
