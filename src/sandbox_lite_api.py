#!/usr/bin/env python3
import argparse
import json
import os
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse


class Handler(BaseHTTPRequestHandler):
    server_version = "aio-sandbox-lite/1.0"

    def _send(self, status, body, content_type="application/json"):
        if isinstance(body, (dict, list)):
            body = json.dumps(body, indent=2).encode()
        elif isinstance(body, str):
            body = body.encode()

        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def do_HEAD(self):
        self.do_GET()

    def do_GET(self):
        path = urlparse(self.path).path

        if path in {"/healthz", "/v1/healthz"}:
            self._send(200, {"status": "ok"})
            return

        if path in {"/", "/v1", "/v1/", "/v1/sandbox"}:
            self._send(
                200,
                {
                    "name": "aio-sandbox-lite",
                    "version": "ubuntu24",
                    "workspace": os.environ.get("WORKSPACE", "/home/gem"),
                    "home": os.environ.get("HOME", "/home/gem"),
                    "display": os.environ.get("DISPLAY", ":99.0"),
                    "services": {
                        "vnc": int(os.environ.get("VNC_SERVER_PORT", "5900")),
                        "novnc": int(os.environ.get("WEBSOCKET_PROXY_PORT", "6080")),
                        "browser_cdp": int(os.environ.get("BROWSER_REMOTE_DEBUGGING_PORT", "9222")),
                        "code_server": int(os.environ.get("CODE_SERVER_PORT", "8200")),
                        "jupyter": int(os.environ.get("JUPYTER_LAB_PORT", "8888")),
                        "mcp_hub": int(os.environ.get("MCP_HUB_PORT", "8079")),
                        "mcp_browser": int(os.environ.get("MCP_SERVER_BROWSER_PORT", "8100")),
                    },
                },
            )
            return

        if path == "/obsidian":
            subprocess.run(
                ["supervisorctl", "-c", "/opt/gem/supervisord.conf", "start", "obsidian"],
                check=False,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            self.send_response(302)
            self.send_header("Location", "/vnc/vnc.html?autoconnect=true&resize=scale")
            self.end_headers()
            return

        if path == "/v1/docs":
            self._send(
                200,
                "<html><body><h1>AIO Sandbox Lite API</h1><p>Use /healthz and /v1/sandbox for basic runtime metadata.</p></body></html>",
                "text/html",
            )
            return

        self._send(404, {"error": "not_found", "path": path})

    def log_message(self, fmt, *args):
        print("%s - - [%s] %s" % (self.address_string(), self.log_date_time_string(), fmt % args), flush=True)


parser = argparse.ArgumentParser()
parser.add_argument("--host", default="0.0.0.0")
parser.add_argument("--port", type=int, default=8091)
args = parser.parse_args()

ThreadingHTTPServer((args.host, args.port), Handler).serve_forever()
