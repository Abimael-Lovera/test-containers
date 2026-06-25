# ============================================================================
# Dev Sandbox — Ubuntu 24.04 base
# Uso: ambiente containerizado padronizado para desenvolvimento em time.
# Shell: bash + starship
# Runtimes: mise (instala node/python/go sob demanda por projeto)
# Segurança: non-root, sem sudo, rootfs read-only, cap_drop, no-new-privileges
# ============================================================================
FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG TZ=UTC

# ── 1. Base packages ────────────────────────────────────────────────────────
# Apenas o essencial. Runtimes vão via mise (sob demanda).
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        bash \
        bash-completion \
        build-essential \
        ca-certificates \
        curl \
        fd-find \
        git \
        git-lfs \
        gnupg \
        htop \
        jq \
        less \
        locales \
        openssh-client \
        openssl \
        procps \
        python3 \
        python3-pip \
        ripgrep \
        tree \
        tzdata \
        unzip \
        vim \
        wget \
    ; \
    rm -rf /var/lib/apt/lists/*

# ── 2. Locale ───────────────────────────────────────────────────────────────
RUN set -eux; locale-gen en_US.UTF-8

# ── 3. GitHub CLI ───────────────────────────────────────────────────────────
RUN set -eux; \
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg; \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        > /etc/apt/sources.list.d/github-cli.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends gh; \
    rm -rf /var/lib/apt/lists/*

# ── 4. Docker CLI — client only (socket bind do host) ───────────────────────
RUN set -eux; \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
        | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg; \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu noble stable" \
        > /etc/apt/sources.list.d/docker.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends docker-ce-cli; \
    rm -rf /var/lib/apt/lists/*

# ── 5. Mise — runtime version manager ───────────────────────────────────────
# Instala node/python/go/rust/job sob demanda via .mise.toml por projeto.
# Sem runtimes fixos na imagem — cada projeto decide suas versões.
RUN set -eux; \
    curl -fsSL https://mise.jdx.dev/install.sh | sh; \
    # Install script puts mise in ~/.local/bin; move to system path \
    mv /root/.local/bin/mise /usr/local/bin/mise; \
    mkdir -p /usr/share/bash-completion/completions; \
    /usr/local/bin/mise completion bash > /usr/share/bash-completion/completions/mise

# ── 6. Starship — prompt cross-shell ────────────────────────────────────────
RUN set -eux; \
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y; \
    mkdir -p /usr/share/bash-completion/completions; \
    starship completions bash > /usr/share/bash-completion/completions/starship

# ── 7. User setup — non-root, sem sudo ──────────────────────────────────────
ARG DEV_USER=dev
ARG DEV_UID=1000
ARG DEV_GID=1000

RUN set -eux; \
    if ! getent group "${DEV_USER}" >/dev/null 2>&1; then \
        groupadd -g "${DEV_GID}" "${DEV_USER}" 2>/dev/null || groupadd "${DEV_USER}"; \
    fi; \
    if ! id -u "${DEV_USER}" >/dev/null 2>&1; then \
        useradd -m -u "${DEV_UID}" -g "${DEV_USER}" -s /bin/bash "${DEV_USER}" 2>/dev/null || \
        useradd -m -g "${DEV_USER}" -s /bin/bash "${DEV_USER}"; \
    fi; \
    mkdir -p /home/${DEV_USER}/.bashrc.d \
             /home/${DEV_USER}/.local/bin \
             /home/${DEV_USER}/.cache; \
    chown -R "${DEV_USER}:${DEV_USER}" /home/${DEV_USER}

# ── 8. Bash config — modular via .bashrc.d/ ─────────────────────────────────
COPY bashrc/ /home/${DEV_USER}/
RUN chown -R "${DEV_USER}:${DEV_USER}" \
    /home/${DEV_USER}/.bashrc \
    /home/${DEV_USER}/.bashrc.d

# ── 9. Final ────────────────────────────────────────────────────────────────
# Garante que executáveis são root-owned e não world-writable
RUN set -eux; \
    find / -perm /o+w -type f -exec chmod o-w {} \; 2>/dev/null || true

USER ${DEV_USER}
WORKDIR /workspace
CMD ["/bin/bash"]
