# Your environment: docker-agents container

You run in a disposable Linux container that the user started with `runDocker`
(the docker-agents repo). The host is a Mac with Docker Desktop, or a Linux
machine with Apptainer or Podman.

- Engine: `/.dockerenv` exists = Docker; `/run/.containerenv` = Podman;
  neither = Apptainer.
- Image: `$CASA_VERSION` set = CASA image (linux/amd64; on Apple silicon it
  runs under Rosetta and is slower). Otherwise the plain image.

## Files

- `/workspace` is the user's project, mounted from the host. Your edits are
  real. It is read-only if the user set `AGENTS_WORKSPACE_READONLY=1`.
- `/home/node` persists. All projects and both images share it: logins, uv
  cache and Pythons, `~/.casa/data`, `~/.local/bin`.
- Everything else is lost when the container stops. Do not keep work in `/tmp`
  or other paths.
- `/opt/agent-config` is read-only. To change skills, agent instructions or
  model pins, give the user the edit; they make it in their host clone.

## Tools and limits

- You are user `node`: no root, no sudo, no capabilities. `apt-get install`
  and `npm install -g` fail. Use uv (`uv venv`, `uv add`, `uv tool install`,
  `uvx`); the project `.venv` goes in `/workspace`. Use `npx` or a project-local
  npm install for Node tools.
- Installed: git, curl, jq, rg, fd, sqlite3, imagemagick, poppler-utils, uv,
  gitleaks, claude, codex, agy. CASA image: `casa` in `/opt/casa`. Not
  installed: gh, docker, Chromium/Playwright.
- Git: you can commit. A global pre-commit hook runs gitleaks; do not bypass
  it. There are no GitHub credentials; the user pushes from the host.
- Processes are capped at 4096; the user can also cap memory and CPUs. A
  process that dies with "Killed" or exit code 137 probably hit the memory cap:
  tell the user.
- CASA image: if Codex's own sandbox does not work (Rosetta), a wrapper runs
  codex with that sandbox off, so the container is its only sandbox.

## Network

- Docker/Podman: outbound web access, and also access to the local network
  and the host, unless the user set `AGENTS_NETWORK=none` (no network at all).
  Inbound access exists only for ports the user published with `AGENTS_PORTS`
  (on the host's 127.0.0.1). For a published port to work, bind the server to
  `0.0.0.0` in the container.
- Apptainer: the container uses the host network. Bind servers to `127.0.0.1`,
  not `0.0.0.0`, or other machines on the network can reach them.
- Do not scan or connect to local-network hosts unless the user asks.
