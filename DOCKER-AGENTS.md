# Running Claude Code + Codex (+ Antigravity CLI) in Docker

Goal: run `claude` and `codex` with few agent constraints
(`--dangerously-skip-permissions`
/ `--dangerously-bypass-approvals-and-sandbox`) inside a Linux container,
authenticated with the same subscriptions used on the host — **without ever
bind-mounting the host's `~/.claude` or `~/.codex` into the container**.
Credentials live in a named volume instead, seeded once.

Works with Docker or Podman: the scripts auto-detect whichever is installed
(override with `AGENTS_ENGINE=docker` or `AGENTS_ENGINE=podman`). Linux hosts
with only Apptainer: see "Apptainer" below.

Quick reference once set up:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

Notes:

- With Docker Desktop (macOS/Windows), the project directory and this
  `docker-agents` directory must be visible to the Docker daemon: check
  Docker Desktop → Settings → Resources → File sharing. On Linux (native
  docker or podman) there is no such restriction.
- All containers started this way share one set of credentials and settings:
  the named `agent-home` volume mounted at `/home/node`.
- Two images come from one Dockerfile: the **plain** image (default) builds and
  runs on the host's native architecture, so on Apple Silicon it runs natively;
  the optional **CASA** image is linux/amd64 only and emulated there. See
  "The CASA image" below. Both use the same `agent-home` volume.
- `runDocker` refuses to mount `$HOME`, its parents, system directories and
  credential directories (`~/.ssh`, `~/.aws`, `~/.config`, ...) at
  `/workspace`, which is read-write. Set `AGENTS_ALLOW_HOME=1` to override.

## Configuration

All scripts accept these optional environment variables (`seedCasaData` supports
Docker and Podman only):

| Variable | Default | Meaning |
|---|---|---|
| `AGENTS_ENGINE` | auto-detect | `docker`, `podman` or `apptainer` (see "Apptainer") |
| `AGENTS_IMAGE` | `my-claude` | plain image name to build/run |
| `AGENTS_CASA_IMAGE` | `my-claude-casa` | CASA image name (`--casa`) |
| `AGENTS_HOME_VOLUME` | `agent-home` | named volume mounted at `/home/node` |
| `AGENTS_PLATFORM` | host's own | plain image platform; optional override, e.g. `linux/amd64`. The CASA image is always `linux/amd64` |
| `AGENTS_CASA_HOME` | `~/.casa` | host CASA directory read by `seedCasaData` |
| `AGENTS_ALLOW_HOME` | unset | set to `1` to override the mount guard (`$HOME`, its parents, system and credential directories) |
| `AGENTS_PORTS` | none | Docker/Podman only: space-separated `HOST:CONTAINER` ports published on the host's `127.0.0.1` only; see "Publishing ports" |
| `AGENTS_NETWORK` | engine default | container network; `none` for offline work |
| `AGENTS_PIDS_LIMIT` | `4096` | Docker/Podman only: max processes (threads count) in the container; `""` for no limit |
| `AGENTS_MEMORY` | none | Docker/Podman only: memory cap, e.g. `8g`. Above the cap the kernel kills processes in the container |
| `AGENTS_CPUS` | none | Docker/Podman only: CPU cap, e.g. `4` or `2.5` |
| `AGENTS_INIT` | `1` | Docker/Podman only: `--init` runs a tiny init as PID 1 that reaps zombie processes; `0` disables it |
| `AGENTS_WORKSPACE_READONLY` | `0` | `1` mounts `/workspace` read-only, e.g. for review or audit runs |
| `AGENTS_PULL` | `0` | set to `1` for `updateDocker` to refresh the Node base too (may rebuild CASA) |
| `AGENTS_SECCOMP` | bundled profile | Docker/Podman only: seccomp profile path for `runDocker`; set to `""` to use the engine default |
| `AGENTS_UNMASK_PROC` | `1` | Docker/Podman only: unmask `/proc` (`systempaths=unconfined`, Podman `unmask=ALL`) so agy's terminal sandbox can mount its procfs; `0` keeps the masking, and agy then retries each command unsandboxed (slow). Exposes kernel-wide `/proc` files of the engine VM; safe only because the agent is non-root with no capabilities |
| `AGENTS_CONFIG_DIR` | `../agent-config` (next to this repo) | host clone of the agent-config repo, mounted read-only at `/opt/agent-config` by `runDocker`; set to `""` to disable |
| `AGENTS_SIF_DIR` | `./sif` | Apptainer only: directory of `<image>.sif` files (`updateDocker --apptainer`, `runDocker`) |
| `AGENTS_APPTAINER_HOME` | `~/.agent-home-apptainer` | Apptainer only: host directory used as `/home/node` |
| `AGENTS_APPTAINER_REGISTRY`, `AGENTS_APPTAINER_TAG`, `AGENTS_APPTAINER_EXPORT_DIR`, `AGENTS_APPTAINER_PLATFORM` | see "Apptainer" | Apptainer export/build settings for `updateDocker --apptainer` |

