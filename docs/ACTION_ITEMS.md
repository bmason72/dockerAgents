# Action items (for Brian)

Open items need your decision, review or action. Each item holds the commands
it needs, or a pointer to them. When done, move an item to Resolved as `R<n>`
with the outcome.

## Open

- **A1 (2026-12-06) Point the agents at the environment note.** The image now
  ships `/etc/agents-environment.md` (source:
  `docker-sandbox/agents-environment.md`). In your host clone of agent-config,
  add this line to `claude/CLAUDE.md` and `codex/AGENTS.md`:

  > If `/etc/agents-environment.md` exists, you are in the docker-agents
  > container: read it before you start work.

  For agy: global agy rules are deliberately not installed yet. If you want
  this note there, add a rules file holding only that line and link it from
  `install.sh` (check first which file agy reads, probably
  `~/.gemini/GEMINI.md`). Then rebuild (`./updateDocker --all`, and re-export
  the SIFs for Apptainer) and run `./smokeTest`.
- **A2 (2026-12-06, optional) Rootless Podman on the Linux box: ask the
  admin.** Probe results (2026-12-06): no subuid/subgid entries (the only
  blocker); `newuidmap`/`newgidmap` installed with file capabilities; user
  namespaces, `/dev/net/tun`, kernel 5.14 (RHEL 9.7), cgroup2 with `memory` and
  `pids` delegated (so do not set `AGENTS_CPUS` there) are all fine; home is
  NFS; Podman not installed. Ask the admin for: (1) a subuid/subgid range, e.g.
  `usermod --add-subuids 100000-165535 --add-subgids 100000-165535 <user>`;
  (2) `dnf install podman`; (3) a persistent local directory you own for
  container storage (not NFS, not the cleaned `/tmp` or `/var/tmp`). Then:
  1. `~/.config/containers/storage.conf`:
     ```toml
     [storage]
     driver = "overlay"
     rootless_storage_path = "/local/<user>/containers/storage"
     ```
  2. Copy the amd64 tar from `apptainer-export/` (written by
     `updateDocker --apptainer`) and run `podman load -i my-claude.tar`.
  3. `AGENTS_ENGINE=podman ./runDocker`, then `AGENTS_ENGINE=podman ./smokeTest`.

  No code changes are needed. If the admin says no, stay with Apptainer; the
  single-UID Podman mode was assessed as not worth its fragility.
- **A3 (2026-12-06, optional) Decide on egress control.** Design discussed but
  not built: an egress proxy, reached through a Unix socket, with modes
  `public` (block local network) and `allowlist` (host-name regexes), working
  on Docker, Podman and Apptainer.

## Resolved

(none yet)
