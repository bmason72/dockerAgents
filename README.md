# docker-agents

Run Claude Code and OpenAI Codex inside a Docker or Podman container,
authenticated once via OAuth (no API keys), with credentials kept in a named
volume — never bind-mounting your host `~/.claude` or `~/.codex`.

- **Setup and usage guide:** [DOCKER-AGENTS.md](DOCKER-AGENTS.md)
- `Dockerfile` — Node 22 + both CLIs, runs as non-root `node`
- `runDocker` — start a container with your current directory mounted at `/workspace`
- `dockerClaudeLogin` — one-time scripted OAuth login into the volume
- `docker-sandbox/` — seccomp profile (Docker default + unprivileged user
  namespaces) so codex's bubblewrap sandbox works, plus its generator
   This is needed for the claude-codex-bridge to work

Quick start:

```bash
git clone <this repo> docker-agents && cd docker-agents
docker build -t my-claude .
./dockerClaudeLogin        # one-time Claude OAuth into the agent-home volume
cd /path/to/your/project
/path/to/docker-agents/runDocker
```
