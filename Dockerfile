# syntax=docker/dockerfile:1
#
# Agent sandbox image: Claude Code, Codex, Antigravity CLI, and uv, in two variants built from
# this one file (BuildKit required):
#
#   plain  (default)  native architecture, no CASA
#   casa              adds the ALMA Pipeline edition of CASA; linux/amd64 only
#
# Build with `./updateDocker` (plain), `./updateDocker --casa`, or
# `./updateDocker --all`. By hand: `docker build --build-arg VARIANT=casa ...`.

# Which variant the final stage extends: plain or casa.
ARG VARIANT=plain
# uv release copied into the image. A COPY --from cannot take an ARG directly,
# so the `uvsrc` stage below does.
ARG UV_VERSION=0.13.9

FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uvsrc

# ---------------------------------------------------------------------------
# common: tools shared by both variants.
# ---------------------------------------------------------------------------
FROM node:22-bookworm AS common

# Linux uv + uvx, copied straight from the official image: no curl, no install
# script. A macOS host's uv cannot be reused — it and its managed interpreters
# are Mach-O binaries and fail here with "exec format error".
COPY --from=uvsrc /uv /uvx /usr/local/bin/

# Command-line tools an agent reaches for. Ahead of the CLI layer below, which
# updateDocker invalidates on every run.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        fd-find \
        imagemagick \
        jq \
        poppler-utils \
        ripgrep \
        sqlite3; \
    ln -s /usr/bin/fdfind /usr/local/bin/fd; \
    rm -rf /var/lib/apt/lists/*

# gitleaks (pinned, checksum-verified) and an image-wide git pre-commit hook
# that scans staged changes in every repo, then chains to the repo's own
# .git/hooks/pre-commit. Bump GITLEAKS_VERSION and both sums together
# (sums from the release's gitleaks_<ver>_checksums.txt).
ARG GITLEAKS_VERSION=8.30.1
ARG GITLEAKS_SHA256_X64=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
ARG GITLEAKS_SHA256_ARM64=e4a487ee7ccd7d3a7f7ec08657610aa3606637dab924210b3aee62570fb4b080
RUN set -eux; \
    case "$(dpkg --print-architecture)" in \
        amd64) a=x64;   sum="$GITLEAKS_SHA256_X64" ;; \
        arm64) a=arm64; sum="$GITLEAKS_SHA256_ARM64" ;; \
        *) echo "no gitleaks build for this arch" >&2; exit 1 ;; \
    esac; \
    f="gitleaks_${GITLEAKS_VERSION}_linux_${a}.tar.gz"; \
    curl -fsSL -o "/tmp/$f" "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/$f"; \
    echo "$sum  /tmp/$f" | sha256sum -c -; \
    tar -xzf "/tmp/$f" -C /usr/local/bin gitleaks; \
    rm -f "/tmp/$f"; \
    gitleaks version
COPY git-hooks/ /opt/agents/git-hooks/
RUN git config --system core.hooksPath /opt/agents/git-hooks

# ---------------------------------------------------------------------------
# plain: nothing beyond common.
# ---------------------------------------------------------------------------
FROM common AS plain

LABEL org.opencontainers.image.description="Claude Code, Codex, Antigravity CLI, and uv"

# ---------------------------------------------------------------------------
# casa: common + the ALMA Pipeline edition of CASA.
#
# CASA's Linux pipeline distribution is x86-64 only, so this stage fails on any
# other architecture. updateDocker --casa selects linux/amd64 even on Apple
# Silicon (emulated there).
# ---------------------------------------------------------------------------
FROM common AS casa

ARG CASA_VERSION=6.6.6-18
ARG CASA_PIPELINE_VERSION=2025.1.0.37
ARG CASA_DOWNLOAD_URL=https://casa.nrao.edu/download/distro/casa-pipeline/release/linux/casa-6.6.6-18-pipeline-2025.1.0.37-py3.10.el8.tar.xz

LABEL org.opencontainers.image.description="Claude Code, Codex, Antigravity CLI, uv, and the ALMA Pipeline edition of CASA" \
      org.opencontainers.image.casa.version="${CASA_VERSION}" \
      org.opencontainers.image.casa.pipeline.version="${CASA_PIPELINE_VERSION}"

# Install CASA before the frequently changing agent CLIs (the final stage).
# updateDocker busts only that later layer, so this large download remains in
# Docker's layer cache and is never repeated merely because Codex or Claude
# Code was updated.
RUN set -eux; \
    test "$(dpkg --print-architecture)" = amd64; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libcanberra-gtk3-module \
        libfontconfig1 \
        libfuse2 \
        libgfortran5 \
        libgl1 \
        libglib2.0-0 \
        libnsl2 \
        libsm6 \
        libxext6 \
        libxrender1 \
        perl \
        xvfb \
        xz-utils; \
    rm -rf /var/lib/apt/lists/*; \
    casa_archive="${CASA_DOWNLOAD_URL##*/}"; \
    curl --fail --location --retry 3 --output "/tmp/${casa_archive}" "${CASA_DOWNLOAD_URL}"; \
    curl --fail --location --retry 3 --output "/tmp/${casa_archive}.md5" "${CASA_DOWNLOAD_URL}.md5"; \
    cd /tmp; \
    md5sum --check "${casa_archive}.md5"; \
    mkdir -p /opt/casa; \
    tar --extract --xz --file="/tmp/${casa_archive}" --directory=/opt/casa --strip-components=1; \
    ln -s /opt/casa/bin/casa /usr/local/bin/casa; \
    rm -f "/tmp/${casa_archive}" "/tmp/${casa_archive}.md5"

