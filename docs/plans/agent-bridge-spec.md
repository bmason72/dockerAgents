# agent_bridge.sh — high-level build spec

Status: draft, 2026-12-02. Developed in agent-config (`bridge/`); see agent-config/docs/plans/PLAN.md Phase B.

## Goal

One script that lets any of the three agent CLIs in the docker-agents image
(Claude Code `claude`, OpenAI Codex `codex`, Google Antigravity `agy`) hand a
self-contained task to another and get back a clean final answer. Minimum
requirement: Claude can call Codex and agy. The design should not prevent
Codex or agy from calling Claude, or each other.

It generalizes the existing `codex_bridge.sh` kit (`consult|build [--resume]`,
prompt on stdin, session id in `tmp/codex/session_id`). That kit keeps working
as a thin alias.

## Interface

```text
agent_bridge.sh <target> <mode> [--resume] [--role <name>] [--model M] [--effort E] < prompt.md
  target  claude | codex | agy
  mode    consult   read-only: analysis, critique, review; must not modify files
          build     may edit files under the working directory
  --resume          continue this target's last bridge session in this project
  --role            named preset (e.g. astra_seer, luna_worker, terra_worker)
                    that fixes target/model/effort/instructions; see Roles
```

Environment equivalents (override defaults, flags win): `BRIDGE_MODEL`,
`BRIDGE_EFFORT`, `BRIDGE_TIMEOUT` (seconds), `BRIDGE_DIR` (state dir, default
`<repo>/tmp/agent-bridge`). Keep `CODEX_MODEL` / `CODEX_EFFORT` for the alias.

### Output contract (identical for all targets)

- **stdout**: only the target's final answer text. No transcript, no tool logs.
- **stderr**: brief progress or errors.
- **exit code**: 0 ok; 2 usage; 3 target CLI missing or not logged in;
  4 timeout; 5 recursion limit; other non-zero = target failed.
- Side files in `$BRIDGE_DIR/<target>/`: `last_prompt.md`, `last_answer.md`,
  `transcript.log` (full raw output), `session_id`.

The caller (usually Claude) reads stdout. It reads `transcript.log` only when
something went wrong.

## Architecture

```text
agent_bridge.sh          arg parsing, preflight, recursion guard, timeout, state files
adapters/claude.sh       build argv for claude; extract answer + session id
adapters/codex.sh        same for codex
adapters/agy.sh          same for agy
roles.toml (or .sh)      named presets
doctor.sh                checks every target: installed, version, logged in, headless smoke test
codex_bridge.sh          exec agent_bridge.sh codex "$@"   (back-compat)
```

Each adapter implements the same four functions: `argv <mode> <resume>`,
`extract_answer <raw>`, `extract_session <raw>` and `check_auth`. Everything
target-specific stays in the adapters. Adding a fourth agent means adding one
file.

## Per-target notes (verify every flag against the installed CLI version)

| | consult (read-only) | build | resume | clean answer |
|---|---|---|---|---|
| codex | `codex exec --sandbox read-only --skip-git-repo-check -` | `--sandbox workspace-write` | `codex exec resume <id>` | `-o/--output-last-message FILE` |
| claude | `claude -p` with read-only tools only (`--allowedTools` Read/Grep/Glob, or `--permission-mode plan`) | `--permission-mode acceptEdits` (or `--dangerously-skip-permissions`, container only — see Safety) | `--resume <session_id>` | `--output-format json` → `.result`, `.session_id` |
| agy | **unknown: verify** headless/non-interactive flag, read-only mode, resume, model/effort selection, and how to get only the final answer | | | |

Model and effort mapping is per adapter (e.g. codex `-c model_reasoning_effort=`,
claude `--model`). If a target doesn't support a knob, the adapter prints a
warning and ignores it; it doesn't fail.

**agy is the main unknown.** Step one of development is a short spike to
document agy's headless interface, auth state (`~/.gemini`), and whether its
tool execution sandboxes itself. Under Rosetta (CASA image), check that it
doesn't hit the seccomp `EINVAL` problem that Codex does.

