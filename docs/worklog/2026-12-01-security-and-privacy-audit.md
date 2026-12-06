# Security and Public-Repo Privacy Audit (2026-12-01)

## 1. Executive Summary

This report audits the `dockerAgents` repository for:

1. **Public-repository privacy & secret disclosure** across the tracked working tree, all git history (including deleted files and submodule history), and local git-ignored files.
2. **Security of the container build, runtime launcher, seccomp profile, agent configurations, and documented workflows.**

### Headline Verdicts

- **Secrets & credentials in public repo: PASS (none found).** No API keys, OAuth/refresh tokens, JWTs, private keys, `.env` files, or credentials exist in any tracked file or anywhere in the 14 commits of git history (including the deleted `dockerClaudeLogin` script).
- **Privacy hygiene: Minor historical & local-file items.** Older git commits (`0e41498`–`dc14a64`) retain a personal email address in commit metadata (already fixed for newer commits starting at `ee426db`), and the `skills/alma-data-skill` submodule history contains institutional and personal email addresses. Locally, git-ignored `DOCKER.md` holds absolute host home paths and unrelated private project details; it is protected by `.gitignore` but **not** by a `.dockerignore` during image builds.
- **Container & setup security: Good baseline isolation, with actionable supply-chain and containment gaps.** The setup avoids major anti-patterns (no root runtime, no host `~/.claude`/`~/.codex`/`~/.ssh` bind mounts, no Docker socket mount, no `--privileged`, no host env-var forwarding). The highest-priority risks are:
  1. Unverified `curl | bash` (`agy`) and unpinned `@latest` `npm install` running as `root` during image build (**H-1**, **H-2**).
  2. A single shared read-write `agent-home` volume holding all agent credentials, memory, and `uv` interpreters across projects of differing trust levels (**H-3**).
  3. Missing container runtime hardening (`--cap-drop=ALL`, `no-new-privileges`, resource limits, optional egress controls) combined with an expanded user-namespace seccomp profile (**M-1**–**M-3**).

### Summary Counts

| Severity | Privacy / Leakage | Code & Setup Security | Total |
|---|---:|---:|---:|
| Critical | 0 | 0 | **0** |
| High | 0 | 3 | **3** |
| Medium | 2 | 10 | **12** |
| Low | 1 | 6 | **7** |
| Info / Positive | 2 | 7 | **9** |

---

## 2. Scope and Methodology

- **Tracked files inspected:** `Dockerfile`, `agents-entrypoint`, `runDocker`, `updateDocker`, `seedCasaData`, `.gitignore`, `.gitmodules`, `README.md`, `DOCKER-AGENTS.md`, `docs/worklog/2026-11-22-pre-push-review.md`, `docker-sandbox/*`, `claude/*`, `codex/*`, `skills/project-layout/*`, `skills/bmason-memo-style/*`, `skills/ngvla-imaging/*`, and `skills/alma-data-skill/*` (submodule).
- **Git history inspected:** All 14 commits and every git blob in `main` (including deleted `dockerClaudeLogin`), plus commit metadata in `skills/alma-data-skill`.
- **Git-ignored local files inspected (not tracked):** `.claude/settings.local.json`, `DOCKER.md`, `DOCKER-AGENTSmine.md`, `READMEmine.md`, `runDockerMine`, `tmp/` (empty).
- **Verification checks:** Pattern scans for provider keys (`sk-ant-*`, `sk-*`, `AIza*`, `AKIA*`, GitHub tokens, JWTs, PEM keys, Bearer headers), emails, private IPs, URLs, and absolute home paths; semantic JSON diff of `docker-sandbox/moby-default-seccomp.json` vs. `docker-sandbox/codex-userns-seccomp.json`.

> **Publication safety note:** This report intentionally omits verbatim email addresses, local host paths, and private project names from git-ignored files so that it can be safely committed to the public repository.

---

## 3. Public-Repository Privacy & Secret Disclosure Audit

