# docker-agents

Run Claude Code and OpenAI Codex inside a Docker or Podman container,
authenticated once via OAuth (no API keys), with credentials kept in a named
volume — never bind-mounting your host `~/.claude` or `~/.codex`.

- **Setup and usage guide:** [DOCKER-AGENTS.md](DOCKER-AGENTS.md)
- `Dockerfile` — Node 22 + both CLIs, runs as non-root `node`
- `runDocker` — start a container with your current directory mounted at `/workspace`
- `updateDocker` — rebuild with the latest Claude Code and Codex releases
- `dockerClaudeLogin` — one-time scripted OAuth login into the volume
- `docker-sandbox/` — seccomp profile (Docker default + unprivileged user
  namespaces) so codex's bubblewrap sandbox works, plus its generator
   This is needed for the claude-codex-bridge to work

Quick start:

```bash
git clone <this repo> docker-agents && cd docker-agents
docker build -t my-claude .
cd /path/to/your/project
/path/to/docker-agents/runDocker
```

NOTE: The recommended path to authenticate...
*launch claude inside the docker. follow the prompts. 
  -carefully cut and paste the URL (probably line by line) into a browser
    on the host machine (does not need to be in the docker)
  -follow prompts
  -carefully cut and paste the key it gives you back into claude
  -these credentials are saved in a persistent docker volume
*procedure is similar for codex, but easer bc a device code flow is supported


=======
## Updating Claude Code and Codex

From this repository, run:

```bash
./updateDocker
```

This forces a fresh image build, updates both CLIs from npm's `latest` releases,
and prints their installed versions. Your logins are preserved because they
live in the separate `agent-home` named volume; do not delete that volume.
