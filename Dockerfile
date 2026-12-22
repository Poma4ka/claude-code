FROM node:24-trixie-slim

LABEL org.opencontainers.image.title="claude-code-dev" \
      org.opencontainers.image.description="Docker image with Claude Code CLI and basic development utilities" \
      org.opencontainers.image.licenses="MIT"

RUN DEBIAN_FRONTEND=noninteractive \
    apt-get update && apt-get install -y --no-install-recommends \
        bash \
        bash-completion \
        ca-certificates \
        curl \
        wget \
        git \
        gnupg \
        jq \
        bc \
        less \
        locales \
        nano \
        openssh-client \
        procps \
        ripgrep \
        fzf \
        sudo \
        tree \
        tar \
        unzip \
        zip \
        poppler-utils \
        bind9-dnsutils \
    && rm -rf /var/lib/apt/lists/*

RUN npm install -g @anthropic-ai/claude-code@latest \
    && npm cache clean --force

RUN userdel -r node \
    && groupadd -g 1000 claude \
    && useradd -u 1000 -g claude -m -s /bin/bash claude \
    && chmod -R 777 /home/claude

WORKDIR /app
RUN chmod 777 /app

COPY entrypoint.sh /
RUN chmod +x /entrypoint.sh

USER claude

ENV IS_SANDBOX=1 \
    CLAUDE_CODE_DISABLE_UNKNOWN_MODEL_WINDOW_ENFORCEMENT=true \
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 \
    DISABLE_TELEMETRY=1 \
    DISABLE_ERROR_REPORTING=1 \
    DISABLE_AUTOUPDATER=true \
    DO_NOT_TRACK=true \
    NPM_CONFIG_UPDATE_NOTIFIER=false \
    NPM_CONFIG_AUDIT=false \
    NPM_CONFIG_FUND=false \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    NPM_CONFIG_LOGLEVEL=warn

ENTRYPOINT ["/entrypoint.sh"]

CMD ["--allow-dangerously-skip-permissions", "--dangerously-skip-permissions"]