### P-1 (Medium — Historical): Personal/institutional email addresses in older git commit metadata
- **Where:** Main repo commits `0e41498` through `dc14a64` (8 commits); `skills/alma-data-skill` submodule commits `aaf6034`, `4e8d771`, `fa699d5`, and `8f54732` (4 commits).
- **Finding:** Older main-repo commits record a personal Gmail address in author/committer headers, and submodule commits record both an institutional email address and a personal Gmail address. Newer main-repo commits (`ee426db`–`8efd6c9`) already use the GitHub `users.noreply.github.com` address. (Note: `docs/worklog/2026-11-22-pre-push-review.md:83` still notes this as open even though subsequent commits adopted the noreply address.)
- **Recommendation:** Keep GitHub's "Keep my email addresses private" and "Block command line pushes that expose my email" enabled, and configure the noreply address in the `alma-data-skill` repo for future commits. Rewriting already-pushed history is optional and only worth doing if you are willing to force-push and invalidate existing clones.

### P-2 (Medium — Local Hygiene): Git-ignored `DOCKER.md` and `*mine*` files remain in repo root
- **Where:** Local untracked/ignored files `DOCKER.md`, `DOCKER-AGENTSmine.md`, `READMEmine.md`, `runDockerMine`, and `.claude/settings.local.json`.
- **Finding:**
  - `DOCKER.md` contains real absolute macOS home-directory paths and describes an unrelated private project.
  - `READMEmine.md`, `DOCKER-AGENTSmine.md`, and `runDockerMine` are stale personal variants referencing port `8080` forwarding (`-p 8080:8080`) and older local tooling.
  - `.claude/settings.local.json` contains only two benign command allowlist entries for `codex-bridge/codex_bridge.sh` (no secrets).
  - None of these are tracked by git, **but** because there is no `.dockerignore`, they are all sent into the Docker build context on every `updateDocker` run (see **M-5**).
- **Recommendation:** Move `DOCKER.md` and the stale `*mine` files out of this repository directory (or delete them once no longer needed), and add a `.dockerignore`.

### P-3 (Low): Minor `.gitignore` coverage gaps
- **Where:** `.gitignore:1-34`
- **Finding:** `.gitignore` already covers `.claude/`, `.codex/`, `.gemini/`, `codex-bridge/`, `.env`, `.env.*`, `auth.json`, `credentials.json`, `.credentials.json`, `.claude.json`, `*.pem`, `*.key`, `id_rsa*`, `id_ed25519*`, `*.jsonl`, `.bash_history`, and root-anchored personal files. Minor omissions include `CLAUDE.local.md`, `agent-home/`, `.casa/`, `junk/`, `*.p12`, `*.pfx`, `.netrc`, and shell/tool history files (`*_history`). Root-anchored `/*mine.md` / `/*Mine` also would not catch similarly named files in subdirectories.
- **Recommendation:** Add those patterns defensively to `.gitignore`.

### P-4 (Info): Public identity and benign tooling references in tracked files
- **Where:** `skills/bmason-memo-style/*`, `skills/ngvla-imaging/references/hpc-operations.md:4`, `skills/project-layout/SKILL.md`, `claude/CLAUDE.md:8-11`, `docker-sandbox/make-codex-seccomp.py:53`, `docker-sandbox/codex-userns-seccomp.json:894`.
- **Finding:** Tracked skills intentionally reference the author's public name/handle, public NRAO/NGVLA/GBT/ALMA technical memos (including a quoted public-memo contact line), public HPC cluster `TACC Stampede3`, and generic local tooling names (`codex-bridge`, `astra_seer`, `ngvla_subarrays`, `/workspace/myWriting/txt/`). None expose secrets, private infrastructure endpoints, account IDs, or unpublished proprietary content.
- **Recommendation:** Acceptable for a personal public repo; no action required unless you prefer to generalize personal handles or split `skills/` into a separate repository as noted in `README.md`.

### P-5 (Info — Verified Clean): Deleted `dockerClaudeLogin` and `skills/alma-data-skill`
- **Finding:** `git show 0e41498:dockerClaudeLogin` contains only OAuth automation shell code with no tokens or personal data. All URLs in `skills/alma-data-skill` point to public ALMA, NRAO, ESO, NAOJ, IVOA, arXiv, and Zenodo documentation.