ENV APPIMAGE_EXTRACT_AND_RUN=1 \
    CASA_PIPELINE_VERSION="${CASA_PIPELINE_VERSION}" \
    CASA_VERSION="${CASA_VERSION}"

# Useful when Docker initializes a brand-new named volume from /home/node. The
# entrypoint also creates it, for volumes that predate CASA.
USER node
RUN mkdir -p /home/node/.casa/data
USER root

# Codex wrapper, ahead of the real /usr/local/bin/codex on PATH. Under Rosetta
# (this amd64 image on Apple Silicon) Codex's own sandbox cannot install its
# seccomp filter, so the wrapper probes it and, only if it is broken, runs
# codex with sandbox_mode="danger-full-access" — i.e. Codex's internal sandbox
# OFF, relying on the container as the sandbox. See docker-sandbox/codex-wrapper.
COPY --chmod=0755 docker-sandbox/codex-wrapper /opt/agents/bin/codex
ENV PATH=/opt/agents/bin:${PATH}

# ---------------------------------------------------------------------------
# final: the selected variant plus the agent CLIs. Last, so a CLI refresh never
# re-runs anything above it (in particular the CASA download).
# ---------------------------------------------------------------------------
FROM ${VARIANT} AS final

ARG CLAUDE_CODE_VERSION=latest
ARG CODEX_VERSION=latest
# updateDocker gives this argument a fresh value to invalidate only this layer.
ARG AGENTS_CLI_REFRESH=manual-build
RUN set -eux; \
    echo "Agent CLI update: ${AGENTS_CLI_REFRESH}"; \
    npm install -g \
        "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
        "@openai/codex@${CODEX_VERSION}"

# Google Antigravity CLI (`agy`): a native binary (amd64 and arm64) from
# Google's installer. The installer is not pinned (it always fetches the
# current release) but verifies the binary's SHA-512. It is downloaded to a
# file first, not piped into bash, so a truncated download never runs. Its
# own background self-update cannot write here as `node` and would not outlive
# the --rm container anyway; updateDocker refreshes it with this layer. Its
# settings and login state go under ~/.gemini, in the persistent volume.
RUN set -eux; \
    curl --proto '=https' --tlsv1.2 -fsSL -o /tmp/agy-install.sh https://antigravity.google/cli/install.sh; \
    bash /tmp/agy-install.sh --dir /usr/local/bin; \
    rm -f /tmp/agy-install.sh; \
    rm -rf /root/.cache/antigravity; \
    /usr/local/bin/agy --version

ENV HOME=/home/node
# agent-config's `install.sh --with-bridge` links agent_bridge.sh etc. into
# ~/.local/bin (in the agent-home volume); put it on PATH for every shell.
ENV PATH=/home/node/.local/bin:${PATH}

# uv keeps its wheel cache and its managed CPythons under /home/node, which is
# the persistent named volume, so both survive container restarts and image
# rebuilds and are shared by every project mounted at /workspace.
#   UV_PYTHON_PREFERENCE=only-managed  never fall back to a system python, so a
#                                      venv is never built on an interpreter
#                                      that later changes or disappears
#   UV_LINK_MODE=copy                  the cache (named volume) and a project's
#                                      .venv (bind mount) are on different
#                                      filesystems, so uv's default hardlinking
#                                      fails and warns
# UV_PROJECT_ENVIRONMENT is deliberately left unset: this sandbox moves between
# projects at /workspace, and each one gets its own .venv there.
ENV UV_CACHE_DIR=/home/node/.cache/uv \
    UV_PYTHON_INSTALL_DIR=/home/node/.local/share/uv/python \
    UV_PYTHON_PREFERENCE=only-managed \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1

# Entrypoint for both variants, set last so changing it never invalidates the
# CLI or CASA layers. It links agent-config (if mounted at /opt/agent-config)
# into the persistent home and creates ~/.casa/data (harmless without CASA).
COPY --chmod=0755 agents-entrypoint /usr/local/bin/agents-entrypoint
# What an agent needs to know about this container. agent-config's CLAUDE.md,
# AGENTS.md (and agy rules) point here only if the file exists, so bare
# installs (e.g. TACC) are unaffected.
COPY --chmod=0644 docker-sandbox/agents-environment.md /etc/agents-environment.md
ENTRYPOINT ["agents-entrypoint"]

# Claude Code refuses --dangerously-skip-permissions as root. The node image's
# built-in user is uid 1000.
USER node
WORKDIR /workspace
CMD ["bash"]
