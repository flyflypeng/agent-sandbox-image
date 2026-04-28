#!/usr/bin/env bash
set -euo pipefail

for _ in $(seq 1 100); do
  xdpyinfo -display "${DISPLAY}" >/dev/null 2>&1 && break
  sleep 0.1
done

mkdir -p "${HOME}/.config/browser"
args=(
  "--user-data-dir=${HOME}/.config/browser"
  "--disable-backgrounding-occluded-windows"
  "--disable-background-timer-throttling"
  "--disable-blink-features=AutomationControlled"
  "--disable-dev-shm-usage"
  "--disable-external-intent-requests"
  "--disable-features=IPH_DesktopCustomizeChrome,IsolateOrigins,site-per-proces,Translate"
  "--disable-focus-on-load"
  "--disable-gpu"
  "--disable-infobars"
  "--disable-popup-blocking"
  "--disable-prompt-on-repost"
  "--disable-renderer-backgrounding"
  "--disable-site-isolation-trials"
  "--disable-web-security"
  "--disable-window-activation"
  "--mute-audio"
  "--no-default-browser-check"
  "--no-first-run"
  "--noerrdialogs"
  "--remote-allow-origins=*"
  "--remote-debugging-port=${BROWSER_REMOTE_DEBUGGING_PORT}"
  "--suppress-message-center-popups"
  "--start-maximized"
  "--user-agent=${BROWSER_USER_AGENT}"
  "--lang=en-US"
  "--window-position=0,0"
  "--window-size=${DISPLAY_WIDTH},${DISPLAY_HEIGHT}"
  "--no-sandbox"
)

if [ -n "${PROXY_SERVER:-}" ]; then
  args+=("--proxy-server=${PROXY_SERVER}")
fi
if [ -n "${DNS_OVER_HTTPS_TEMPLATES:-}" ]; then
  args+=("--dns-over-https-templates=${DNS_OVER_HTTPS_TEMPLATES}")
fi
if [ -n "${BROWSER_EXTRA_ARGS:-}" ]; then
  read -r -a extra_args <<< "${BROWSER_EXTRA_ARGS}"
  args+=("${extra_args[@]}")
fi

exec "${BROWSER_EXECUTABLE_PATH}" "${args[@]}" "${HOMEPAGE:-about:blank}"