## Agent config (skills, CLAUDE.md, subagents)

The image also contains `/etc/agents-environment.md` (source:
`docker-sandbox/agents-environment.md`), a short note for the agents on
paths, privileges, tools and network in this container. The agent-config
instruction files tell agents to read it when it exists.

Keep a host clone of the `agent-config` repo next to `docker-agents`
(`../agent-config`), or point `AGENTS_CONFIG_DIR` at it. `runDocker` mounts it
read-only at `/opt/agent-config`, and the entrypoint runs its
`install.sh --quiet --with-bridge` on every start, which links the skills, `CLAUDE.md` and
subagents into the persistent home (`~/.claude`, `~/.codex`). Edit on the host
and commit/push there; the container cannot modify the repo. Without the mount
(for example under `AGENTS_CONFIG_DIR=""`) the links dangle harmlessly and the
entrypoint skips the install.

## Why the obvious approaches fail

Four separate traps, each of which looks like a different bug:

1. **Mounting `~/.claude` does not carry Claude credentials.** On macOS, Claude
   Code stores its OAuth tokens in the **Keychain**, not in `~/.claude`. There
   is no credentials file to mount. (On Linux the credentials live in
   `~/.claude/.credentials.json`, which is why this idea *sounds* right.) And
   even where it would work, mounting your real `~/.claude` hands the container
   your host-wide settings and history — the point of this setup is to avoid
   that.

2. **Docker Desktop can't see your dot-directories anyway.** On macOS, file
   sharing is typically limited to a few roots (e.g. `/Users`, `/Volumes`,
   `/tmp`; see Docker Desktop → Settings → Resources → File sharing). A
   `-v ~/.codex:...` mount outside the shared roots fails with "path is not
   shared from the host". Workaround (and the better design anyway): seed
   credentials into a **named volume** through stdin (step 3) — no
   file-sharing changes needed.

3. **Claude refuses `--dangerously-skip-permissions` as root.** The `node:22`
   image runs as root by default, and claude exits with
   `--dangerously-skip-permissions cannot be used with root/sudo privileges`.
   Fix: run the container as the built-in non-root `node` user (uid 1000). Its
   home is `/home/node`, which is where the named volume gets mounted.

4. **The host CASA application is not portable into Docker.**
   `/Applications/CASA.app` contains macOS ARM or Intel binaries, while Docker
   Desktop runs Linux containers. This image installs NRAO's corresponding
   Linux CASA pipeline tarball. Only the platform-independent external data in
   `~/.casa/data` is copied from the host.

## Step 1 — Build the image

```bash
cd /path/to/docker-agents
./updateDocker
```

This installs the latest Claude Code and Codex releases into the image.
Starting containers with `runDocker` reuses the image and performs no build.

For a direct build, the equivalent command is:

```bash
docker build -t my-claude .
```

(Podman: same commands with `podman build`.) The CASA variant is
`docker build --platform linux/amd64 --build-arg VARIANT=casa -t my-claude-casa .`
or `./updateDocker --casa` (`--all` builds both).

### Updating both CLIs later

Run `./updateDocker` from this directory. It passes a fresh cache token to the
CLI layer so npm resolves the current `latest` releases.
Rebuilding does not affect credentials because they live in the separate
`agent-home` volume.

## Step 2 — Claude auth (one-time)

Background: the `CLAUDE_CODE_OAUTH_TOKEN` env var (from `claude setup-token`)
authenticates **non-interactive** runs (`claude -p "..."`), but the **interactive**
UI ignores it and shows the "Select login method" screen. The reliable path is a
real OAuth login done once inside the container. On Linux the credentials land in
`~/.claude/.credentials.json` — and since `/home/node` is the `agent-home`
volume, they persist across all future containers. The file also contains a
**refresh token**, so claude renews itself automatically from then on: this is a
one-time setup, not something to repeat when tokens expire. You'd only redo it
if the volume is deleted or the grant is revoked.

