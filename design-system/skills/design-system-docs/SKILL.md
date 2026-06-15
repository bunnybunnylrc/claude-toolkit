---
name: design-system-docs
description: >
  Use this skill when you need to author or update the canonical design-system
  reference doc (docs/design-system.md) and the agent-facing rules
  (.claude/rules/design-system.md, CLAUDE.md "Design System" section) so that
  every future agent builds on-system by default. Invoke it after a new token
  family lands, after a LOCKED invariant changes, or whenever a sibling skill
  (figma-framer-sync, typography-scale, token-migration, ui-component-extraction,
  design-token-guardrails) produces output that must be permanently recorded.
metadata:
  version: 1.0.0
  tags: [design-system, documentation, rules, governance]
---

# design-system-docs

## Role in the pipeline

This is the **GOVERN** step — it records decisions that all subsequent agents
must honour.

```
figma-framer-sync        → token values extracted from Framer/Figma
typography-scale         → type-scale decisions finalized
token-migration          → codebase migrated to new tokens
ui-component-extraction  → shared widgets extracted to <WIDGETS_DIR>/
design-token-guardrails  → lint rules and CI checks authored
                    ↓
           design-system-docs   ← YOU ARE HERE
                    ↓
       every future agent reads docs/design-system.md
       and .claude/rules/design-system.md
```

## Complementary skill — NOT a duplicate

`everything-claude-code:design-system` **generates, audits, and scores** a
design system. This skill does none of that. It **maintains canonical
doctrine** — a writing and governance task. When `everything-claude-code:design-system`
produces output, this skill records that output permanently so every future
session inherits it.

---

## What this skill does

1. **Maintains `docs/design-system.md`** — human-readable single source of
   truth: what tokens exist, what they are for, what rules are non-negotiable.
2. **Maintains `.claude/rules/design-system.md`** — agent-facing imperative
   do/don't instructions. Agents read rules; developers read docs. Keep in sync.
3. **Updates `CLAUDE.md` "Design System" section** — three-line pointer so
   fresh sessions orient without reading the full doc.
4. **Authors ADRs** for significant token decisions so rationale survives
   across sessions.

---

## What a strong canonical doc contains

**Token-homes table** — every domain maps to exactly one file. Ambiguity
causes agents to invent constants instead of reusing existing ones.

| Domain | File |
|---|---|
| Spacing, radii, shadows, dialog metrics, margins | `<TOKEN_DIR>/app_spacing.dart` |
| Color primitives, semantic roles, opacity | `<TOKEN_DIR>/app_colors.dart` |
| Text styles, weight ladder, flat base roles | `<TOKEN_DIR>/app_typography.dart` |
| Standard action button | `<WIDGETS_DIR>/app_button.dart` |

**LOCKED rules with rationale** — immutable invariants agents must not
silently violate. Current LOCKED rules:
- **Two-tier horizontal margin** — `kPageHorizontalMargin` (24 px) for page
  text/headers; `kCardHorizontalMargin` (18 px) for grouped cards.
- **Green-by-role** — `actionPrimary` / `actionAccent` / `actionMedia` are
  never interchangeable.
- **Font-by-role** — Plus Jakarta Sans for display/titles/CTAs; Inter for all
  informational text.
- **Outer radius > inner radius** — feed cards: 12 px outer
  (`AppFeedCardMetrics.radius`), 8 px inner (`AppFeedCardMetrics.mediaRadius`).

**Per-domain token tables** — each domain (spacing, radii, shadows, colors,
opacity, typography) gets a complete table: token name, value, Framer alias,
intended use.

**How to add a screen / dialog / button** — step-by-step imperative checklist.
Example for dialogs: centered-card pattern, `AppDialog.cardRadius` (16 px),
`AppDialog.scrim`, title → `dialogTitle`, copy → `dialogSubtitle`,
inset → `AppDialog.insetHorizontal`, CTA → `AppButton(intent: .primary)`.

**DOCUMENTED-EXCEPTIONS** — every intentional deviation from a LOCKED rule
named here (not hidden in a widget). Format: exception name, rule violated,
exact value, structural reason it cannot be tokenized away. Example: the
Home/QC 36 px tagline padding violates the two-tier margin rule because the
S1→S2 morph crossfade ties text and container to that exact dimension.

---

## LOCKED-rule pattern

Five parts — omit any one and agents will misread it. Full worked examples in
`references/locked-rules-pattern.md`.

```
### RULE — <Name> (LOCKED)

<One declarative sentence stating the invariant.>

| Surface / use case | Value | Dart constant |
|---|---|---|

**Rationale:** <What degrades or breaks if violated. Be specific.>

**Exception — <name>:** <Exact deviation + structural reason it cannot be
tokenized away.> Do not tokenize these away.
```

If no exception exists yet: "No current exceptions. Add to DOCUMENTED-EXCEPTIONS
before writing code."

---

## Writing agent-facing RULES vs human-facing DOCS

| Concern | DOCS (`docs/design-system.md`) | RULES (`.claude/rules/design-system.md`) |
|---|---|---|
| Audience | Developers, designers | Agents, Claude sessions |
| Voice | Explains vocabulary, context, rationale | Imperative: do / don't |
| Depth | Full tables, examples | Concise — one rule per paragraph |

`CLAUDE.md` "Design System" section: three lines max. States the three
headline rules; links to the full doc. **Principle: rules say WHAT, skills say HOW.**

---

## Keeping docs in sync with code

**Update the doc and rules in the same PR as the code change.** No grace
period. Stale design docs are worse than none — agents will deliberately
violate the correct behavior because the doc told them to.

Update when:
- A token constant is added, renamed, or removed in `<TOKEN_DIR>/`.
- A LOCKED invariant is confirmed, loosened, or tightened.
- A component contract changes (new `AppButton` intent, new dialog metric).
- A DOCUMENTED-EXCEPTION is added, removed, or changed.
- A sibling skill lands output that modifies the token set.

---

## Lightweight ADRs

Create `docs/adr/NNNN-<slug>.md` when a decision involves a trade-off future
contributors will question. Minimal structure: **Context** (what prompted it,
alternatives) / **Decision** (exact tokens/rules) / **Consequences** (easier,
harder, future work). Good candidates: flat typography base-role layer,
`AppFeedCardMetrics` unification, naming the 36 px crossfade exception.

---

## Equipped by

The `design-system-engineer` agent invokes this skill as its final step after
implementing a token change. It runs doc-update and rule-update tasks then
commits both alongside the code.

---

## Supporting files

| File | Purpose |
|---|---|
| `templates/design-system-doc-template.md` | Fill-in skeleton for `docs/design-system.md` |
| `templates/agent-rules-template.md` | CLAUDE.md pointer + `.claude/rules/design-system.md` skeleton |
| `references/locked-rules-pattern.md` | How to author a LOCKED rule, four worked examples |
| `checklists/docs-checklist.md` | 15-section pre-PR checklist: "is the doc in sync?" |
