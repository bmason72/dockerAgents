# docker-agents

Run Claude Code, OpenAI Codex and the Google Antigravity CLI (`agy`) inside a Docker or Podman container. Agent
authentication and uv's Python cache persist in a named `agent-home` volume
rather than being bind-mounted from the host. Two images are available from one
Dockerfile: a **plain** image (native architecture) and an optional **CASA**
image (adds the ALMA Pipeline edition of CASA; linux/amd64 only).

The plain image is smaller than the with-CASAS image and its first build is faster. On Apple 
silicon, the plain image also runs faster, because it does not use Rosetta. Linux hosts that 
have only Apptainer can run either image.

- **Setup and usage guide:** [DOCKER-AGENTS.md](DOCKER-AGENTS.md)
- `Dockerfile` — multi-stage (BuildKit): Node 22, the agent CLIs (Claude Code, Codex, `agy`), and uv (plus
  rg/fd/jq/sqlite3); `VARIANT=casa` adds CASA 6.6.6-18 with ALMA Pipeline 2025.1.0.37
- `updateDocker [--casa|--all]` — build the image(s) and refresh the agent CLIs
- `updateDocker --apptainer`, `AGENTS_ENGINE=apptainer runDocker` — Linux hosts with Apptainer only: see [DOCKER-AGENTS.md](DOCKER-AGENTS.md#apptainer-linux-host-without-docker)
- `runDocker [--casa]` — start a built image with the current directory at `/workspace`
- `smokeTest [--offline]` — end-to-end checks of a built image
- `seedCasaData` — (CASA image) copy the host's `~/.casa/data` into the agent home once
- `git-hooks/pre-commit` — image-wide hook (`core.hooksPath`): gitleaks scans staged changes in every repo, then the repo's own pre-commit hook runs
- `docker-sandbox/` — seccomp profile needed by Codex's nested Linux sandbox, and `codex-wrapper`, which the CASA image uses to switch that sandbox off where Rosetta breaks it

Skills, `CLAUDE.md`/`AGENTS.md` and subagent definitions live in the separate
private `agent-config` repo, not here. Keep a host clone of it next to this one
(`../agent-config`, or set `AGENTS_CONFIG_DIR`); `runDocker` mounts it
read-only at `/opt/agent-config` and the entrypoint runs its `install.sh` on
every start. See [DOCKER-AGENTS.md](DOCKER-AGENTS.md#agent-config-skills-claudemd-subagents).

The radio-analyst skills (CASA calibration, imaging, MS simulation) ship as a
Claude Code plugin. Install them inside the container; they persist in the
agent home and update with `claude plugin update radio-analyst@radio-analyst`:

```bash
claude plugin marketplace add https://github.com/skunkworks-ra/radio-analyst
claude plugin install radio-analyst@radio-analyst
```

Third-party plugins run with access to `/workspace` and the shared agent home,
so review upstream changes before `claude plugin update`.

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

Normal `runDocker` calls do not rebuild the image. `runDocker` refuses to mount
`$HOME`, its parents, system and credential directories read-write; set
`AGENTS_ALLOW_HOME=1` to override.

No ports are published by default. To view web content on the host's
localhost, use `AGENTS_PORTS="8080:8080" runDocker`. See "Publishing ports"
and "Container security model" in [DOCKER-AGENTS.md](DOCKER-AGENTS.md).
After a rebuild, `./smokeTest` checks the image end to end.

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
terminal, then run this on the **host** to strip whitespace/line breaks, print the
reassembled URL and open it in your browser:

```bash
# macOS
openurl() { local u; u=$(tr -d '[:space:]'); case "$u" in https://*) echo "$u"; open -- "$u";; *) echo "not an https:// URL" >&2;; esac; }
pbpaste | openurl
# then for the other end (pasting back into the terminal)
pbpaste | tr -d '[:space:]' | pbcopy -

# Linux (Wayland: wl-paste; X11: xclip -o -selection clipboard, or xsel -ob)
openurl() { local u; u=$(tr -d '[:space:]'); case "$u" in https://*) echo "$u"; xdg-open "$u";; *) echo "not an https:// URL" >&2;; esac; }
wl-paste | openurl
```