The catch doing it by hand: the OAuth URL claude displays is ~400+ characters and
the TUI hard-wraps it, so terminal copy/paste truncates it (symptom:
`Invalid OAuth Request — Missing redirect_uri parameter` in the browser, because
the tail of the URL is missing). The in-app `c to copy` doesn't help either — it
copies to the *container's* clipboard, which the host can't see.

Workaround on the **host**: select and copy just the wrapped URL lines from the
terminal, then strip the embedded line breaks/whitespace and open it directly:

Define the helper once in your host shell (validates `https://`, prints the URL
before opening it):

```bash
# macOS
openurl() { local u; u=$(tr -d '[:space:]'); case "$u" in https://*) echo "$u"; open -- "$u";; *) echo "not an https:// URL" >&2;; esac; }
pbpaste | openurl
# then, to paste a wrapped code back into the terminal unbroken:
pbpaste | tr -d '[:space:]' | pbcopy -

# Linux (Wayland: wl-paste; X11: xclip -o -selection clipboard, or xsel -ob)
openurl() { local u; u=$(tr -d '[:space:]'); case "$u" in https://*) echo "$u"; xdg-open "$u";; *) echo "not an https:// URL" >&2;; esac; }
wl-paste | openurl
```

Run `./runDocker`, start `claude`, select the Claude subscription login, and
complete the browser flow. The resulting Linux credential file is written to
the persistent `agent-home` volume.

## Step 3 — Codex auth: seed the named volume

Codex keeps its credentials in a plain file (`~/.codex/auth.json`), so it *can*
be copied — but don't bind-mount your real `~/.codex` (trap 2, and it would
share your host state). Stream a copy into the `agent-home` volume via stdin
instead:

```bash
docker run --rm -i -v agent-home:/home/node my-claude sh -c 'umask 077; mkdir -p ~/.codex && cat > ~/.codex/auth.json' < ~/.codex/auth.json
```

One-time. The volume persists across containers, and codex refreshes its own
copy of the token inside the volume from then on. If codex ever stops
authenticating (refresh-token drift between host and container), just rerun
this command.

Prerequisite: you've logged in to codex on the host at some point
(`codex login`), so `~/.codex/auth.json` exists. If you don't use codex, skip
this step entirely.

## Step 3b — Antigravity CLI auth (optional)

The image also carries Google's Antigravity CLI (`agy`). Its settings live
under `~/.gemini`, which is in the `agent-home` volume. The container has no
OS keyring or browser, so use one of these:

- **Sign in with a Google account:** run `agy` in the container. It prints an
  authorization URL. Open it on the host (if the terminal wraps the URL, use
  the clipboard unwrap trick from Step 2), sign in, and paste the code it
  shows back into the prompt. Whether that login outlives the container depends
  on where `agy` keeps the token without a keyring, which has not been
  verified here. If it asks you to sign in again on every start, use an API
  key.
- **Gemini API key:** set `"modelProvider": "gemini"` in
  `~/.gemini/antigravity-cli/settings.json` (inside the container) and pass
  the key in from the host environment (`docker run -e GEMINI_API_KEY ...`,
  with the variable already exported on the host), or type it in the container
  with `read -rs GEMINI_API_KEY && export GEMINI_API_KEY` (never
  `export GEMINI_API_KEY=...`: bash history lives in the persistent volume).
  The key on its own, without `modelProvider`, has no
  effect.

Non-interactive use: `agy -p "your task here"`.

## Step 4 — Run it

`./runDocker` from the project you want to work on:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

which runs:

```bash
docker run -i -t --rm --cap-drop=ALL --security-opt no-new-privileges --security-opt seccomp=/path/to/docker-agents/docker-sandbox/codex-userns-seccomp.json --pids-limit 4096 --init --security-opt systempaths=unconfined -v /path/to/agent-config:/opt/agent-config:ro -v agent-home:/home/node -v /resolved/path/to/project:/workspace my-claude bash
```

- `--cap-drop=ALL` — the container keeps no Linux capabilities
- `--security-opt no-new-privileges` — setuid binaries can't gain privileges
- `--security-opt seccomp=...` — Docker's default seccomp profile **plus
  unprivileged user namespaces**, which codex's bundled bubblewrap sandbox
  needs (see "The seccomp profile" below)
