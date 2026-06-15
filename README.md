# claude-toolkit

A Claude Code **plugin marketplace** containing two installable plugins:

| Plugin | What it is | Contents |
|---|---|---|
| **design-system** | Design-system token engineering | 1 agent + 8 skills |
| **linear-dev-workflow** | Issue-driven development workflow (Linear) | 1 agent + 7 skills + 1 command |

Both plugins have been **genericized** — project-specific identifiers were replaced
with `<PLACEHOLDERS>` so they work on any stack. Each plugin ships an adaptation
guide (`design-system/STACK-ADAPTER.md`, `linear-dev-workflow/PORTING.md`) explaining what
to fill in.

---

## Install

### From a local clone

```text
/plugin marketplace add /absolute/path/to/claude-toolkit
/plugin install design-system@claude-toolkit
/plugin install linear-dev-workflow@claude-toolkit
```

### From git (after you push this repo)

```text
/plugin marketplace add <github-owner>/<repo-name>
/plugin install design-system@claude-toolkit
/plugin install linear-dev-workflow@claude-toolkit
```

Install only the plugin you want — they are independent.

---

## Setup & initialize

After installing a plugin, run its **one-time setup** before first use.

### design-system — initialize the token layer

If your project has **no design-token layer yet**, bootstrap one:

```text
/design-system-init
```

This scaffolds the token directory, starter token files, the canonical doc, the
agent rules, and an advisory guardrails lint — and writes
`.claude/design-system.map.md`, which resolves every `<PLACEHOLDER>` to a concrete
value for your project. After it runs, the rest of the pipeline
(`figma-framer-sync` → `design-token-audit` → …) works against your real structure.

If a token layer **already exists**, skip init and use
[`design-system/STACK-ADAPTER.md`](design-system/STACK-ADAPTER.md) to map the
placeholders by hand.

### linear-dev-workflow — connect Linear

Run the wizard once per machine to wire up Linear:

```text
/linear-setup
```

It walks you through:

1. creating a Linear **personal API key** and storing it in
   `~/.claude/settings.json` (never in the repo),
2. installing the **`linear` CLI** where the skills expect it,
3. adding + authenticating the **Linear MCP** (`linear-server`) for embedded media,
4. discovering your **team key** (the `<TEAM>` prefix used as `<TEAM>-123`).

Then use the loop:

```text
/take-a-look <TEAM>-123     # triage + diagnose, no commitment to ship
/fix-issue   <TEAM>-123     # implement test-first → "In Review"
```

To target **Jira / GitHub Issues** instead of Linear, see
[`linear-dev-workflow/PORTING.md`](linear-dev-workflow/PORTING.md).

---

## What's inside

### design-system

A `design-system-engineer` agent that orchestrates 8 skills as a pipeline:

`design-system-init` (greenfield bootstrap) → `figma-framer-sync` →
`design-token-audit` → `typography-scale` → `token-migration` →
`ui-component-extraction` → `design-token-guardrails` → `design-system-docs`

→ See [`design-system/README.md`](design-system/README.md) and
[`design-system/STACK-ADAPTER.md`](design-system/STACK-ADAPTER.md).

### linear-dev-workflow

An `architect` agent plus the issue-driven loop:

- `linear-setup` — **one-time wizard** to connect Linear (CLI + MCP); run first
- `linear` — the `linear_api.py` CLI the issue skills drive
- `tdd-workflow` — test-first methodology, 80%+ coverage
- `take-a-look` — triage an issue without committing to a fix
- `fix-issue` — fix an issue end-to-end (TDD implementer, model routing)
- `to-prd` — turn context into a PRD
- `to-issues` — break a plan into tracer-bullet issues
- `model-route` (command) — pick the right model per subtask

→ See [`linear-dev-workflow/README.md`](linear-dev-workflow/README.md) and
[`linear-dev-workflow/PORTING.md`](linear-dev-workflow/PORTING.md).

---

## Updating

After editing any skill/agent, bump the `version` in the relevant
`*/.claude-plugin/plugin.json`, then recipients re-run
`/plugin marketplace update claude-toolkit`.

## License

MIT — see [`LICENSE`](LICENSE). Change it before public release if you prefer
another license.
