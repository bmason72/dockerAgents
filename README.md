# docker-agents

Run Claude Code, OpenAI Codex and the Google Antigravity CLI (`agy`) inside a Docker or Podman container. Agent
authentication and uv's Python cache persist in a named `agent-home` volume
rather than being bind-mounted from the host. Two images are available from one
Dockerfile: a **plain** image (native architecture) and an optional **CASA**
image (adds the ALMA Pipeline edition of CASA; linux/amd64 only).

- **Setup and usage guide:** [DOCKER-AGENTS.md](DOCKER-AGENTS.md)
- `Dockerfile` — multi-stage (BuildKit): Node 22, the agent CLIs (Claude Code, Codex, `agy`), and uv (plus
  rg/fd/jq/sqlite3); `VARIANT=casa` adds CASA 6.6.6-18 with ALMA Pipeline 2025.1.0.37
- `updateDocker [--casa|--all]` — build the image(s) and refresh the agent CLIs
- `runDocker [--casa]` — start a built image with the current directory at `/workspace`
- `seedCasaData` — (CASA image) copy the host's `~/.casa/data` into the agent home once
- `docker-sandbox/` — seccomp profile needed by Codex's nested Linux sandbox, and `codex-wrapper`, which the CASA image uses to switch that sandbox off where Rosetta breaks it

Agent configuration and skills to install by hand once the image is built and
Claude Code/Codex have been started (they live in the persistent agent home):
- `skills/` — copy each skill into `~/.claude/skills/` and `~/.codex/skills/`.
  `alma-data-skill` is a git submodule tracking its own repository; the others
  are kept here directly.
- `claude/` — merge `CLAUDE.md` and `agents/` into `~/.claude/`
- `codex/` — merge `AGENTS.md` and `agents/` into `~/.codex/`

Note: `skills/`, `claude/` and `codex/` are moving to the separate
`agent-config` repo (mounted at `/opt/agent-config`; see DOCKER-AGENTS.md) and
will be removed here once that is verified. Do not remove them yet.

Clone with `git clone --recurse-submodules`. In an existing clone, run
`git submodule update --init` to fetch the submodule skills, or
`git submodule update --init --remote` to move them to their latest upstream
commits.

The radio-analyst skills (CASA calibration, imaging, MS simulation) ship as a
Claude Code plugin. Install them inside the container; they persist in the
agent home and update with `claude plugin update radio-analyst@radio-analyst`:

```bash
claude plugin marketplace add https://github.com/skunkworks-ra/radio-analyst
claude plugin install radio-analyst@radio-analyst
```

The skills load right away. The plugin's `ms_inspect`/`ms_modify`/`ms_create`
MCP tools also need [pixi](https://pixi.sh) on `PATH` and a linux/amd64 or
macOS arm64 platform, so in practice the CASA image; see the
[radio-analyst README](https://github.com/skunkworks-ra/radio-analyst#install).

## Quick start

Build once from this repository:

```bash
./updateDocker
```

Then start the already-built image from any project:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

Python work inside the container goes through uv, whose wheel cache and managed
interpreters also persist in the volume:

```bash
uv venv --python 3.13
uv pip install -r requirements.txt
```

Normal `runDocker` calls do not rebuild the image. `runDocker` refuses to run
from `$HOME` or `/`, since that directory would be mounted read-write; set
`AGENTS_ALLOW_HOME=1` to override.

## CASA image

CASA's Linux pipeline distribution is x86-64 only, so this image is always
built and run as `linux/amd64` (emulated by Docker Desktop on Apple Silicon).
The macOS `CASA.app` is not copied: its binaries cannot run in a Linux
container.

```bash
./updateDocker --casa          # or --all for both images
./seedCasaData                 # optional, one-time: host ~/.casa/data -> agent-home
cd /path/to/project
/path/to/docker-agents/runDocker --casa
```

The image is `my-claude-casa` (override with `AGENTS_CASA_IMAGE`). Build args
`CASA_VERSION`, `CASA_PIPELINE_VERSION` and `CASA_DOWNLOAD_URL` select another
CASA release. Both images share the `agent-home` volume (credentials, uv cache).
A project `.venv` built in one image will not run in the other when the
architectures differ (arm64 vs amd64); recreate it with `uv venv`.

## Updating Claude Code and Codex

Run `./updateDocker` again. Its fresh cache token reruns the npm installation.
Credentials remain in the separate named volume. To intentionally refresh the
Node base as well, run `AGENTS_PULL=1 ./updateDocker`. The CASA layer sits
before the CLI layer, so it stays cached unless the base or CASA args change.

## Opening wrapped OAuth login links

When logging in to `agy` or `claude` inside the container, the TUI hard-wraps
the long OAuth URL across multiple terminal lines, so pasting it directly into
a browser often breaks or truncates it. Copy just the wrapped URL text from the
terminal, then run one of these on the **host** to strip whitespace/line breaks
and open the reassembled URL in your browser:

```bash
# macOS
pbpaste | tr -d '[:space:]' | xargs open
# then for the other end (pasting back into the terminal)
pbpaste | tr -d '[:space:]' | pbcopy -

# Linux (Wayland)
wl-paste | tr -d '[:space:]' | xargs xdg-open

# Linux (X11)
xclip -o -selection clipboard | tr -d '[:space:]' | xargs xdg-open
```

(On X11 with `xsel` instead of `xclip`, use `xsel -ob | tr -d '[:space:]' | xargs xdg-open`.)