- `--pids-limit 4096` — a runaway fork bomb can't exhaust the host
- `--security-opt systempaths=unconfined` — unmasks `/proc` for agy's terminal
  sandbox (`AGENTS_UNMASK_PROC`); tolerable only because of `--cap-drop=ALL`
  and the non-root user
- `-v ...agent-config:/opt/agent-config:ro` — skills and agent instructions
  (`AGENTS_CONFIG_DIR`), omitted if that directory doesn't exist
- `-v agent-home:/home/node` — both agents' credentials, settings, history, and
  memory persist here across runs; no env vars or host mounts needed
- `-v <resolved path>:/workspace` — the project you ran it from (symlinks
  resolved, so the guard checks what is really mounted)
- `--init` — a tiny init as PID 1 reaps zombie processes (`AGENTS_INIT=0`
  disables it)
- `-t` is added only when stdin/stdout are terminals; `--network`,
  `--publish`, `--memory` and `--cpus` appear only when `AGENTS_NETWORK`,
  `AGENTS_PORTS`, `AGENTS_MEMORY` and `AGENTS_CPUS` are set

Inside the container:

```bash
claude --dangerously-skip-permissions
# --yolo for short. Disables Codex's approvals AND its internal sandbox; OK only
# because the container is the sandbox. Never run this on the host.
codex --dangerously-bypass-approvals-and-sandbox
```

One-shot (non-interactive) from the host — `runDocker` passes extra arguments
through as the container command:

```bash
cd /path/to/project
# The dangerous flags below are acceptable only because runDocker runs the agent
# inside the container; never use them for agents running directly on the host.
/path/to/docker-agents/runDocker claude --dangerously-skip-permissions -p "your task here"
/path/to/docker-agents/runDocker codex exec --skip-git-repo-check --dangerously-bypass-approvals-and-sandbox "your task here"
```

## Publishing ports (web apps, notebooks, browser debugging)

Off by default: no ports are published. `AGENTS_PORTS="8080:8080"` is the
supported way to make web content viewable on the host's localhost
(`http://localhost:8080`):

```bash
AGENTS_PORTS="8080:8080" runDocker
AGENTS_PORTS="8081:8080" runDocker
AGENTS_PORTS="3000:3000 5000:5000 5173:5173 7860:7860 8000:8000 8080:8080 8501:8501 8888:8888 5006:5006 9222:9222" runDocker
```

The last is a broad development set (web servers, Node/React, Flask, Vite,
Gradio, Streamlit, Jupyter, Bokeh, browser debugging). Format is
`HOST_PORT:CONTAINER_PORT`, space-separated; interface addresses, ranges,
protocol suffixes and duplicate host ports are rejected before anything runs.

- Publishing does not affect outbound internet access or networking inside the
  container. Agents can run web apps and headless browsers and test them
  in-container with no ports published; publishing is only for a human viewing
  from the host. Agents should prefer 8080 for apps meant for that.
