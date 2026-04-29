#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends ca-certificates curl wget gnupg

install -d -m 0755 /etc/apt/keyrings
curl -fsSL --retry 5 --retry-all-errors --retry-delay 3 https://dl.google.com/linux/linux_signing_key.pub \
  | gpg --dearmor -o /etc/apt/keyrings/google-linux.gpg
chmod a+r /etc/apt/keyrings/google-linux.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-linux.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
  > /etc/apt/sources.list.d/google-chrome.list

curl -fsSL --retry 5 --retry-all-errors --retry-delay 3 https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
  | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
chmod a+r /etc/apt/keyrings/nodesource.gpg
echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" \
  > /etc/apt/sources.list.d/nodesource.list

apt-get update
packages=(
  bash-completion
  dbus-x11
  fontconfig
  fonts-noto-cjk
  fonts-noto-color-emoji
  fonts-wqy-microhei
  gettext-base
  git
  google-chrome-stable
  iproute2
  jq
  less
  locales
  netcat-openbsd
  nginx
  nodejs
  novnc
  openbox
  procps
  python3
  python3-pip
  python3-venv
  ripgrep
  sudo
  supervisor
  tigervnc-standalone-server
  tini
  ttyd
  unzip
  vim-tiny
  websockify
  x11-utils
  xdg-utils
  xterm
  zip
  /tmp/code-server.deb
  /tmp/obsidian.deb
)

apt-get install -y --no-install-recommends "${packages[@]}" || {
  apt-get update
  apt-get install -y --fix-missing --no-install-recommends "${packages[@]}"
}

locale-gen en_US.UTF-8 zh_CN.UTF-8
fc-cache -f
ln -sf /usr/bin/google-chrome-stable /usr/local/bin/browser
rm -f /tmp/obsidian.deb /tmp/code-server.deb
rm -rf /var/lib/apt/lists/*