## Roles

Presets, so CLAUDE.md / AGENTS.md can say "use astra_seer" without spelling
out flags. Initial set (from the user's existing conventions):

- `astra_seer`: high-capability independent opinion (codex, top model, high effort, consult)
- `terra_worker`: well-specified implementation (codex, mid model, build; like sonnet)
- `luna_worker`: cheap exploration/mechanical work (codex, small model; like haiku)
- Add agy and claude roles once the agy spike is done.

A role only provides defaults. Explicit flags override it.

## Safety and correctness

- **Recursion guard.** Export `AGENT_BRIDGE_DEPTH` (incremented on each hop)
  and `AGENT_BRIDGE_CHAIN` (e.g. `claude>codex`). Refuse at depth > 2 by
  default (`BRIDGE_MAX_DEPTH`), and refuse a call back to any agent already
  in the chain unless `--allow-cycle` is passed. This prevents runaway
  claude→codex→claude loops.
- **Mode is enforced by the target's own controls**, not just by the prompt.
  consult must be read-only at the tool or sandbox level.
- **Rosetta/CASA image.** Codex's internal sandbox doesn't work there. The
  image's `codex` wrapper (`docker-sandbox/codex-wrapper`) already handles
  this by switching to danger-full-access with a warning. The bridge must not
  bypass the wrapper (call `codex` from PATH, not `/usr/local/bin/codex`).
  The bridge must also log in `transcript.log` that consult ran **without
  read-only enforcement** in that case, so the caller knows.
- **Dangerous flags** (`--dangerously-skip-permissions`, `--yolo`,
  `danger-full-access`) appear only in adapters, each with a comment stating
  they are acceptable only inside the container. When not in a container (no
  `/.dockerenv` and no `container` env var), the bridge refuses to use them.
- **Concurrency.** Per-target lock in `$BRIDGE_DIR/<target>/lock` (flock) so
  two parallel calls don't clobber `session_id` or the last-* files. Or: per-call
  run ids, with `--resume <run-id>`. Pick one; the simple lock is fine for v1.
- **Timeouts.** Default 30 min, kill the process group on expiry, exit 4.
- **Git.** Codex needs a git repo or `--skip-git-repo-check`. The bridge passes
  the flag and documents that build mode outside a repo cannot be undone with git.
- **Credentials.** Never echo tokens, and never put auth files or env dumps in
  the transcript.

## Caller integration

- agent-config `claude/CLAUDE.md` and `codex/AGENTS.md`: one short paragraph each on when
  to use which role, with the instruction "run in background; read stdout only".
- Optionally a Claude Code subagent (or skill) wrapping the bridge, so Claude
  delegates with `Agent(subagent_type=...)` instead of building Bash calls.
- Install location: `agent-config/bridge/`, linked onto `PATH` by
  `install.sh --with-bridge` (in the container, from the read-only
  `/opt/agent-config` mount), rather than copied into each project, so every
  project gets the same version. State stays per project in
  `<repo>/tmp/agent-bridge/`. (Decided 2026-12-02; supersedes "inside the image".)

## Acceptance tests (doctor.sh plus a small test script)

1. For each target: `consult` with "reply with the word PONG" → stdout is exactly that.
2. `consult` cannot create a file (except in the documented Rosetta case, where
   the bridge logs that read-only isn't enforced).
3. `build` creates a requested file in a scratch git repo.
4. `--resume` recalls a fact from the previous turn.
5. claude→codex→claude is refused without `--allow-cycle`; depth limit works.
6. Missing or not-logged-in target → exit 3 with a one-line fix hint.
7. `codex_bridge.sh consult` still works unchanged.
8. Run 1–4 in both the plain image and the CASA image.

## Open questions

- agy headless interface and auth (spike).
- Whether Codex/agy calling Claude should be allowed by default, since each
  call uses the user's Claude subscription.
- Single repo for the bridge, or vendored into docker-agents?