- The app must listen on `0.0.0.0` (or the container's interface), not only
  `127.0.0.1` inside the container, or the published port won't reach it.
  (Under Apptainer it's the reverse: there is no port publishing and the
  container shares the host network, so bind to `127.0.0.1`.)
- Published ports bind only to the host's loopback, not LAN/Tailscale
  interfaces. Any local process or user on the host can still reach them, so
  keep app authentication where appropriate. Publish 9222 (browser debugging)
  only when needed: it grants full control of that browser.
- Mappings are fixed at container launch; changing them means restarting the
  container. Two containers can't publish the same host port: use
  `AGENTS_PORTS=""` or different host ports (e.g. `8081:8080`).
- No image rebuild or macOS firewall change is needed. Works the same with
  docker and podman. `AGENTS_NETWORK=none` is incompatible with ports.

## Container security model

Background on the non-obvious problems (bwrap, root, YOLO mode, Rosetta, `/proc`, Apptainer networking): [docs/container-pitfalls.md](docs/container-pitfalls.md).

- The engine is a normal rootful daemon (Docker Desktop runs it in its Linux
  VM). The container itself is non-root (`node`, uid 1000, no sudo): a
  "non-root container", not "rootless Docker". It has its own PID namespace
  and does not see host processes. All containers share one kernel (the Docker
  Desktop VM's on macOS).
- The custom seccomp profile adds userns/mount syscalls only so codex's
  bubblewrap sandbox works (codex-bridge consult/build rely on it: read-only /
  workspace-write, no network). That is a kernel-attack-surface trade-off,
  bounded by the VM on macOS. Running as root would not remove the need
  (the default profile gates those calls on `CAP_SYS_ADMIN`), and Claude
  refuses `--dangerously-skip-permissions` as root. If you only ever run codex
  with `--yolo`, you can drop the profile (`AGENTS_SECCOMP=""`) at the cost of
  codex's write/network guardrails.
- Runtime hardening, always on: `--cap-drop=ALL`, `--security-opt
  no-new-privileges`, `--pids-limit`. `AGENTS_NETWORK=none` gives offline work.
  Optional: `AGENTS_MEMORY` and `AGENTS_CPUS` cap resources, and
  `AGENTS_WORKSPACE_READONLY=1` keeps the agent from changing the project.
  Bind mounts do not get `nosuid,nodev` (Docker's `-v` has no such option), but
  `no-new-privileges` already makes setuid files useless, and without
  `CAP_MKNOD` the agent cannot create device files.
- `/proc` is unmasked by default for agy (`AGENTS_UNMASK_PROC=1`). That exposes
  VM-wide `/proc` files; it is tolerable because the agent has no capabilities
  (`--cap-drop=ALL`) and is not root. Never combine it with root or `--cap-add`.
- In the CASA image under Rosetta, `codex-wrapper` turns Codex's own sandbox
  off (it cannot work there), so the container is codex's only sandbox in that
  case.
- Docker/Podman only: under Apptainer none of these flags apply (see
  "Apptainer").
- The `agent-home` volume is shared: any project's agent can read all agents'
  credentials and memory and modify hooks and `.bashrc`.
- `/workspace` includes `.git`. An agent can change `.git/hooks` or
  `.git/config` (`core.fsmonitor`, `core.sshCommand`, aliases), which then run
  on the **host** the next time you use git there. After running agents on
  untrusted code, check `git config --local --list` and `.git/hooks`.

## Python in the container: uv

The image carries the Linux build of [uv](https://docs.astral.sh/uv/) (`uv` and
`uvx`), copied from the official `ghcr.io/astral-sh/uv` image. The host's macOS
uv is not reused and cannot be: that binary and the interpreters under
`~/.local/share/uv/python` are Mach-O, and bind-mounting them in produces
`exec format error`.

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
uv venv --python 3.13          # -> /workspace/.venv
uv pip install -r requirements.txt
.venv/bin/python whatever.py
```

The first `uv venv` downloads a CPython; everything after that is fast, because
both the wheel cache and the managed interpreters live in the `agent-home`
volume and are shared by every project and every container:

| Variable | Value | Why |
|---|---|---|
| `UV_CACHE_DIR` | `/home/node/.cache/uv` | wheel cache, in the persistent volume |
| `UV_PYTHON_INSTALL_DIR` | `/home/node/.local/share/uv/python` | uv-managed CPythons, downloaded once and reused forever |
| `UV_PYTHON_PREFERENCE` | `only-managed` | uv never falls back to a system python, so a venv is never built on an interpreter that later changes or disappears |
| `UV_LINK_MODE` | `copy` | the cache (named volume) and a project's `.venv` (bind mount) are on different filesystems, where uv's default hardlinking fails and warns |
| `UV_COMPILE_BYTECODE` | `1` | pay `.pyc` compilation once at install time |

`UV_PROJECT_ENVIRONMENT` is deliberately **not** set. This sandbox moves between
projects at `/workspace`, and a single global venv would be clobbered on each
switch; each project gets its own `.venv` instead.

uv downloads Linux interpreters matching the container's architecture. A
`.venv` created inside the container therefore cannot be used by the host's
native macOS Python, and vice versa — keep container venvs out of the host's
own workflow (a `.gitignore`d `.venv` in the project is the usual arrangement).

The image also includes `rg` (ripgrep), `fd`, `jq`, and `sqlite3`.

## The CASA image

`./updateDocker --casa` builds `my-claude-casa`: the plain image plus CASA
6.6.6-18 with ALMA Pipeline 2025.1.0.37 (NRAO's Linux x86-64 pipeline tarball,
installed in `/opt/casa`). The macOS `/Applications/CASA.app` cannot be used in
a Linux container, so only the platform-independent data in `~/.casa/data` is
copied from the host.

- **amd64 only, emulated on Apple Silicon.** Scripts force `linux/amd64` for
  this image. Expect slower builds and runs than the native plain image. In
  Docker Desktop, enabling "Use Rosetta for x86_64/amd64 emulation" speeds this
  up considerably. On x86-64 Linux hosts it runs natively.
- **Build args:** `CASA_VERSION`, `CASA_PIPELINE_VERSION`, `CASA_DOWNLOAD_URL`
  (passed through by `updateDocker` when set in the environment).
- **Layer caching:** CASA is installed before the CLI layer, so
  `./updateDocker --casa` re-downloads it only if those args or the Node base
  change (`AGENTS_PULL=1`), the build cache is cleared, or the build moves
  machines.
- **Runtime data, one-time:** CASA 6.6.4+ keeps external data under
  `~/.casa/data`; the tarball does not bundle it. Run `./seedCasaData` to
  stream the host's `~/.casa/data` into `agent-home` (no bind mount;
  `config.py` and `startup.py` are deliberately excluded because they may hold
  macOS paths or user code). Existing files are updated, not deleted. If the
  host has none, skip it: the entrypoint creates an empty directory and CASA
  downloads the data once on first start.
- **Run:** `runDocker --casa`, then `casa --nogui` inside.
- **Shared volume, separate architectures.** Both images mount the same
  `agent-home`, so credentials are shared. A project `.venv` created under one
  architecture (arm64 plain vs amd64 CASA) will not run in the other; recreate
  it with `uv venv`. uv's cache and interpreters are keyed by platform and
  coexist in the volume.

## Apptainer (Linux host without Docker)

For a Linux host that has only Apptainer (no root, no subuid), build on a
machine with Docker and convert the exported image there. The Dockerfile
cannot be built by Apptainer.

1. **Build host:** `./updateDocker --apptainer [--casa|--all]` builds the
   linux/amd64 image(s) and writes `<name>.tar` (via `docker save`) into
   `apptainer-export/`. The plain image is built under the local tag
   `my-claude-amd64`, so a native `my-claude` is not overwritten, and exported
   as `my-claude`. With `AGENTS_APPTAINER_REGISTRY=ghcr.io/USER` it pushes
   `ghcr.io/USER/<name>:<tag>` instead (needs registry login; the tarball route
   needs none and works for private images).
2. **Copy** the export directory to the Linux host (`rsync -a --progress
   apptainer-export/ host:path/to/docker-agents/apptainer-export/`).
3. **Linux host:** `./updateDocker --apptainer [--casa|--all]` (or
   `AGENTS_ENGINE=apptainer`) runs `apptainer build --force` into
   `sif/<name>.sif`, replacing the old SIF only if the build succeeds, then
   checks the installed versions with `apptainer exec`.
4. **Run:** `AGENTS_ENGINE=apptainer ./runDocker [--casa] [command]`. If neither
   docker nor podman is installed, apptainer is auto-detected.

Variables: `AGENTS_APPTAINER_REGISTRY`, `AGENTS_APPTAINER_TAG` (default
`latest`), `AGENTS_APPTAINER_EXPORT_DIR` (default `./apptainer-export`; set the
same value on both hosts if the paths differ), `AGENTS_SIF_DIR` (default
`./sif`), `AGENTS_APPTAINER_PLATFORM` (default `linux/amd64`),
`AGENTS_APPTAINER_HOME` (below).

**Disk space.** Converting the CASA image needs about three times its size in
scratch space. Point `APPTAINER_TMPDIR` and `APPTAINER_CACHEDIR` at local disk
(for example a directory on `/export/data_1`), not an NFS home or a small
`/tmp`; `updateDocker` creates, exports and prints them. It also prints `df -h`
for the SIF directory and the temp directory before building.

**Persistence.** There is no named volume. `runDocker` bind-mounts a host
directory (`AGENTS_APPTAINER_HOME`, default `$HOME/.agent-home-apptainer`) at
`/home/node`, so credentials, uv's cache and CASA data persist there. Do the
Claude, Codex and agy logins once inside it as in the steps above.
`seedCasaData` does not apply; copy `~/.casa/data` into
`$AGENTS_APPTAINER_HOME/.casa/data` instead. Containment uses `--compat` when
the installed Apptainer supports it, else `--containall`. The seccomp and
/proc-unmask options are Docker/Podman-only and are not applied, so Codex's
nested sandbox and agy's terminal sandbox may not work as under Docker.
Neither do `--cap-drop`, `no-new-privileges`, `--pids-limit` or `--init`, and
`runDocker` rejects `AGENTS_MEMORY` / `AGENTS_CPUS` there
(`AGENTS_WORKSPACE_READONLY` does work); Apptainer runs
as your own unprivileged host user instead.

**Network.** Apptainer uses the host's network directly. `runDocker` rejects
`AGENTS_PORTS` and `AGENTS_NETWORK` there: nothing needs publishing, and a
server bound to `0.0.0.0` inside is reachable on the host's LAN interfaces.
Bind servers to `127.0.0.1` under Apptainer (the opposite of the Docker advice).

## The seccomp profile (codex's sandbox inside the container)

Codex runs its command/file tools inside its own bubblewrap sandbox, which
needs to create unprivileged user namespaces. Docker's default seccomp profile
blocks that, so codex tools die with:

```text
bwrap: No permissions to create a new namespace
```

`docker-sandbox/codex-userns-seccomp.json` is Docker's default profile plus one
ALLOW rule for the userns/mount syscall family (`clone`, `unshare`, `mount`,
`pivot_root`, ...). It is a strict **superset** of the default — nothing that
worked before is blocked — and no capabilities are added: the kernel still
capability-checks these syscalls in the init namespace. The real security delta
is that container processes may create user namespaces (the usual userns
kernel-attack-surface trade-off), which is a much better trade than running
codex with the sandbox disabled.

`runDocker` applies the profile by default. To regenerate it (e.g. after moby
updates its default profile): `python3 docker-sandbox/make-codex-seccomp.py`
reads the vendored `moby-default-seccomp.json` next to it; `--fetch` downloads
the current (unpinned) moby default from GitHub instead. Refresh the vendored
copy deliberately and review the diff.

After a rebuild, run `./smokeTest` on the host. It checks codex's bwrap
sandbox (under cap-drop/no-new-privileges), `claude -p`, `agy -p`, a sandboxed
`codex exec`, and port publishing (python http.server on `18080:8080`,
fetched from the host with curl), printing PASS/FAIL for each. `./smokeTest
--offline` skips the three model-calling checks.

Notes:

- The profile is read by the container engine **on the host**, so with Docker
  Desktop the `docker-agents` directory must be under a file-sharing root.
- The flag only affects **new** containers; it can't fix a running one.
- Rootless **podman** typically allows user namespaces already; the custom
  profile is harmless there either way.
- If the smoke tests still fail: try `AGENTS_SECCOMP=""` plus
  `--security-opt seccomp=unconfined` manually as a diagnostic, and check for
  AppArmor (Ubuntu 23.10+ also gates unprivileged userns via
  `kernel.apparmor_restrict_unprivileged_userns`).

### Codex in the CASA image on Apple Silicon (Rosetta)

The CASA image is linux/amd64, so on Apple Silicon every process in it runs
under Rosetta. Rosetta cannot install seccomp filters for x86-64 processes:
any `seccomp(SECCOMP_SET_MODE_FILTER)` call fails with `EINVAL`, even a trivial
allow-all filter. bubblewrap itself works (the profile above does its job), but
Codex then installs its own seccomp filter and panics:

```text
error applying Linux sandbox restrictions: Sandbox(SeccompInstall(Seccomp(Os { code: 22, ... "Invalid argument" })))
```

No container flag can fix this. The CASA image therefore puts a small wrapper,
`docker-sandbox/codex-wrapper`, at `/opt/agents/bin/codex`, ahead of the real
binary on `PATH`. Once per container it probes `codex sandbox linux -- true`:

- probe passes (e.g. the CASA image on a real x86-64 host): codex runs unchanged
- probe fails (Rosetta): codex runs with `sandbox_mode="danger-full-access"`,
  i.e. **Codex's internal sandbox off**; an explicit `-s/--sandbox` mode is
  replaced with a one-line warning on stderr. Approval prompts are unaffected.

This is acceptable only because the container is the sandbox (non-root, only
`/workspace` and `agent-home` mounted). The plain image runs natively (arm64)
and keeps Codex's sandbox; nothing is set in `~/.codex/config.toml`, which both
images share. To call the real binary directly: `/usr/local/bin/codex`.

## Updating Claude Code, Codex and Antigravity in the image

The CLIs are baked into the image at build time—updating them on the host does
nothing for the container. Refresh them with:

```bash
cd /path/to/docker-agents
./updateDocker
```

The script changes a cache token used only by the npm layer, so it reruns the
npm installation and the Antigravity installer to fetch current agent CLI
releases. Use `--casa` or `--all`
to refresh the CASA image too; its CASA layer stays cached. Auth and CASA data
are untouched in the `agent-home` volume.

## Keeping the repo publishable

This directory is meant to be committed to a public repo. Keep it that way:

- Never commit `.claude/` or `.codex/` directories (the `.gitignore` here
  covers both) — even `settings.local.json` files without tokens contain
  machine-specific paths, command approvals, and history.
- The image has gitleaks and a system-wide pre-commit hook
  (`git-hooks/pre-commit`, via `core.hooksPath` in `/etc/gitconfig`): every
  commit made in the container is scanned and blocked on a finding. Because
  `core.hooksPath` hides `.git/hooks`, the hook chains to the repo's own
  `.git/hooks/pre-commit`; `pre-commit install` refuses while it is set, so
  run `pre-commit` hooks on the host. Bypass a false positive with a
  `.gitleaksignore` entry (or `--no-verify`).
- Credentials only ever live in the `agent-home` **volume**, which is engine
  state on each machine, never in this repo or the image.
- If you add docs or scripts, use placeholder paths (`/path/to/project`), not
  real ones from your machine.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `--dangerously-skip-permissions cannot be used with root/sudo privileges` | Container running as root. Rebuild the image (it must contain `USER node`) and make sure nothing overrides the user (`docker run -u ...`). |
| `SeccompInstall(... Invalid argument)` panic, or codex shell commands fail, in the CASA image on Apple Silicon | Rosetta cannot install seccomp filters. The CASA image routes codex through `docker-sandbox/codex-wrapper`, which disables Codex's internal sandbox only when it is broken; rebuild with `./updateDocker --casa`. See "Codex in the CASA image on Apple Silicon". |
| `bwrap: No permissions to create a new namespace` (codex tools fail; plain chat works) | Container started without the custom seccomp profile. Start a **fresh** container via `runDocker` (it applies `docker-sandbox/codex-userns-seccomp.json`); see "The seccomp profile" above. |
| `path is not shared from the host and is not known to Docker` | Docker Desktop only: the project, `docker-agents` directory, or another bind-mount path is outside the file-sharing roots. Add it in Docker Desktop → Settings → Resources → File sharing (and never bind-mount `~/.claude`/`~/.codex` — use the named-volume seeding instead). |
| Interactive claude shows "Select login method" | The `agent-home` volume was deleted or not mounted. Repeat the container login (step 2). |
| Browser says `Invalid OAuth Request — Missing redirect_uri parameter` | The login URL was truncated while being copied from the wrapped TUI. Copy the full wrapped URL and open it via the clipboard unwrap command in Step 2 (`pbpaste \| openurl` on macOS, `wl-paste \| openurl` on Linux). |
| Codex auth errors in container | Stale token in the volume. Rerun the step 3 seeding command. |
| CASA says its measures/data path is missing | Run `./seedCasaData`, or ensure `agent-home` is mounted and start CASA once so it can populate `~/.casa/data`. |
| `exec format error` starting CASA, or the CASA build fails the amd64 test | The CASA image must be `linux/amd64`; use `updateDocker --casa` / `runDocker --casa`. |
| `Refusing to mount ... at /workspace` | The message names the reason: `$HOME` or a parent, a system directory, or a credential directory such as `~/.ssh` or `~/.config`. `cd` into a project, or set `AGENTS_ALLOW_HOME=1`. |
| `port is already allocated` | Another container or host process already uses that host port. Pick a different host port (`AGENTS_PORTS="8081:8080"`) or publish none (`AGENTS_PORTS=""`). |
| App not reachable on a published port | The app is listening on `127.0.0.1` inside the container. Bind it to `0.0.0.0`; also check the mapping was set when the container started (mappings can't be added later). |
| `Operation not permitted` from a tool needing capabilities | `runDocker` drops all capabilities (`--cap-drop=ALL`). For diagnosis, edit `runDocker` locally to remove it; don't leave it off. |
| Old versions of Claude Code/Codex in container | Run `./updateDocker` (see "Updating" above). |
| Permission/labeling errors on the project mount (Fedora/RHEL + podman) | SELinux blocking the bind mount. Run with `AGENTS_ENGINE=podman` and add `:z` to the workspace mount by editing `runDocker`, or relabel the project directory. |
