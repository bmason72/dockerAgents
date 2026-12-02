# Running Claude Code + Codex + the ALMA Pipeline in Docker

Goal: run `claude`, `codex`, and the CASA ALMA Pipeline with few agent
constraints (`--dangerously-skip-permissions`
/ `--dangerously-bypass-approvals-and-sandbox`) inside a Linux container,
authenticated with the same subscriptions used on the host — **without ever
bind-mounting the host's `~/.claude` or `~/.codex` into the container**.
Credentials live in a named volume instead, seeded once.

Works with Docker or Podman: the scripts auto-detect whichever is installed
(override with `AGENTS_ENGINE=docker` or `AGENTS_ENGINE=podman`).

For Claude Code and Codex without CASA, build and run the separate CLI image:

```bash
cd /path/to/docker-agents
./updateDockerCli
cd /path/to/project
/path/to/docker-agents/runDockerCli
```

Run `./updateDockerCli` again to update both CLIs. The CLI image defaults to
the host's native platform and uses the same `agent-home` volume and seccomp
profile as the CASA image. Follow the authentication steps below, using
`runDockerCli` for the Claude login and `my-claude-cli` for the Codex seeding
command. Skip the CASA data step for this image. Set `AGENTS_HOME_VOLUME` if
you want a separate home for either image.

For the CASA image, quick reference once set up:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

Notes:

- With Docker Desktop (macOS/Windows), the project directory and this
  `docker-agents` directory must be visible to the Docker daemon: check
  Docker Desktop → Settings → Resources → File sharing. On Linux (native
  docker or podman) there is no such restriction.
- All containers started this way share one set of credentials, settings, and
  CASA runtime data: the named `agent-home` volume mounted at `/home/node`.
- The image contains CASA 6.6.6-18 with ALMA Pipeline 2025.1.0.37. It is a
  Linux x86-64 distribution, so the scripts select `linux/amd64`; Docker
  Desktop emulates that architecture on Apple Silicon.

## Configuration

All scripts accept these optional environment variables:

| Variable | Default | Meaning |
|---|---|---|
| `AGENTS_ENGINE` | auto-detect | `docker` or `podman` |
| `AGENTS_IMAGE` | `my-claude` (CASA), `my-claude-cli` (CLI only) | image name to build/run |
| `AGENTS_HOME_VOLUME` | `agent-home` | named volume mounted at `/home/node` |
| `AGENTS_PLATFORM` | `linux/amd64` (CASA), host native (CLI only) | image platform; current pipeline CASA requires x86-64 Linux |
| `AGENTS_CASA_HOME` | `~/.casa` | host CASA directory read by `seedCasaData` |
| `AGENTS_PULL` | `0` | set to `1` for either update script to refresh the Node base too (may rebuild CASA for `updateDocker`) |
| `AGENTS_SECCOMP` | bundled profile | seccomp profile path for either run script; set to `""` to use the engine default |
| `CLAUDE_CODE_VERSION`, `CODEX_VERSION` | `latest` | optional npm version pins for either update script |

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

## Step 1 — Build the CASA image

```bash
cd /path/to/docker-agents
./updateDocker
```

This downloads and installs CASA 6.6.6-18 plus ALMA Pipeline 2025.1.0.37 into
the image, then installs the latest Claude Code and Codex releases. The initial
CASA build is large; it is done once. Starting containers with `runDocker`
reuses the image and performs no build or CASA installation.

For a direct build, the equivalent command is:

```bash
docker build --platform linux/amd64 -t my-claude .
```

(Podman: same commands with `podman build`.)

### Updating both CLIs later

Run `./updateDocker` from this directory. It passes a fresh cache token to the
CLI layer so npm resolves the current `latest` releases. CASA is installed in
an earlier layer and stays cached unless its version/URL or the Node base image
changes, `AGENTS_PULL=1` fetches a changed base, the build cache is cleared, or
the build moves to a new machine.
Rebuilding does not affect credentials or CASA runtime data because both live
in the separate `agent-home` volume.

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

Run `./runDocker`, start `claude`, select the Claude subscription login, and
complete the browser flow. The resulting Linux credential file is written to
the persistent `agent-home` volume.

## Step 3 — Codex auth: seed the named volume

Codex keeps its credentials in a plain file (`~/.codex/auth.json`), so it *can*
be copied — but don't bind-mount your real `~/.codex` (trap 2, and it would
share your host state). Stream a copy into the `agent-home` volume via stdin
instead:

```bash
docker run --rm -i -v agent-home:/home/node my-claude \
  sh -c 'mkdir -p ~/.codex && cat > ~/.codex/auth.json && chmod 600 ~/.codex/auth.json' \
  < ~/.codex/auth.json
```

One-time. The volume persists across containers, and codex refreshes its own
copy of the token inside the volume from then on. If codex ever stops
authenticating (refresh-token drift between host and container), just rerun
this command.

Prerequisite: you've logged in to codex on the host at some point
(`codex login`), so `~/.codex/auth.json` exists. If you don't use codex, skip
this step entirely.

## Step 4 — Seed CASA runtime data (one-time)

CASA 6.6.4 and later keep external runtime and measures data under
`~/.casa/data`; the pipeline tarball intentionally does not bundle it. Copy the
already-populated, platform-independent data from the host into the named agent
home:

