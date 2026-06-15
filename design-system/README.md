# design-system (Claude Code plugin)

A `design-system-engineer` agent plus 7 skills that turn hardcoded UI values into a
small, enforced token vocabulary — and migrate feature code onto it **without
changing how the product looks**, unless a visual change is explicitly requested.

## The pipeline

| Phase | Skill | Does |
|---|---|---|
| Bootstrap | `design-system-init` | **Greenfield only.** Scaffold the token dir + starter files + doc + rules + guardrails, and resolve the `<PLACEHOLDERS>` to concrete project values. Skip if a token layer exists. |
| Source sync | `figma-framer-sync` | Pull exact token values from Figma/Framer and reconcile against code. |
| Inventory | `design-token-audit` | Scan + classify every hardcoded color/spacing/radius/shadow/type/button value. |
| Type design | `typography-scale` | Flatten per-use-case text tokens into a base hierarchy + component mapping. |
| Replace | `token-migration` | Phased, zero-visual-first replacement of literals with tokens. |
| Reuse | `ui-component-extraction` | Promote repeated containers/rows/cards into reusable widgets + metric classes. |
| Protect | `design-token-guardrails` | Lint/CI checks that block raw values from re-entering feature code. |
| Govern | `design-system-docs` | Maintain the canonical design-system doc + agent-facing rules. |

## Two modes

- **Audit** — dispatch the agent with `model: opus`. It reads, inventories, and
  plans. No edits.
- **Migration** — default `sonnet`. Executes an approved plan.

## Before you use it

These skills were genericized from a Flutter codebase. The examples are still
written in Dart/Flutter, but every project-specific identifier is now a
`<PLACEHOLDER>`. **Read [`STACK-ADAPTER.md`](STACK-ADAPTER.md)** to map the
placeholders to your stack (Flutter, React + CSS, React Native, SwiftUI, …).

**On a greenfield project, run `design-system-init` first.** It scaffolds the token
layer and writes `.claude/design-system.map.md` resolving every placeholder to a
concrete value — so the rest of the pipeline reads against a real structure instead
of placeholders you'd otherwise hand-map.
