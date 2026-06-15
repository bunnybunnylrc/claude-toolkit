---
name: design-token-guardrails
description: Use this skill when you need to prevent hardcoded color, typography, spacing, radius, or button values from re-entering feature code after a design-system migration. Runs ripgrep-based lint checks in advisory mode during cleanup, then promotes to blocking CI once the codebase is clean. Distinct from `design-token-audit` (one-shot inventory of what exists) — this skill is the continuous prevention layer. Equipped by the `design-system-engineer` agent.
metadata:
  version: 1.0.0
  tags: [design-system, design-tokens, lint, ci, guardrails]
---

# Design Token Guardrails

Prevents hardcoded values from silently re-entering feature code. Works alongside:
- `design-token-audit` — one-shot inventory of violations (run first)
- `token-migration` — the cleanup pass that fixes the violations
- `design-system-docs` — the canonical token reference

## Core concept: allowlist, not blocklist

Token files are legitimate homes for raw values. Everything else must reference tokens. The allowlist lives in `check-design-tokens.sh`; add files there, never carve exceptions into feature code.

**Allowlisted files (raw values permitted here):**
```
<TOKEN_DIR>/app_colors.dart
<TOKEN_DIR>/app_typography.dart
<TOKEN_DIR>/app_spacing.dart
<TOKEN_DIR>/app_theme.dart
<TOKEN_DIR>/oklch.dart
<WIDGETS_DIR>/app_button.dart   # AppButton implements the button contract
```

## Rules enforced

See [`references/rules.md`](references/rules.md) for regex, allowlist, and rationale per rule.

| # | What is flagged | Why |
|---|----------------|-----|
| R1 | `Color(0x…)` in feature code | Raw hex bypasses the color contract |
| R2 | `Colors.red/black/white/transparent` in feature code | Static Flutter colors skip semantic naming |
| R3 | `TextStyle(` outside `app_typography.dart` | Inline styles fragment the type scale |
| R4 | `BorderRadius.circular(N)` / `Radius.circular(N)` in feature code | Hard numbers diverge from `AppMetrics` |
| R5 | `ElevatedButton`/`OutlinedButton`/`TextButton` in feature code | `AppButton` owns the button contract |
| R6 | Repeated opacity literals (`.withOpacity(0.N)`) | Should be a named token constant |

## Running the checker

```bash
# Advisory — prints violations, always exits 0
bash .claude/scripts/check-design-tokens.sh

# Blocking — exits non-zero when violations found (use in CI)
BLOCKING=true bash .claude/scripts/check-design-tokens.sh
```

Copy the script from [`templates/check-design-tokens.sh`](templates/check-design-tokens.sh) into your project at `.claude/scripts/check-design-tokens.sh`.

## Wiring into CI

```yaml
# .github/workflows/design-tokens.yml
- name: Design token guardrails
  run: BLOCKING=true bash .claude/scripts/check-design-tokens.sh
```

## Wiring into pre-commit (optional)

```bash
# .git/hooks/pre-commit  (or via lefthook/husky)
bash .claude/scripts/check-design-tokens.sh   # advisory only — never block commits
```

Keep the pre-commit hook advisory. Only CI runs in blocking mode after the rollout completes.

## Rollout

Follow [`checklists/guardrails-rollout.md`](checklists/guardrails-rollout.md).

**Phase 1 (advisory):** Run the script in CI with `BLOCKING=false`. Collect the violation report without failing builds. Fix violations in a dedicated cleanup PR.

**Phase 2 (blocking):** After the cleanup PR merges and the violation count is zero, flip `BLOCKING=true` in CI. From this point, any PR that introduces a new violation will fail the check.

## Adding a new rule

1. Add the regex and allowlist to `check-design-tokens.sh` following the existing pattern.
2. Document the rule in `references/rules.md`.
3. Run in advisory mode for one sprint before promoting to blocking.

## Reading violation output

The script prints `file:line  matching text` for each hit, grouped by rule:

```
[R1] Raw Color(0x…) hex literal outside token files
  lib/features/entries/widgets/entry_card.dart:42  color: Color(0xFF1A1A1A),
  lib/features/home/home_screen.dart:117  backgroundColor: Color(0xFF2D2D2D),

[R3] Inline TextStyle( outside app_typography.dart
  lib/features/tags/tag_chip.dart:28  style: TextStyle(fontSize: 11, ...),
```

Each line is a single violation. Fix it, re-run, confirm the count drops. Never add a `// ignore` comment — if the usage is genuinely legitimate, add the file to the script's `ALLOWLIST` array and document why.

## Project-specific token contracts (Flutter/Dart reference)

This project's token layer lives in `<TOKEN_DIR>/`. Key contracts:

**Colors — three semantic roles, never interchangeable:**
- `<ColorTokens>.actionPrimary` (saveGreen) — primary save/confirm actions
- `<ColorTokens>.actionAccent` (accentGreen) — secondary accent, highlights
- `<ColorTokens>.actionMedia` (patina) — media-capture actions

**Typography — font by role:**
- Plus Jakarta Sans: display text, titles, CTAs
- Inter: all informational / body text
- Use `<TypeTokens>.<role>` — never construct a raw `TextStyle`.

**Spacing — two-tier horizontal margin:**
- `kPageHorizontalMargin` (24 px) — page text and headers
- `kCardHorizontalMargin` (18 px) — grouped card elements

R1 and R2 violations that reference any of the three action greens above should be checked carefully — using the wrong green for a given role is a semantic bug, not just a style issue.

## Interaction with sibling skills

| Skill | Role | When to use |
|-------|------|-------------|
| `design-token-audit` | One-shot snapshot — counts existing violations | Before the migration; to establish baseline |
| `token-migration` | Fixes violations in a phased cleanup pass | The cleanup PR (Phase 2 of rollout) |
| `design-system-docs` | Records locked invariants for future agents | After new token families land |
| **`design-token-guardrails`** | Continuous gate — prevents new violations | Always, once installed |

Run `design-token-audit` first to establish a baseline, then install these guardrails to hold that baseline.