---

## 4. Security Audit of Code, Container Build, and Runtime Setup

### High Severity

#### H-1: Unverified `curl | bash` executed as `root` for Antigravity CLI (`agy`)
- **Location:** `Dockerfile:138-141`
- **Issue:** `curl -fsSL https://antigravity.google/cli/install.sh | bash -s -- --dir /usr/local/bin` runs while `USER root` is active, without version pinning, without integrity verification of `install.sh` itself, and without restricting `curl` to HTTPS (`--proto '=https' --tlsv1.2`). Although the comment notes that `install.sh` checks the binary's SHA-512, a compromised origin, CDN, or redirect chain serving a tampered installer script results in arbitrary `root` code execution during `docker build` and backdoors the resulting image.
- **Recommendation:**
  - Pin an explicit `agy` release version and expected SHA-256/SHA-512 checksum in `Dockerfile` `ARG`s.
  - Download the installer or release tarball to `/tmp` with `curl --proto '=https' --tlsv1.2 -fsSL`, verify its digest with `sha256sum --check` (or `sha512sum --check`) before executing/extracting, and remove temporary artifacts in the same `RUN` layer.

#### H-2: Unpinned `@latest` npm installs executing lifecycle scripts as `root`
- **Location:** `Dockerfile:124-131`, `updateDocker:48,56`
- **Issue:** `CLAUDE_CODE_VERSION` and `CODEX_VERSION` default to `latest`, and `updateDocker` busts the layer cache on every invocation via `AGENTS_CLI_REFRESH`. `npm install -g` runs as `root` without lockfile integrity verification (`package-lock.json`) or `--ignore-scripts`. A compromised package release or transitive dependency `preinstall`/`postinstall` script executes as `root` in the build container. In addition, line 128 omits `set -eu;`.
- **Recommendation:**
  - Pin vetted explicit versions (or commit a small `package.json` + `package-lock.json` and install with `npm ci` so npm verifies SHA-512 integrity hashes).
  - Run `npm audit signatures` after install (or verify npm provenance where published).
  - Add `set -eu;` on line 128, and consider installing into a `node`-owned prefix as `USER node` (or using `--ignore-scripts` if both CLIs remain functional without lifecycle scripts).

#### H-3: Single shared read-write `agent-home` volume expands credential & persistence blast radius across projects
- **Location:** `runDocker:51,74`, `Dockerfile:143-161`, `DOCKER-AGENTS.md:26-31`
- **Issue:** Every container started by `runDocker` mounts the same `agent-home` volume read-write at `/home/node`. That volume holds:
  - Plaintext OAuth/refresh tokens (`~/.claude/.credentials.json`, `~/.codex/auth.json`, `~/.gemini/`).
  - Agent settings, hooks, skills, memories, and session logs from all projects.
  - Shared `uv` managed Python interpreters (`UV_PYTHON_INSTALL_DIR`) and wheel cache (`UV_CACHE_DIR`).
  Because containers are meant to run agents autonomously (`--dangerously-skip-permissions` / `--yolo`) with full outbound network access, a prompt injection or malicious build/test script in **any single untrusted repository** can:
  1. Exfiltrate all AI subscription tokens.
  2. Read conversation history or memory from unrelated sensitive projects.
  3. Persist backdoors in `~/.bashrc`, agent hooks/settings, or `uv`'s cached Python binaries/wheels, silently compromising **every subsequent trusted project** run in `runDocker`.
- **Recommendation:**
  - Segregate `AGENTS_HOME_VOLUME` by trust boundary (e.g., `agent-home-trusted` vs. `agent-home-untrusted`, or per-project volumes for third-party code).
  - Never store unrelated host credentials (`~/.ssh`, `~/.aws`, `~/.netrc`, git tokens) inside `agent-home`.
  - Document the cross-project trust boundary explicitly in `DOCKER-AGENTS.md`.

