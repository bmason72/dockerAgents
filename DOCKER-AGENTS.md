# Running Claude Code + Codex in Docker (no API key, OAuth only)

Goal: run `claude` and `codex` with few constraints (`--dangerously-skip-permissions`
/ `--dangerously-bypass-approvals-and-sandbox`) inside a Linux container,
authenticated with the same subscriptions used on the host — **without ever
bind-mounting the host's `~/.claude` or `~/.codex` into the container**.
Credentials live in a named volume instead, seeded once.

Works with Docker or Podman: the scripts auto-detect whichever is installed
(override with `AGENTS_ENGINE=docker` or `AGENTS_ENGINE=podman`).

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
- All containers started this way share one set of credentials, settings, and
  memory: the named `agent-home` volume mounted at `/home/node`.

## Configuration

All scripts accept these optional environment variables:

| Variable | Default | Meaning |
|---|---|---|
| `AGENTS_ENGINE` | auto-detect | `docker` or `podman` |
| `AGENTS_IMAGE` | `my-claude` | image name to build/run |
| `AGENTS_HOME_VOLUME` | `agent-home` | named volume mounted at `/home/node` |
| `AGENTS_SECCOMP` | bundled profile | seccomp profile path for `runDocker`; set to `""` to use the engine default |

## Why the obvious approaches fail

Three separate traps, each of which looks like a different bug:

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

## Step 1 — Build the image

`Dockerfile` (in this directory):

```dockerfile
FROM node:22
ARG CLAUDE_CODE_VERSION=latest
ARG CODEX_VERSION=latest
RUN npm install -g \
    "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
    "@openai/codex@${CODEX_VERSION}"
USER node
WORKDIR /workspace
```

```bash
cd /path/to/docker-agents
docker build -t my-claude .
```

By default this installs the **latest** CLI versions at build time. For
repeatable builds, pin them:

```bash
docker build -t my-claude \
  --build-arg CLAUDE_CODE_VERSION=<x.y.z> \
  --build-arg CODEX_VERSION=<x.y.z> .
```

(Podman: same commands with `podman build`.)

### Updating both CLIs later

Run `./updateDocker` from this directory. It rebuilds with `--pull --no-cache`
so Docker cannot reuse the old npm-install layer, then reports both installed
versions. Rebuilding or replacing the image does not affect authentication:
credentials live in the separate `agent-home` named volume. Do not remove that
volume unless you intend to sign in again.

## Step 2 — Claude auth: `./dockerClaudeLogin` (one-time)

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

`./dockerClaudeLogin` automates the whole dance:

```bash
cd /path/to/docker-agents
./dockerClaudeLogin
```

It runs claude in a throwaway container attached to the `agent-home` volume,
walks the onboarding/login screens (including `/login` if already logged in),
extracts the **complete** OAuth URL from the pty log, and prints it — also
copying it to the clipboard when a clipboard tool exists (`pbcopy` on macOS,
`wl-copy`/`xclip` on Linux, `clip.exe` on WSL; otherwise copy the printed URL).
You open it in the browser, authorize, paste the code it shows back into the
script's prompt, and the script confirms the login with a real request.

<details>
<summary>Manual fallback (what the script automates)</summary>

1. `./runDocker`, then `claude` → pick **1. Claude account with subscription**.
2. In a second host terminal, extract the full URL from a session log. To have a
   log, start claude as `script -f -q -c claude /workspace/login.log` instead, then:
   `grep -aoE 'https://[a-zA-Z0-9./?&=_%+~:-]+' login.log | grep authorize | tail -1`
3. Open in browser, authorize, copy the code, paste into the container prompt.
4. Delete `login.log`.
</details>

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

## Step 4 — Run it

`./runDocker` from the project you want to work on:

```bash
cd /path/to/project
/path/to/docker-agents/runDocker
```

which runs:

```bash
docker run -it --rm \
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

`runDocker` applies the profile by default. To regenerate it (e.g. after moby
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

## Updating claude / codex in the container

The CLIs are baked into the image at build time — updating them on the host
does nothing for the container. To update the container versions:

```bash
cd /path/to/docker-agents
docker build --no-cache -t my-claude .
```

`--no-cache` matters: without it Docker reuses the cached `npm install -g`
layer and you keep the old versions. Auth is untouched — credentials live in
the `agent-home` volume, not the image, so no re-login after a rebuild. Check
with:

```bash
docker run --rm my-claude bash -c 'claude --version; codex --version'
```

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
| Interactive claude shows "Select login method" | The `agent-home` volume was deleted or not mounted. Rerun `./dockerClaudeLogin` (step 2). |
| Browser says `Invalid OAuth Request — Missing redirect_uri parameter` | Truncated login URL (hand-copied from the wrapped TUI). Use `./dockerClaudeLogin`, which extracts the full URL. |
| Codex auth errors in container | Stale token in the volume. Rerun the step 3 seeding command. |
| Old versions of claude/codex in container | Rebuild with `--no-cache` (see "Updating" above). |
| Permission/labeling errors on the project mount (Fedora/RHEL + podman) | SELinux blocking the bind mount. Run with `AGENTS_ENGINE=podman` and add `:z` to the workspace mount by editing `runDocker`, or relabel the project directory. |
