---
name: design-system-init
description: >
  Bootstrap wizard that initializes a design-token layer in a fresh project: picks
  the token directory and naming convention, scaffolds starter token files
  (color/spacing/typography/radius/shadow), writes the canonical design-system doc
  and the agent-facing rules, installs the guardrails lint in advisory mode, and
  produces a placeholder-resolution map that turns this plugin's <PLACEHOLDERS> into
  concrete values for the project. Run this FIRST — before the rest of the
  design-system pipeline — when a project has no token layer yet. Use when the user
  says "set up a design system", "initialize design tokens", "bootstrap the token
  structure", or starts the design-system pipeline on a greenfield project.
metadata:
  version: 1.0.0
  tags: [design-system, design-tokens, bootstrap, scaffolding, init]
equipped_by: design-system-engineer
related_skills:
  - design-system-docs        # consumes the structure to write the canonical doc + rules
  - design-token-guardrails   # the lint this installs in advisory mode
  - figma-framer-sync         # next step: sync real values from the design source
  - design-token-audit        # next step once feature code exists
---

# design-system-init — Phase 0 bootstrap

## Why this skill exists

The other seven design-system skills assume a token layer **already exists**: a
directory of token files, named accessors (`<ColorTokens>`, `<SpacingTokens>`, …), a
namespace prefix (`<TOKEN_PREFIX>`), a canonical doc, and lint guardrails. On a
greenfield project none of that exists, so the `<PLACEHOLDERS>` those skills use have
nothing concrete to point at.

This skill does two things:

1. **Scaffolds** the token directory, starter token files, the canonical doc, the
   agent-facing rules, and the guardrails lint.
2. **Resolves the placeholders** — produces a *placeholder-resolution map* pinning
   each `<PLACEHOLDER>` to a concrete value for this project. After it runs, every
   other skill's examples read against the real structure.

Run it **once per project**, before `figma-framer-sync` / `design-token-audit`.

## What "gets placeholdered" is just your token structure

| Placeholder | Is | You choose |
|---|---|---|
| `<TOKEN_DIR>` | where token definitions live | a directory path |
| `<WIDGETS_DIR>` | where shared components live | a directory path |
| `<ColorTokens>` `<SpacingTokens>` `<TypeTokens>` `<RadiusTokens>` `<ShadowTokens>` | the token accessors | their names in your language |
| `<TOKEN_PREFIX>` | the design-token namespace | your prefix (e.g. `ds`, `app`) |
| `<LINT_CMD>` `<TEST_CMD>` | your tooling commands | from your stack |

This skill fills those in.

---

## Step 1 — Detect the stack and choose the structure

Infer the stack from the repo, then confirm with the user:

```bash
ls pubspec.yaml 2>/dev/null && echo "stack: Flutter"
ls package.json 2>/dev/null && echo "stack: JS/TS (check for react-native / next / vite)"
ls Package.swift 2>/dev/null && echo "stack: Swift"
```

Then settle these with the user (offer the defaults for the detected stack):

| Decision | Flutter default | Web (CSS/TS) default | Ask if unclear |
|---|---|---|---|
| `<TOKEN_DIR>` | `lib/core/theme` | `src/styles/tokens` | where tokens should live |
| `<WIDGETS_DIR>` | `lib/core/widgets` | `src/components` | where shared UI lives |
| Accessor style | classes `AppColors`/`AppSpacing` | CSS vars + `theme.colors` | naming convention |
| `<TOKEN_PREFIX>` | n/a (Dart) | `--ds-` | the namespace prefix |
| `<LINT_CMD>` | `flutter analyze` | `eslint .` | static-analysis command |
| `<TEST_CMD>` | `flutter test` | `vitest` / `jest` | test command |

Do **not** invent token *values* here — this step decides *structure and names only*.
Real values come later from `figma-framer-sync` or from the user.

---

## Step 2 — Write the placeholder-resolution map (the key artifact)

Create `.claude/design-system.map.md`. This is the single source that turns every
`<PLACEHOLDER>` in the other skills into a concrete value. Fill the right column from
Step 1:

```markdown
# Design-system placeholder map (resolved for this project)

| Placeholder        | Resolved value            |
|--------------------|---------------------------|
| <TOKEN_DIR>        | lib/core/theme            |
| <WIDGETS_DIR>      | lib/core/widgets          |
| <ColorTokens>      | AppColors                 |
| <SpacingTokens>    | AppSpacing                |
| <TypeTokens>       | AppTypography             |
| <RadiusTokens>     | AppRadii                  |
| <ShadowTokens>     | AppShadows                |
| <TOKEN_PREFIX>     | app                       |
| <LINT_CMD>         | flutter analyze           |
| <TEST_CMD>         | flutter test              |
```

When any other design-system skill shows a `<PLACEHOLDER>`, read its value from this
map. Keep the map in version control so every agent and teammate shares it.

---

## Step 3 — Scaffold the token files

Create one file per token family under `<TOKEN_DIR>`, seeded with a minimal scale
(empty-but-structured is fine — values get filled by `figma-framer-sync`). Mark
seeds clearly so no one mistakes them for design-approved values.

**Flutter starter** (`lib/core/theme/app_spacing.dart`):

```dart
// SEED scale — replace with values from the design source (figma-framer-sync).
class AppSpacing {
  AppSpacing._();
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
}

class AppRadii {
  AppRadii._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}
```

**Web starter** (`src/styles/tokens/spacing.css`):

```css
/* SEED scale — replace with values from the design source. */
:root {
  --app-s-1: 4px;
  --app-s-2: 8px;
  --app-s-3: 12px;
  --app-s-4: 16px;
  --app-s-5: 24px;
  --app-r-sm: 8px;
  --app-r-md: 12px;
  --app-r-lg: 16px;
}
```

Create the same shape for colors, typography, and shadows. Keep each family in its
own file (high cohesion, easy to lint).

---

## Step 4 — Write the canonical doc + agent rules → `design-system-docs`

Hand off to the **`design-system-docs`** skill to author:

- `docs/design-system.md` — the human source of truth (token-homes table seeded from
  Step 2, LOCKED-rule stubs ready to fill).
- `.claude/rules/design-system.md` — agent-facing do/don't, with the resolved
  accessor names from the map so agents reference real symbols.
- A three-line `CLAUDE.md` "Design System" pointer.

Seed at least the token-homes table and an empty `DOCUMENTED-EXCEPTIONS` section so
the structure is in place from day one.

---

## Step 5 — Install the guardrails lint (advisory) → `design-token-guardrails`

Hand off to **`design-token-guardrails`** to drop
`.claude/scripts/check-design-tokens.sh` into the project, with:

- the **allowlist** set to the files in `<TOKEN_DIR>` (token files may hold raw
  values; feature code may not),
- the rule regexes adapted to the stack (Flutter `Color(0x…)` vs web hex/`px`),
- **advisory mode** (`BLOCKING=false`) — never block a greenfield repo. Promote to
  blocking in CI later, once `design-token-audit` shows a clean baseline.

```bash
bash .claude/scripts/check-design-tokens.sh   # advisory: prints, exits 0
```

---

## Step 6 — What's next

The token layer now exists and the placeholders are resolved. Continue the pipeline:

1. **`figma-framer-sync`** — pull real token values from Figma/Framer into the seed
   files (replaces the SEED markers).
2. **`design-token-audit`** — once feature code exists, inventory any hardcoded
   values and classify them.
3. **`token-migration`** → **`ui-component-extraction`** → keep `design-system-docs`
   and `design-token-guardrails` in sync as the system grows.

## Done — report to the user

- ✅ Token directory `<TOKEN_DIR>` created with seed files (colors, spacing,
  typography, radii, shadows).
- ✅ `.claude/design-system.map.md` written — every placeholder resolved.
- ✅ `docs/design-system.md` + `.claude/rules/design-system.md` + CLAUDE.md pointer
  scaffolded.
- ✅ Guardrails lint installed in advisory mode.
- ▶️ Next: run `figma-framer-sync` to replace seed values with the real design source.
