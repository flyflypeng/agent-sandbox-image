#!/usr/bin/env bash
set -euo pipefail

if getent group "${SANDBOX_USER}" >/dev/null; then
  true
elif getent group "${SANDBOX_GID}" >/dev/null; then
  existing_group="$(getent group "${SANDBOX_GID}" | cut -d: -f1)"
  groupmod --new-name "${SANDBOX_USER}" "${existing_group}"
else
  groupadd --gid "${SANDBOX_GID}" "${SANDBOX_USER}"
fi

if id -u "${SANDBOX_USER}" >/dev/null 2>&1; then
  true
elif getent passwd "${SANDBOX_UID}" >/dev/null; then
  existing_user="$(getent passwd "${SANDBOX_UID}" | cut -d: -f1)"
  usermod --login "${SANDBOX_USER}" --home "/home/${SANDBOX_USER}" --shell /bin/bash --gid "${SANDBOX_USER}" "${existing_user}"
else
  useradd --uid "${SANDBOX_UID}" --gid "${SANDBOX_USER}" --shell /bin/bash --create-home "${SANDBOX_USER}"
fi

echo "${SANDBOX_USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${SANDBOX_USER}"
chmod 0440 "/etc/sudoers.d/${SANDBOX_USER}"
mkdir -p /opt/gem /opt/jupyter /var/log/gem "/tmp/runtime-${SANDBOX_USER}" "/home/${SANDBOX_USER}"
chown -R "${SANDBOX_USER}:${SANDBOX_USER}" /opt/jupyter /var/log/gem "/tmp/runtime-${SANDBOX_USER}" "/home/${SANDBOX_USER}"
chmod 0700 "/tmp/runtime-${SANDBOX_USER}"
