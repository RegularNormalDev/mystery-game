# One image recipe for every sandbox. Each repo gets its own container.
#   base: git, gh, SSH, Claude Code and the reviewer CLI (agy)
#   web:  base plus Playwright and Chromium
FROM node:22-bookworm-slim AS base

# make, g++ and python3: Orca builds its terminal helper with them when it has
# no ready-made one for this system.
RUN apt-get update && apt-get install -y --no-install-recommends \
      bash ca-certificates curl g++ git gnupg jq less make openssh-server \
      procps python-is-python3 python3 python3-pip python3-venv \
    && mkdir -p -m 755 /etc/apt/keyrings \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
       -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
       > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/* /etc/ssh/ssh_host_* \
    && mkdir -p /run/sshd

# The image's "node" user (1000:1000) becomes "dev".
RUN usermod -l dev -d /home/dev -m node && groupmod -n dev node \
    && install -d -o dev -g dev /home/dev/.claude /home/dev/.config \
       /home/dev/.config/gh /home/dev/.gemini /home/dev/orca \
    && install -d -o dev -g dev -m 700 /home/dev/.ssh /home/dev/.orca \
    # Root's, so an agent cannot put a worktree here, where a rebuild erases it.
    && install -d /workspace \
    # Mounted folders can belong to another user ID, which git refuses.
    && git config --system --add safe.directory '*'

# SSH by key only, never as root. SetEnv reaches commands run over SSH;
# profile.d reaches login shells, which reset PATH.
RUN printf '%s\n' \
      'HostKey /etc/ssh/host-keys/ssh_host_ed25519_key' \
      'PermitRootLogin no' \
      'PasswordAuthentication no' \
      'KbdInteractiveAuthentication no' \
      'AllowUsers dev' \
      'SetEnv PATH=/home/dev/.local/bin:/usr/local/bin:/usr/bin:/bin CLAUDE_CONFIG_DIR=/home/dev/.claude CLAUDE_CODE_USE_KEYRING=0' \
      > /etc/ssh/sshd_config.d/workstation.conf \
    && echo 'export PATH="/home/dev/.local/bin:$PATH"' > /etc/profile.d/workstation.sh

ENV PATH="/home/dev/.local/bin:${PATH}" \
    CLAUDE_CONFIG_DIR=/home/dev/.claude \
    CLAUDE_CODE_USE_KEYRING=0

USER dev
# Change the version and rebuild to update.
ARG CLAUDE_CODE_VERSION=2.1.353
RUN curl -fsSL https://claude.ai/install.sh | bash -s -- "${CLAUDE_CODE_VERSION}"
RUN curl -fsSL https://antigravity.google/cli/install.sh | bash

# Only sshd runs as root. Logins always land as dev.
USER root
COPY --chmod=755 entrypoint.sh /usr/local/bin/workstation-entrypoint
WORKDIR /workspace
ENTRYPOINT ["workstation-entrypoint"]


FROM base AS web
# The same version as @playwright/test in the client and the apps, so the browser matches.
ARG PLAYWRIGHT_VERSION=1.66.0
RUN npx -y "playwright@${PLAYWRIGHT_VERSION}" install-deps chromium \
    && rm -rf /var/lib/apt/lists/* /root/.npm
USER dev
RUN npx -y "playwright@${PLAYWRIGHT_VERSION}" install chromium
USER root
