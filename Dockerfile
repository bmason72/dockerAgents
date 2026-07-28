# Agent sandbox image: Claude Code + Codex on Node 22.
#
# Build (latest CLI versions), or use ./updateDocker to force an update:
#   docker build --pull --no-cache -t my-claude .
#
# Reproducible build (pin the CLI versions):
#   docker build -t my-claude \
#     --build-arg CLAUDE_CODE_VERSION=<x.y.z> \
#     --build-arg CODEX_VERSION=<x.y.z> .
#
# Note: rebuilding with --no-cache intentionally re-runs npm install and
# picks up the latest (or newly pinned) CLI versions.
FROM node:22
ARG CLAUDE_CODE_VERSION=latest
ARG CODEX_VERSION=latest
RUN npm install -g \
    "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
    "@openai/codex@${CODEX_VERSION}"
# Run as the non-root 'node' user (uid 1000): claude refuses
# --dangerously-skip-permissions when running as root.
USER node
WORKDIR /workspace