```bash
cd /path/to/docker-agents
./seedCasaData
```

The script streams `~/.casa/data` into `agent-home` and does not bind-mount it.
It deliberately excludes `~/.casa/config.py` and `startup.py`, which may contain
macOS paths or arbitrary user code. Existing files are updated but not deleted.

If the host has no `~/.casa/data`, skip this step. The image entrypoint creates
an empty directory and CASA downloads the required data on its first start.
That download is also one-time because `/home/node` is the persistent named
volume. Subsequent containers reuse it.

## Step 5 — Run it

`./runDocker` from the project you want to work on:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

which runs:

```bash
docker run -it --rm \
  --platform linux/amd64 \
  --security-opt seccomp=/path/to/docker-agents/docker-sandbox/codex-userns-seccomp.json \
  -v agent-home:/home/node \
  -v "$(pwd)":/workspace \
  my-claude bash
```

- `--security-opt seccomp=...` — Docker's default seccomp profile **plus
  unprivileged user namespaces**, which codex's bundled bubblewrap sandbox
  needs (see "The seccomp profile" below)
- `-v agent-home:/home/node` — both agents' credentials, settings, history, and
  memory persist here across runs; no env vars or host mounts needed
- `-v "$(pwd)":/workspace` — the project you ran it from

Inside the container:

```bash
claude --dangerously-skip-permissions
codex --dangerously-bypass-approvals-and-sandbox   # --yolo for short
casa --nogui
```

One-shot (non-interactive) from the host — `runDocker` passes extra arguments
through as the container command:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker claude --dangerously-skip-permissions -p "your task here"
/path/to/docker-agents/runDocker codex exec --skip-git-repo-check \
  --dangerously-bypass-approvals-and-sandbox "your task here"
```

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

`runDocker` and `runDockerCli` apply the profile by default. To regenerate it (e.g. after moby
updates its default profile): `python3 docker-sandbox/make-codex-seccomp.py
docker-sandbox/moby-default-seccomp.json`, or run it with no argument to fetch
the current moby default from GitHub. `moby-default-seccomp.json` is a pinned
copy of the default so regeneration works offline.

Smoke tests inside a fresh container:

```bash
unshare -U true && echo userns-ok

"$(find /usr/local/lib/node_modules/@openai/codex -name bwrap | head -1)" \
  --unshare-user --ro-bind / / true && echo bwrap-ok
```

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

## Updating Claude Code and Codex in the image

The CLIs are baked into each image at build time—updating them on the host does
nothing for the container. Refresh the CLI-only image with `./updateDockerCli`.
To refresh the CASA image, run:

```bash
cd /path/to/docker-agents
./updateDocker
```

The script changes a cache token used only by the npm layer. Docker therefore
reuses the earlier CASA pipeline layer while installing current agent CLI
releases. A CASA re-download occurs only when its build inputs or base image
change, the build cache is removed, or the build runs on a machine without that
cache. Auth and CASA data are untouched in the `agent-home` volume.

## Keeping the repo publishable

This directory is meant to be committed to a public repo. Keep it that way:

- Never commit `.claude/` or `.codex/` directories (the `.gitignore` here
  covers both) — even `settings.local.json` files without tokens contain
  machine-specific paths, command approvals, and history.
- Credentials only ever live in the `agent-home` **volume**, which is engine
  state on each machine, never in this repo or the image.
- If you add docs or scripts, use placeholder paths (`/path/to/project`), not
  real ones from your machine.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `--dangerously-skip-permissions cannot be used with root/sudo privileges` | Container running as root. Rebuild the image (it must contain `USER node`) and make sure nothing overrides the user (`docker run -u ...`). |
| `bwrap: No permissions to create a new namespace` (codex tools fail; plain chat works) | Container started without the custom seccomp profile. Start a **fresh** container via `runDocker` (it applies `docker-sandbox/codex-userns-seccomp.json`); see "The seccomp profile" above. |
| `path is not shared from the host and is not known to Docker` | Docker Desktop only: the project, `docker-agents` directory, or another bind-mount path is outside the file-sharing roots. Add it in Docker Desktop → Settings → Resources → File sharing (and never bind-mount `~/.claude`/`~/.codex` — use the named-volume seeding instead). |
| Interactive claude shows "Select login method" | The `agent-home` volume was deleted or not mounted. Repeat the container login (step 2). |
| Browser says `Invalid OAuth Request — Missing redirect_uri parameter` | The login URL was truncated while being copied from the wrapped TUI. Capture the complete URL and repeat the login. |
| Codex auth errors in container | Stale token in the volume. Rerun the step 3 seeding command. |
| CASA says its measures/data path is missing | Run `./seedCasaData`, or ensure `agent-home` is mounted and start CASA once so it can populate `~/.casa/data`. |
| `exec format error` while starting CASA | The container was not run as `linux/amd64`. Use the supplied scripts and do not override `AGENTS_PLATFORM`. |
| Old versions of Claude Code/Codex in container | Run `./updateDocker` (see "Updating" above). |
| Permission/labeling errors on the project mount (Fedora/RHEL + podman) | SELinux blocking the bind mount. Run with `AGENTS_ENGINE=podman` and add `:z` to the workspace mount by editing `runDocker`, or relabel the project directory. |
