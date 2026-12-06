# Container pitfalls and why things are the way they are

Short notes on the non-obvious problems hit while building this setup, so they
are not rediscovered. The user-facing guide is `DOCKER-AGENTS.md`.

## "Rootless" vs "non-root"

- The engine is **rootful**. Docker Desktop runs a normal root daemon inside
  its Linux VM, and there is no user-namespace remapping: inside the container,
  `/proc/self/uid_map` is `0 0 4294967295`.
- The container is **non-root**: the agents run as `node` (uid 1000) with no
  sudo. That is "non-root container", not "rootless Docker".
- The container has its own PID namespace (PID 1 is `bash`) and cannot see
  host processes. It shares a kernel with the host, as every container does; on
  macOS that kernel belongs to the Docker Desktop VM.

## Codex's bubblewrap sandbox and the seccomp profile

- Codex runs its tools inside bubblewrap (`bwrap`), which must create an
  unprivileged user namespace. Docker's default seccomp profile only allows
  `clone`/`unshare` with namespace flags to processes holding `CAP_SYS_ADMIN`,
  so the error is `bwrap: No permissions to create a new namespace`.
- Fix: `docker-sandbox/codex-userns-seccomp.json` is Docker's default profile
  plus those calls. More kernel code becomes reachable, but on macOS the VM
  contains any escape. codex-bridge's `consult` (read-only) and `build`
  (workspace-write, no network) modes depend on this profile.
- **Running the agent as root does not fix this.** The default profile still
  requires `CAP_SYS_ADMIN`, which root in a container lacks unless you add
  `--cap-add SYS_ADMIN` or `--privileged`, both much worse. Claude Code also
  refuses `--dangerously-skip-permissions` as root, and root in the container
  can write anything in the bind-mounted project.
- **Running codex in YOLO mode only** (`--dangerously-bypass-approvals-and-sandbox`)
  would allow `AGENTS_SECCOMP=""`, but codex tasks would then have network
  access and could write into `agent-home` (credentials, hooks, `.bashrc`).
  Rejected 2026-12-06.

## `--cap-drop=ALL` and `no-new-privileges`

- Both are compatible with bwrap. The `node` user has no effective
  capabilities anyway, and a new user namespace gets a full capability set
  regardless of the parent's bounding set. Verified on the Mac host
  2026-12-06.
- Trap: simulating `--cap-drop=ALL` inside a container (`unshare -Ur` +
  `setpriv --bounding-set -all` + nested bwrap) **fails** with `setting up uid
  map: Operation not permitted`. That is an artifact of the uid-0 nested
  setup, not the real behavior. Test with a real `docker run --cap-drop=ALL`.

## Rosetta (CASA image on Apple Silicon)

- Rosetta cannot install seccomp filters for x86-64 processes (`EINVAL`), so
  Codex's sandbox panics on every command. `docker-sandbox/codex-wrapper`
  probes once and, only if the sandbox is broken, runs codex with
  `danger-full-access`. In that case the container is codex's only sandbox.

## agy's terminal sandbox and `/proc`

- agy sandboxes each shell command in its own user and PID namespaces and
  mounts a fresh procfs. The kernel refuses that while the engine's masked
  `/proc` paths are overmounted (`sbox: mount proc: operation not permitted`),
  so agy retries every command unsandboxed after a slow extra model turn.
- Fix: `AGENTS_UNMASK_PROC=1` (Docker `systempaths=unconfined`, Podman
  `unmask=ALL`). That exposes VM-wide `/proc` files. It is tolerable only
  because the agent is non-root with `--cap-drop=ALL`. Never combine it with
  root or `--cap-add`.

## Process limit

- `--pids-limit` counts threads, not just processes. Headless Chromium plus
  Node and test runners use hundreds of threads, so the default is 4096, not
  the 512 the audit suggested.

## Ports and networking

- Docker/Podman: ports are published on the host's `127.0.0.1` only
  (`AGENTS_PORTS`, off by default so concurrent containers don't collide).
  Servers in the container must listen on `0.0.0.0`.
- **Apptainer is the opposite.** It shares the host network: there is nothing
  to publish, and a server bound to `0.0.0.0` is reachable on the LAN. Bind to
  `127.0.0.1` there.
- Apptainer's defaults (host `$HOME`, env vars, PID namespace) are unsafe for
  this use, so `runDocker` passes `--compat` (or `--containall`) and a
  dedicated `--home`.

## Host-side hazards

- `/workspace` includes `.git`. An agent can change `.git/hooks` or
  `.git/config` (`core.fsmonitor`, `core.sshCommand`, aliases), and those then
  run **on the host** the next time you use git there.
- Long URLs copied from the container's TUI arrive with line breaks. Strip the
  whitespace on the host and only open `https://` URLs (the `openurl` helper in
  `DOCKER-AGENTS.md`); never pipe the clipboard through `xargs open`.
- Multi-line commands pasted from docs or chat also get mangled. Prefer
  scripts (`./smokeTest`) and single-line commands.

## Build context

- `.dockerignore` is an allowlist. When the Dockerfile gains a new `COPY` from
  the repo, add that path to `.dockerignore` too, or the build fails with
  "not found".
