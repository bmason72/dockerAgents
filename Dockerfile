# Agent sandbox image: Claude Code + Codex + the ALMA Pipeline edition of CASA.
#
# CASA's Linux pipeline distribution is x86-64 only. Build with
# `./updateDocker`, which selects linux/amd64 even on Apple Silicon.
FROM node:22-bookworm

ARG CASA_VERSION=6.6.6-18
ARG CASA_PIPELINE_VERSION=2025.1.0.37
ARG CASA_DOWNLOAD_URL=https://casa.nrao.edu/download/distro/casa-pipeline/release/linux/casa-6.6.6-18-pipeline-2025.1.0.37-py3.10.el8.tar.xz

LABEL org.opencontainers.image.description="Claude Code, Codex, and the ALMA Pipeline edition of CASA" \
      org.opencontainers.image.casa.version="${CASA_VERSION}" \
      org.opencontainers.image.casa.pipeline.version="${CASA_PIPELINE_VERSION}"

# Install CASA before the frequently changing agent CLIs. updateDocker busts
# only the later CLI layer, so this large download remains in Docker's layer
# cache and is never repeated merely because Codex or Claude Code was updated.
RUN set -eux; \
    test "$(dpkg --print-architecture)" = amd64; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        imagemagick \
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
        poppler-utils \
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

ARG CLAUDE_CODE_VERSION=latest
ARG CODEX_VERSION=latest
# updateDocker gives this argument a fresh value to invalidate only this layer.
ARG AGENTS_CLI_UPDATE_TOKEN=manual-build
RUN echo "Agent CLI update: ${AGENTS_CLI_UPDATE_TOKEN}"; \
    npm install -g \
        "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
        "@openai/codex@${CODEX_VERSION}"

ENV APPIMAGE_EXTRACT_AND_RUN=1 \
    CASA_PIPELINE_VERSION="${CASA_PIPELINE_VERSION}" \
    CASA_VERSION="${CASA_VERSION}" \
    HOME=/home/node

COPY agents-entrypoint /usr/local/bin/agents-entrypoint

# Claude Code refuses --dangerously-skip-permissions as root. The node image's
# built-in user is uid 1000. The directory is also useful when Docker initializes
# a brand-new named volume from /home/node.
USER node
RUN mkdir -p /home/node/.casa/data
WORKDIR /workspace
ENTRYPOINT ["agents-entrypoint"]
CMD ["bash"]
