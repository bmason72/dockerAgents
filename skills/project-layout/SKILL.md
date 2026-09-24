---
name: project-layout
description: bmason's portable project-organization conventions (directory skeleton, what goes where, doc/plan/worklog files, agent-facing files, naming). Use when starting a new project, scaffolding a repo, deciding where a file belongs, or reorganizing/cleaning up an existing project's files and docs.
---

# Project layout conventions

Principles: every file has one obvious home; agents can resume work from the repo
alone (no chat history, no /tmp); inputs, products, and scratch never mix; large or
regenerable data stays out of git.

## Skeleton (placeholders in <angle brackets>; create dirs only when needed)

```
<project>/
├── CLAUDE.md            # agent entry point (authoritative instructions)
├── AGENTS.md            # one line: "Refer to CLAUDE.md and use that as your AGENTS.md"
├── README.md            # human entry point
├── notes.txt            # bmason's running design notes
├── <package>/           # source code (snake_case), one dir per package
│   └── data/            # small, versioned data the code ships with (+ an index/registry file)
├── tests/               # test_<feature>.py
├── references/          # inputs & context: others' papers (.pdf + .txt), third-party code, raw data
│   └── <source>/
├── paper/  or memo/     # the project's own written product (LaTeX etc.)
├── skills/<name>/SKILL.md  # reusable skills that grew out of the project
├── docs/
│   ├── INDEX.md  GLOSSARY.md  ACTION_ITEMS.md
│   ├── plans/  worklog/  architecture/  ops/  postmortems/  features/
│   ├── figures/  archive/  _needs-triage/
├── tmp/                 # agent scratch (gitignored)
└── junk/                # human scratch (gitignored)
```

## What belongs where (one rule each)

- `CLAUDE.md` — task statement, key concepts, repo map, environment, deliverables, gotchas; opens with a dated freshness note naming which docs override it. Not status or logs.
- `AGENTS.md` — only the pointer to `CLAUDE.md`; never duplicate content.
- `README.md` — "start here" pointers, layout table, environment, commands. No design history.
- `notes.txt` — bmason's own intent and design notes; agents read it, don't edit it.
- `<package>/` — importable code only; no outputs, no scratch.
- `<package>/data/` — small tracked data the code depends on; generated bulk data goes elsewhere.
- `tests/` — stdlib `unittest`, run from repo root (`python -m unittest discover -s tests -t .`); keep fast tests free of heavy external deps.
- `references/` — anything we consume rather than produce; treat as read-only. Keep `.txt` next to each `.pdf` so agents read text, not PDFs.
- `paper/` or `memo/` — what we produce for readers; must build cleanly. Build droppings (`.aux`, `.log`) are gitignored.
- `skills/` — skills extracted from the project so they can be installed elsewhere.
- `tmp/` — agent scratch and subagent specs-in-progress; disposable. Durable specs go in `docs/`.
- `junk/` — bmason's parking lot; agents don't write or clean here.

### docs/ (not every project needs every subdir — create on first use)

- `INDEX.md` — list of every doc with a one-line purpose; update when adding/retiring a doc.
- `GLOSSARY.md` — one-line term definitions, each pointing to the doc that defines it in depth.
- `ACTION_ITEMS.md` — the single queue of things needing bmason (decision/review/launch); dated rows `A<n>`, moved to Resolved as `R<n>` with the decision.
- `plans/` — `PLAN.md` (status, decisions, gotchas, per-task recommended model + effort), `PLAN-session-log.md` (dated session deltas, decisions `D<n>`), `NEXT_AGENT.md` (hand-off: read order, blockers, resume point), `<feature>-plan.md`, `<feature>-spec.md`.
- `worklog/<feature>.md` — rolling status of in-flight work: a "Current status" block rewritten each session, then a newest-first dated log; every "done" cites evidence (job ID, path, report).
- `architecture/` — how the system works and why (design, algorithms); stable, not status.
- `ops/` — runbooks: environment setup, how to run jobs, storage/quota gotchas.
- `features/` — specs for discrete features not yet folded into a plan.
- `postmortems/YYYY-MM-DD-<incident>.md` — what broke, why, what changed.
- `figures/` — images referenced by docs.
- `archive/` — retired docs, mirroring the live subdir layout; never deleted.
- `_needs-triage/` — inbox for docs whose home is unclear; sort periodically.
- Each docs subdir gets a short `README.md` stating what belongs there.

## Naming

- UPPERCASE.md for fixed-role entry/authority docs (CLAUDE, AGENTS, README, INDEX, GLOSSARY, ACTION_ITEMS, PLAN, NEXT_AGENT); lowercase-kebab.md for everything else.
- Dates are ISO `YYYY-MM-DD` in filenames and log headings.
- Python modules/data files snake_case; tests `test_<feature>.py`.
- When splitting a doc, add frontmatter `split_from: <path> (lines X-Y at <commit>)`.
- Commits: `feat:` / `fix:` / `docs:` prefixes, at milestones, only when asked or queued in the plan.

## Data and git hygiene

- Track small results (CSVs, summary tables); gitignore regenerable/large outputs, tool droppings, `tmp/`, `junk/`, `.claude/settings.local.json`.
- **HPC work (e.g. TACC):** keep big data out of the repo and `$HOME` via env vars, e.g. `<PROJECT>_DATA_BASE` on a persistent filesystem (`$WORK`) and `<PROJECT>_SCRATCH` on a purged one (`$SCRATCH`); document them in `docs/ops/`.

## Scaffolding a new project

1. Create `CLAUDE.md` (task, concepts, repo map, environment, deliverables), the one-line `AGENTS.md`, `README.md`, `.gitignore`, `tests/`, `tmp/`, `junk/`.
2. Create `docs/INDEX.md`, `docs/plans/PLAN.md`, `docs/plans/NEXT_AGENT.md`, `docs/ACTION_ITEMS.md`; add other docs subdirs on first use.
3. Put inputs in `references/`, code in `<package>/`; `git init` and make a first commit only if bmason asks.

## Adapting an existing project

1. Survey first; map each existing dir/file to its home above and list mismatches.
2. Propose the moves/renames as a table (old → new, reason) and **do not move, rename, or delete anything until bmason approves**. Prefer `git mv` so history follows.
3. Additive steps (new `INDEX.md`, subdir `README.md`s, `.gitignore` entries) may be proposed alongside; still confirm before writing.
4. After moves, fix references in `CLAUDE.md`, `README.md`, `docs/INDEX.md`, and code paths.
