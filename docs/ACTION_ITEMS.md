# Action items (for Brian)

Open items need your decision, review or action. When done, move an item to
Resolved as `R<n>` with the outcome.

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
- **A2 (2026-12-06, optional) Check rootless Podman on the Linux box.** Run
  the probes from the 2026-12-06 session (subuid/subgid entries, setuid
  `newuidmap`, `unshare -Ur id`, home filesystem type, cgroup delegation). If
  they pass, Podman would give that box the Docker network options.
- **A3 (2026-12-06, optional) Decide on egress control.** Design discussed but
  not built: an egress proxy, reached through a Unix socket, with modes
  `public` (block local network) and `allowlist` (host-name regexes), working
  on Docker, Podman and Apptainer.

## Resolved

(none yet)
