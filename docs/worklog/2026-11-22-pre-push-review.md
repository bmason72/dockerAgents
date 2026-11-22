# Pre-push review and privacy audit (2026-11-22)

## 1. Status

Nothing is unpushed. All changes are uncommitted on `main`.

## 2. What the change set does

- It reverses commit e317695. CASA is removed from the Dockerfile, along with the x86 tarball, the `agents-entrypoint` COPY/ENTRYPOINT and `.casa/data`.
- The image becomes native-arch. `runDocker` and `updateDocker` pass `--platform` only if `AGENTS_PLATFORM` is set.
- Linux `uv`/`uvx` is added via `COPY --from=ghcr.io/astral-sh/uv:latest`, with `UV_*` env vars so the cache and managed Pythons persist in the `agent-home` volume.
- The apt tools fd-find, jq, ripgrep and sqlite3 are added.
- `README.md` and `DOCKER-AGENTS.md` drop the CASA/seed steps, gain a uv section and have their steps renumbered.
- The staged deletions are `agents-entrypoint` and `seedCasaData`. Nothing in the working tree references them any more.
- Issues:
  - `uv:latest` is unpinned, so builds are not reproducible.
  - No build has been run to verify the change.
- Untracked files:
  - `READMEmine.md`, `DOCKER-AGENTSmine.md` and `runDockerMine` are stale older variants. They reference the removed `dockerClaudeLogin`, and `runDockerMine` hard-codes `-p 8080:8080`.
  - `DOCKER.md` is a dated design note marked untested. It is mostly about an unrelated private project.

## 3. Recommendation on commit/push

1. Test-build first with `updateDocker`, then start a container with `runDocker`.
2. Commit the tracked modifications and deletions as one commit, e.g. "Remove CASA; native-arch image; add uv".
3. Pin uv to a version (see section 5).
4. Do not add `DOCKER.md` or the `*mine` files. Move them out of the repo, or delete them after a personal review.
5. Then push.

## 4. Privacy scan

Scope: the working tree plus all 5 commits on all refs.

No secrets were found. History has no API keys, OAuth credentials, tokens, `.env` files, credentials or auth JSON, SSH keys or session logs. All "token" hits are documentation text or the `AGENTS_CLI_UPDATE_TOKEN` cache-bust build ARG, which carries no value.

**Medium**
- Commit author metadata exposes a personal email address in all 5 commits. It is already public in pushed history.
- Untracked `DOCKER.md` contains absolute home-directory paths and describes an unrelated private project and the local home layout. Do not commit it.

**Low**
- The `*mine` files and `runDockerMine` contain no secrets or personal paths. They are stale and redundant, and they hint at private tooling (a codex bridge). Do not commit them.
- `.gitignore` already covers `.claude/`, `.codex/`, `codex-bridge/`, `tmp/`, `*.log`, `*.db` and `.DS_Store`, but it has gaps (see section 5).
- `.claude/settings.local.json` is ignored and was never committed. It holds only two harmless allowlist entries.
- `docker-sandbox/` is tracked and contains only seccomp JSON and a generator script.

**Mount review (`runDocker`)**
- It mounts only the named `agent-home` volume and `$(pwd)` at `/workspace`.
- It does not mount `~`, `~/.ssh`, `~/.aws` or the docker socket, and it does not use `--privileged`.
- The custom seccomp profile allows unprivileged user namespaces. This is deliberate and documented, and it slightly widens the kernel attack surface.
- Caveat: running it from `$HOME` would expose the whole home directory read-write.

## 5. Recommended follow-ups

- Add these to `.gitignore`:
  - `*mine*`
  - `.env*`
  - `.claude.json`, `auth.json`, `credentials.json`, `.credentials.json`
  - `CLAUDE.local.md`
  - `agent-home/`, `.casa/`
  - `*.pem`, `*.key`, `id_*`
  - `*.jsonl`, `*history*`
  - `junk/`
  - `DOCKER.md`, or move it out of the repo
- Switch future commits to the GitHub noreply address. Enable "Keep my email private" and "Block pushes that expose my email". Rewriting existing history is optional and only worthwhile if the repo has no forks or clones.
- Add a guard to `runDocker` that refuses or warns when `pwd` equals `$HOME`.
- Pin uv, for example `ghcr.io/astral-sh/uv:<x.y.z>`, ideally as a build ARG.

## Update: dual-image plan adopted

The change set is now "add a plain variant alongside CASA" rather than "remove
CASA". Follow-ups done:

- Restored `agents-entrypoint` and `seedCasaData` (the latter now defaults to
  the CASA image and linux/amd64).
- `Dockerfile` is multi-stage (`common`, `plain`, `casa`, `final`), selected
  with `VARIANT`; the CLI layer follows CASA so CLI refreshes keep it cached.
- uv pinned via `UV_VERSION` (0.13.9) instead of `:latest`.
- `updateDocker [--casa|--all]` and `runDocker --casa` added.
- `runDocker` refuses to run from `$HOME` or `/` (`AGENTS_ALLOW_HOME=1` overrides).
- `.gitignore` gaps closed with anchored patterns for the personal root files.
- README and DOCKER-AGENTS describe both images.

Still open: switch to the GitHub noreply commit email.
