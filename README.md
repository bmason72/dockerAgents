# docker-agents

Run Claude Code, OpenAI Codex, and the ALMA Pipeline edition of CASA inside a
Docker or Podman container. Agent authentication and CASA runtime data persist
in a named `agent-home` volume rather than being bind-mounted from the host.

- **Setup and usage guide:** [DOCKER-AGENTS.md](DOCKER-AGENTS.md)
- `Dockerfile.cli`, `updateDockerCli`, `runDockerCli` — a separate Claude Code and Codex image without CASA
- `Dockerfile` — Node 22, both agent CLIs, and CASA 6.6.6-18 with ALMA Pipeline 2025.1.0.37
- `updateDocker` — build the image and refresh Claude Code/Codex while reusing the CASA layer
- `runDocker` — start the built image with the current directory at `/workspace`
- `seedCasaData` — copy the host's `~/.casa/data` into the persistent agent home once
- `docker-sandbox/` — seccomp profile needed by Codex's nested Linux sandbox

These can be added by the user after the docker image is built and claude/codex are spun up
- `skills/` - these should be copied to ~/.claude/skills/ and ~/.codex/skills/ respectively
- `claude/` - merge the CLAUDE.md and agents/ there into ~/.claude
- `codex/` - merge the CLAUDE.md and agents/ there into ~/.codex
In the future I (the user) should probably put all the skills in a git repo that's separate
to be able to sync improvements.

CASA's macOS application at `/Applications/CASA.app` is not copied: macOS
binaries cannot run in a Linux container. The image contains NRAO's matching
Linux x86-64 pipeline distribution instead, so builds and runs use
`linux/amd64` on every host. Docker Desktop handles this through emulation on
Apple Silicon.

## Quick start: Claude Code and Codex

Build the CLI-only image and start it from a project directory:

```bash
cd /path/to/docker-agents
./updateDockerCli
cd /path/to/project
/path/to/docker-agents/runDockerCli
```

Run `./updateDockerCli` again to refresh the CLIs. This image uses the host's
native platform by default and shares the persistent `agent-home` volume with
the CASA image. See [DOCKER-AGENTS.md](DOCKER-AGENTS.md) for authentication and
configuration.

## Quick start: with CASA

Build once from this repository:

```bash
./updateDocker
```

Optionally seed CASA's external runtime data from the host. This copies only
the portable `~/.casa/data` directory, not host-specific CASA configuration:

```bash
./seedCasaData
```

Then start the already-built image from any project:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

Normal `runDocker` calls neither rebuild the image nor download CASA. If CASA
data was not seeded, CASA downloads it once on first launch and keeps it in the
`agent-home` volume.

## Updating Claude Code and Codex

Run `./updateDocker` again. Its fresh cache token reruns the npm installation,
but the much larger CASA layer remains cached. Credentials and CASA data remain
in the separate named volume. To intentionally refresh the Node base as well,
run `AGENTS_PULL=1 ./updateDocker`; this can rebuild the CASA layer when the base
has changed.
