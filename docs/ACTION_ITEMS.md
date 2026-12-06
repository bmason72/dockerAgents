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
- **A2 (2026-12-06, optional) Check rootless Podman on the Linux box.** Run
  the block below there and give the output to an agent. Best result: you have
  subuid/subgid entries (or an admin adds one line to each of `/etc/subuid`
  and `/etc/subgid`, plus the `uidmap` package); then normal rootless Podman
  works with `runDocker` as is. Without them, only a fragile single-UID mode
  is possible; the 2026-12-06 assessment advises against it.

  ```bash
  echo "== subuid/subgid (an entry means normal rootless Podman can work)"
  grep "^$(id -un):" /etc/subuid /etc/subgid || echo "none"
  echo "== newuidmap/newgidmap (need setuid or file capabilities)"
  for b in newuidmap newgidmap; do p=$(command -v $b) && ls -l "$p" && { getcap "$p" 2>/dev/null; true; } || echo "$b: not installed"; done
  echo "== unprivileged user namespaces (want uid=0)"
  unshare -Ur id; cat /proc/sys/user/max_user_namespaces
  echo "== /dev/net/tun (pasta networking)"
  ls -l /dev/net/tun
  echo "== kernel (5.13+ gives native rootless overlay storage)"
  uname -r
  echo "== home filesystem (nfs = put Podman storage elsewhere) and local disk candidates"
  stat -f -c %T "$HOME"; df -hT /tmp /var/tmp /scratch /local 2>/dev/null
  echo "== cgroups (want cgroup2fs, and memory + pids in your controllers)"
  stat -f -c %T /sys/fs/cgroup
  cat "/sys/fs/cgroup/user.slice/user-$(id -u).slice/user@$(id -u).service/cgroup.controllers" 2>/dev/null || echo "no delegated user cgroup"
  echo "== podman already present?"
  command -v podman && podman --version
  ```
- **A3 (2026-12-06, optional) Decide on egress control.** Design discussed but
  not built: an egress proxy, reached through a Unix socket, with modes
  `public` (block local network) and `allowlist` (host-name regexes), working
  on Docker, Podman and Apptainer.

## Resolved

(none yet)