---

### Medium Severity

#### M-1: Custom seccomp profile unconditionally enables user namespaces and legacy + new mount APIs
- **Location:** `docker-sandbox/make-codex-seccomp.py:33-56`, `docker-sandbox/codex-userns-seccomp.json:670-715,874-895`, `runDocker:67,73`
- **Issue:** Semantic verification confirms `codex-userns-seccomp.json` is an exact copy of `moby-default-seccomp.json` plus one unconditional `SCMP_ACT_ALLOW` rule covering 16 syscalls (`clone`, `unshare`, `setns`, `mount`, `umount`, `umount2`, `pivot_root`, `sethostname`, `setdomainname`, `mount_setattr`, `move_mount`, `open_tree`, `fsopen`, `fsconfig`, `fsmount`, `fspick`).
  - Appending `clone` without argument filtering overrides Docker's default `args[0]` bitmask restriction (`2114060288`) on `clone`.
  - While kernel capability checks still apply in the initial user namespace, creating a fresh user namespace (`CLONE_NEWUSER`) grants the container process full capabilities (`CAP_SYS_ADMIN`, `CAP_NET_ADMIN`, etc.) inside newly created user/mount/network namespaces. This meaningfully widens the host Linux kernel attack surface (historically a rich source of privilege-escalation CVEs in `nf_tables`/netfilter, mount/fsconfig parsers, and overlayfs).
  - When running Claude Code only, Antigravity only, or Codex with `--dangerously-bypass-approvals-and-sandbox` (`--yolo`), Codex's `bwrap` sandbox is not used at all, so the widened seccomp profile is enabled unnecessarily.
- **Recommendation:**
  - Default to Docker's standard seccomp profile unless Codex's `bwrap` sandbox is actually needed (e.g., opt-in `--codex-sandbox` flag, or invoke with `AGENTS_SECCOMP=""` whenever running Claude or `codex --yolo`).
  - Keep host kernels / Docker Desktop VM kernels patched and keep AppArmor/SELinux enabled.
  - Pair with `--cap-drop=ALL` and `--security-opt=no-new-privileges:true` (**M-2**).

#### M-2: Missing container hardening flags (`--cap-drop=ALL`, `no-new-privileges`, and resource limits)
- **Location:** `runDocker:69-75`
- **Issue:** `runDocker` retains Docker's default capability bounding set (`CAP_NET_RAW`, `CAP_SETUID`, `CAP_SETGID`, `CAP_SYS_CHROOT`, `CAP_DAC_OVERRIDE`, `CAP_MKNOD`, etc.) and does not pass `--security-opt=no-new-privileges:true`. Any setuid or file-capability binary in the Debian base or installed packages remains an unnecessary local escalation surface inside the container. It also sets no `--pids-limit`, `--memory`, or `--cpus` limits, leaving the host vulnerable to accidental or malicious fork bombs and OOM/CPU exhaustion.
- **Recommendation:**
  - Add `--cap-drop=ALL` and `--security-opt=no-new-privileges:true` to `runDocker` (verify `bwrap` still passes the smoke test in `DOCKER-AGENTS.md:329-332`; `bwrap` sets `PR_SET_NO_NEW_PRIVS` itself and works with `--cap-drop=ALL`).
  - Add configurable resource limits (e.g., `AGENTS_PIDS_LIMIT`, `AGENTS_MEMORY`, `AGENTS_CPUS` with sensible defaults such as `--pids-limit=512`).

#### M-3: Unrestricted container network egress and host/LAN/metadata reachability
- **Location:** `runDocker:69-75`
- **Issue:** Containers attach to the default bridge network with unrestricted internet egress, access to host-bound services (via `host.docker.internal` on Docker Desktop or the bridge gateway on Linux), RFC1918 LAN targets, and cloud metadata (`169.254.169.254` on cloud hosts). A compromised autonomous agent can silently exfiltrate `/workspace` code, `.env` files, or `agent-home` tokens, or probe local/LAN services.
- **Recommendation:**
  - Add an optional `AGENTS_NETWORK` setting in `runDocker` so offline tasks can run with `--network=none` and higher-sensitivity workflows can route through an egress-filtering proxy network that permits only required model API endpoints.

