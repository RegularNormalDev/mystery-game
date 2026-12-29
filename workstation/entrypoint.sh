#!/bin/bash
# Prepares SSH, then runs it in the foreground.
set -euo pipefail

# The key lives in a volume, so a rebuild does not look like another machine.
host_key=/etc/ssh/host-keys/ssh_host_ed25519_key
mkdir -p "$(dirname "$host_key")"
[ -f "$host_key" ] || ssh-keygen -q -t ed25519 -N '' -f "$host_key"

# The mounted file has the host's permissions, which sshd refuses.
install -o dev -g dev -m 600 /run/workstation/authorized_key.pub /home/dev/.ssh/authorized_keys

# SSH sessions do not see the container's environment, so pass on the API keys.
umask 077
: > /etc/environment
for name in ANTHROPIC_API_KEY GEMINI_API_KEY; do
  [ -z "${!name:-}" ] || echo "$name=${!name}" >> /etc/environment
done

exec /usr/sbin/sshd -D -e