#### M-4: Weak MD5-only verification of CASA tarball from the same origin
- **Location:** `Dockerfile:64,92-100`
- **Issue:** The CASA stage downloads both the tarball and `${CASA_DOWNLOAD_URL}.md5` from the same server and checks MD5. MD5 is cryptographically broken (collision-vulnerable), and fetching the checksum from the same host only guards against download truncation, not origin or CDN compromise. Both `curl` invocations also omit `--proto '=https' --tlsv1.2`.
- **Recommendation:** Pin an explicit `ARG CASA_SHA256=...` verified independently in `Dockerfile`, check it with `sha256sum --check`, and pass `--proto '=https' --tlsv1.2` to `curl`.

#### M-5: Missing `.dockerignore` sends `.git/` and git-ignored local files into the Docker build context
- **Location:** Repository root (no `.dockerignore`); `updateDocker:76`
- **Issue:** `updateDocker` invokes `docker build ... "$SCRIPT_DIR"`, which uploads the entire repository directory—including `.git/`, `.claude/settings.local.json`, `DOCKER.md`, `runDockerMine`, and `skills/`—into the Docker daemon's build context. Although the current `Dockerfile` only `COPY`s `agents-entrypoint`, omitting `.dockerignore` unnecessarily exposes local sensitive files to remote builders or BuildKit caches and creates a latent leak hazard if a future edit adds `COPY . ...`.
- **Recommendation:** Add a minimal `.dockerignore` that excludes everything (`*`) and explicitly allows only what `Dockerfile` needs (`!agents-entrypoint`).

#### M-6: Unpinned base image digests and stale OS security patches by default
- **Location:** `Dockerfile:16,18,23`, `updateDocker:61-65`
- **Issue:**
  - `node:22-bookworm` is a floating tag (unpredictable changes across rebuilds), and `ghcr.io/astral-sh/uv:0.13.9` is pinned by mutable tag rather than `@sha256:...` digest.
  - `updateDocker` sets `AGENTS_PULL=0` by default to keep the CASA layer cached, which means `node:22-bookworm` OS/OpenSSL/curl/Node security updates are never pulled unless the user remembers to pass `AGENTS_PULL=1`.
- **Recommendation:** Pin `node:22-bookworm@sha256:...` and `ghcr.io/astral-sh/uv:0.13.9@sha256:...` by immutable digest, and bump them (or run `AGENTS_PULL=1 ./updateDocker --all`) on a regular cadence.

#### M-7: Incomplete workspace bind-mount guard and host `.git` hook execution hazard
- **Location:** `runDocker:55-61,74`
- **Issue:**
  - The mount guard only blocks exact `$HOME` (`$home_real`) and `/`. It allows mounting parent directories (`/Users`, `/home`), system directories (`/etc`, `/var`, `/usr`), or sensitive home subdirectories (`~/.ssh`, `~/.aws`, `~/.gnupg`, `~/.kube`).
  - Line 55 resolves `here="$(pwd -P)"`, but line 74 mounts `"$(pwd)":/workspace` instead of `"$here":/workspace`, creating a mismatch if invoked through a symlink.
  - Because `/workspace` is mounted read-write, an autonomous agent inside the container can modify `.git/hooks/*` or `.git/config` (e.g., `core.sshCommand`, `core.fsmonitor`, `alias.*`). Running `git` on the host afterward can execute arbitrary attacker-controlled commands outside the container.
- **Recommendation:**
  - Mount `"$here":/workspace` on line 74.
  - Expand the forbidden-directory guard to reject system roots (`/etc`, `/var`, `/usr`, `/bin`, `/sbin`, `/System`, `/Library`), `dirname "$home_real"`, and sensitive subdirectories of `$home_real` (`.ssh`, `.aws`, `.gnupg`, `.kube`, `.config`, `.claude`, `.codex`, `.gemini`).
  - Document the `.git/` host-execution hazard in `DOCKER-AGENTS.md` (and for untrusted repos, inspect `git status` / `.git/hooks` / `.git/config` or mount `.git` read-only when commits aren't needed).

#### M-8: Documented clipboard-unwrap one-liner passes unvalidated container output to host `xargs open` / `xdg-open`
- **Location:** `README.md:106-115`, `DOCKER-AGENTS.md:126-137`
- **Issue:** The documented host commands:
  ```bash
  pbpaste | tr -d '[:space:]' | xargs open
  wl-paste | tr -d '[:space:]' | xargs xdg-open
  xclip -o -selection clipboard | tr -d '[:space:]' | xargs xdg-open
  ```
  pass clipboard contents directly through POSIX `xargs` (which interprets quotes and backslashes) to `open` / `xdg-open` with no `--` option terminator and no `https://` scheme check. If a user copies text manipulated by a compromised agent or TUI, `open`/`xdg-open` will accept leading flags (e.g., `-a...` on macOS) or non-HTTPS URI handlers (`file://`, `smb://`, `ssh://`, custom app schemes) on the host.
- **Recommendation:** Replace the one-liners with a safer pattern that validates the `https://` scheme, prints the host/URL for visual inspection, and uses `--` without `xargs`, e.g.:
  ```bash
  url="$(pbpaste | tr -d '[:space:]')"
  case "$url" in
    https://*) printf 'Opening: %s\n' "$url"; open -- "$url" ;;
    *) printf 'Refusing non-HTTPS clipboard text: %s\n' "$url" >&2 ;;
  esac
  ```
  (with `wl-paste` / `xclip -o -selection clipboard` and `xdg-open` on Linux).

#### M-9: Credential-handling sharp edges in `DOCKER-AGENTS.md` (`GEMINI_API_KEY` history leak and Codex seed umask)
- **Location:** `DOCKER-AGENTS.md:151-153,181`
- **Issue:**
  - Line 181 suggests `export GEMINI_API_KEY=...` inside the container shell. Because `HOME=/home/node` is the persistent `agent-home` volume, interactive `bash` records that command—including the raw API key—into `/home/node/.bash_history`.
  - Line 152 runs `sh -c 'mkdir -p ~/.codex && cat > ~/.codex/auth.json && chmod 600 ~/.codex/auth.json'`, which creates `~/.codex` with mode `0755` and briefly writes `auth.json` with mode `0644` before `chmod 600` (a small TOCTOU window, unlike `seedCasaData`, which sets `umask 077` first).
- **Recommendation:**
  - In Step 3b, recommend passing `-e GEMINI_API_KEY` (reading from host env without `=value`, so it does not appear in process args) or using `read -rs GEMINI_API_KEY && export GEMINI_API_KEY` (or `HISTCONTROL=ignorespace`) rather than typing literal keys into bash.
  - In Step 3, prepend `umask 077;` before `mkdir -p ~/.codex && cat > ~/.codex/auth.json`.

#### M-10: `make-codex-seccomp.py` fetches mutable `master` branch with no commit pin or integrity check
- **Location:** `docker-sandbox/make-codex-seccomp.py:28-29,64-65`
- **Issue:** When run without an argument, `make-codex-seccomp.py` downloads `raw.githubusercontent.com/moby/moby/master/vendor/github.com/moby/profiles/seccomp/default.json` without pinning a commit SHA, verifying a checksum, or validating that `defaultAction` is `SCMP_ACT_ERRNO` before writing `codex-userns-seccomp.json` in the current working directory.
- **Recommendation:** Default to reading the local vendored `moby-default-seccomp.json` adjacent to the script, pin any remote URL to an explicit commit SHA (with optional `--fetch`), and assert expected top-level fields (`defaultAction == "SCMP_ACT_ERRNO"`) before writing output.

---

### Low Severity

#### L-1: `runDocker` uses `set -e` rather than `set -euo pipefail`
- **Location:** `runDocker:29`
- **Issue:** Unlike `updateDocker` (`set -euo pipefail`) and `seedCasaData` (`set -euo pipefail`), `runDocker` omits `-u` and `-o pipefail`.
- **Recommendation:** Change line 29 to `set -euo pipefail`.

#### L-2: `updateDocker` silently ignores extra CLI arguments
- **Location:** `updateDocker:28-36`
- **Issue:** Only `$1` is inspected in `case "${1:-}" in`, so `./updateDocker --casa --all` or a mistyped second flag is silently ignored.
- **Recommendation:** Reject `[ "$#" -gt 1 ]` with the usage message and exit status `2`.

#### L-3: `AGENTS_ENGINE` is executed without validation
- **Location:** `runDocker:33-41,77`, `updateDocker:38-46,80,99`, `seedCasaData:9-17,32,43`
- **Issue:** Any arbitrary command string set in `AGENTS_ENGINE` is executed directly. While environment variables are caller-controlled, validating the engine name catches accidental misconfiguration.
- **Recommendation:** Validate `case "${ENGINE##*/}" in docker|podman) ;; *) ... exit 1 ;; esac` (or check against an allowlist).

#### L-4: `Dockerfile` relies on host permissions for `agents-entrypoint` and unpinned `apt-get` versions
- **Location:** `Dockerfile:34-42,77-90,115`
- **Issue:** `COPY agents-entrypoint /usr/local/bin/agents-entrypoint` relies on the host checkout's executable bit; `apt-get` package versions are unpinned (standard for Debian images, slight reproducibility impact).
- **Recommendation:** Use `COPY --chmod=0755 agents-entrypoint /usr/local/bin/agents-entrypoint`.

#### L-5: `seedCasaData` relies on the image's default `ENTRYPOINT`
- **Location:** `seedCasaData:43-46`
- **Issue:** Invoking `"$IMAGE" sh -c ...` routes through `agents-entrypoint` rather than overriding `--entrypoint sh`. It works today because `agents-entrypoint` ends with `exec "$@"`, but passing `--entrypoint sh` decouples data seeding from future entrypoint changes.
- **Recommendation:** Add `--entrypoint sh` to the `run` invocation in `seedCasaData`.

#### L-6: Third-party Claude Code plugin documented without pinning or audit guidance
- **Location:** `README.md:30-42`
- **Issue:** `README.md` documents installing the third-party `https://github.com/skunkworks-ra/radio-analyst` plugin (which adds skills and MCP tools) directly from GitHub without commit pinning. Because plugins run inside the container with access to `/workspace` and `agent-home`, upstream updates carry supply-chain trust implications.
- **Recommendation:** Note in `README.md` that users should review upstream releases before running `claude plugin update`, especially when sharing `agent-home` across projects.

---

## 5. Positive Security Controls Already in Place

1. **Non-root container execution:** `Dockerfile` switches to `USER node` (uid 1000) and installs no `sudo` or `sudoers` rules.
2. **No host credential or socket bind-mounts:** `runDocker` never mounts host `~/.claude`, `~/.codex`, `~/.ssh`, `~/.aws`, `/var/run/docker.sock`, X11, or clipboard sockets, and never uses `--privileged`, `--net=host`, or `--pid=host`.
3. **No automatic host environment forwarding:** `runDocker` does not pass host API keys (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`) into containers.
4. **Thoughtful `seedCasaData` isolation:** Streams only `~/.casa/data` via stdin using `umask 077`, explicitly excluding `config.py` and `startup.py` (which may contain host paths or arbitrary startup code).
5. **Official OCI copy for `uv`:** `Dockerfile` copies `uv`/`uvx` from `ghcr.io/astral-sh/uv:${UV_VERSION}` rather than piping a remote install script into `sh`.
6. **Verified seccomp delta:** `codex-userns-seccomp.json` matches `moby-default-seccomp.json` verbatim except for the single documented `EXTRA_RULE`.
7. **Baseline `$HOME`/`/` mount guard:** `runDocker` already prevents accidental mounting of `$HOME` or `/`.

---

## 6. Prioritized Action Plan

### Quick Wins (Low effort, high risk reduction)
1. **Add `.dockerignore`** (`*` + `!agents-entrypoint`) and move git-ignored `DOCKER.md` / `*mine*` files out of the repo directory (**M-5**, **P-2**).
2. **Harden `runDocker`:** switch to `set -euo pipefail`, mount `"$here":/workspace`, expand the forbidden-directory list, add `--cap-drop=ALL --security-opt=no-new-privileges:true --pids-limit=512`, and support an optional `AGENTS_NETWORK` variable (**M-2**, **M-3**, **M-7**, **L-1**).
3. **Fix docs one-liners:** validate `https://` + `--` in the clipboard URL opener, add `umask 077` to Codex seeding, and warn against literal `export GEMINI_API_KEY=...` persisting in `.bash_history` (**M-8**, **M-9**).
4. **Update `Dockerfile` hygiene:** add `--proto '=https' --tlsv1.2` to all `curl` calls, add `set -eu;` to the npm `RUN`, use `COPY --chmod=0755 agents-entrypoint`, and pin a `CASA_SHA256` arg (**M-4**, **L-4**).

### Supply-Chain & Architecture Improvements
5. **Eliminate unverified `curl | bash` for `agy` and pin npm CLI versions** (with checksum/lockfile integrity verification) (**H-1**, **H-2**).
6. **Pin base images by `@sha256` digest** and establish a routine `AGENTS_PULL=1` / digest-bump cadence for OS security patches (**M-6**).
7. **Separate `AGENTS_HOME_VOLUME` by trust boundary** whenever working on untrusted third-party repos, and disable the widened seccomp profile (`AGENTS_SECCOMP=""`) when Codex's `bwrap` sandbox is not in use (**H-3**, **M-1**).
8. **Harden `make-codex-seccomp.py`, `updateDocker`, `seedCasaData`, and `.gitignore`** (**M-10**, **L-2**, **L-3**, **L-5**, **P-3**).

---

## 7. Disposition (2026-12-06)

Decided with the repo owner. Container model kept as is: rootful engine (Docker Desktop VM), non-root `node` user, custom userns seccomp profile on by default (codex-bridge relies on codex's bwrap sandbox). Running as root or codex-always-`--yolo` were evaluated and rejected; see `DOCKER-AGENTS.md` → "Container security model". Host test 2026-12-06: bwrap works with the profile + `no-new-privileges` + `--cap-drop=ALL`.

| Finding | Disposition |
|---|---|
| H-1, H-2 | Light hardening: `set -eux` on the npm layer, agy installer downloaded HTTPS-only to a file before running. Versions stay `@latest`. `npm audit signatures` skipped (unsupported for global installs, `EAUDITGLOBAL`). |
| H-3 | Accepted. Shared `agent-home` risk documented; no separate-volume workflow. |
| M-1 | Kept by default (see above); `AGENTS_SECCOMP=""` remains the opt-out. |
| M-2 | Done: `--cap-drop=ALL`, `no-new-privileges`, `--pids-limit` 4096 (not 512: headless Chromium threads count). No memory/CPU limits. |
| M-3 | Done: optional `AGENTS_NETWORK`. |
| M-4 | Deferred (would force a CASA layer re-download); revisit at the next CASA version bump. |
| M-5 | Done: `.dockerignore` allows only `agents-entrypoint`. |
| M-6 | Not done; rely on periodic `AGENTS_PULL=1 ./updateDocker`. |
| M-7 | Done: broader mount guard, resolved mount path, `.git` host-hook hazard documented. |
| M-8, M-9 | Done in docs (`openurl` helper; `umask 077`; no literal API keys in shell). |
| M-10 | Done: vendored profile by default, `--fetch` opt-in, `defaultAction` assertion. |
| L-1..L-5 | Done. L-6: README note. |
| P-1 | No action (would need history rewrite). P-2: local files left; `.dockerignore` keeps them out of builds. P-3: done. |

Also added: localhost-only port publishing (`AGENTS_PORTS`, off by default) and `./smokeTest`.
