# STACK-ADAPTER

These skills were extracted from a Flutter codebase and then genericized. Every
project-specific identifier was replaced with a `<PLACEHOLDER>`. The prose and code
examples are still **illustrated in Dart/Flutter** — treat them as illustrative and
map the concepts to your stack using the tables below.

> **Shortcut:** on a greenfield project, run the **`design-system-init`** skill
> instead of hand-mapping. It chooses the structure with you, scaffolds it, and
> writes `.claude/design-system.map.md` — a resolved table of every placeholder
> below. The other skills then read concrete values from that map.

## Placeholder legend

| Placeholder | Meaning | Original (Flutter) |
|---|---|---|
| `<TOKEN_DIR>` | Directory holding your design-token definitions | `lib/core/theme` |
| `<WIDGETS_DIR>` | Directory holding shared UI components | `lib/core/widgets` |
| `<ColorTokens>` | Your color-token accessor | `AppColors` |
| `<SpacingTokens>` | Your spacing-token accessor | `AppSpacing` |
| `<TypeTokens>` | Your typography-token accessor | `AppTypography` |
| `<RadiusTokens>` | Your radius-token accessor | `AppRadii` |
| `<ShadowTokens>` | Your shadow-token accessor | `AppShadows` |
| `<TOKEN_PREFIX>` | Your design-token namespace prefix (CSS-var style) | `pz` (`--pz-*`) |
| `<FIGMA_MCP_HOST>` | host:port of your Figma MCP server | `localhost:3845` |
| `<LINT_CMD>` | Your lint / static-analysis command | `flutter analyze` |
| `<TEST_CMD>` | Your test command | `flutter test` |
| `<REVIEWER>` | The human who signs off visual changes | a named reviewer |
| `<PROJECT>` / `<project>` | Your project / design-system name | a product name |
| `<ISSUE_TRACKER>` | Your issue tracker | Linear |
| `<triage-label>` | Your "needs human review" label | a triage label |

## Per-stack mapping

| Placeholder | Flutter | React + CSS vars | React Native | SwiftUI |
|---|---|---|---|---|
| `<TOKEN_DIR>` | `lib/core/theme/` | `src/styles/tokens/` | `src/theme/` | `Sources/DesignSystem/` |
| `<ColorTokens>` | `AppColors` | `--color-*` vars / `theme.colors` | `theme.colors` | `Color` extension |
| `<SpacingTokens>` | `AppSpacing` | `--space-*` / `theme.space` | `theme.spacing` | `Spacing` enum |
| `<TypeTokens>` | `AppTypography` | `--font-*` / `theme.text` | `theme.typography` | `Font` extension |
| `<LINT_CMD>` | `flutter analyze` | `eslint .` | `eslint .` | `swiftlint` |
| `<TEST_CMD>` | `flutter test` | `jest` / `vitest` | `jest` | `swift test` |

## What does NOT change across stacks

The doctrine is stack-agnostic — keep it verbatim:

- **Classify before you replace**: every value is `replace` / `metric` / `exception` / `defer`.
- **Separate the mechanical pass from the design pass**: byte-identical swaps first
  (provable, no screenshots), value-changing swaps later (screenshotted).
- **Tokens have altitude**: primitive → semantic role → component metric.
- **Encode invariants** (e.g. outer radius > inner radius) in docs + guardrails.
- **Phase for independent shipping**; **fan out only on disjoint files**.

## Adapting the guardrails lint

`design-token-guardrails/templates/check-design-tokens.sh` greps for Flutter
constructs (`Color(0x…)`, `TextStyle(`, `BorderRadius.circular(N)`, stock buttons).
Replace those regexes with your stack's raw-value patterns — e.g. for web:
hex literals `#[0-9a-fA-F]{3,8}`, raw `px`/`rem` values, inline `style=` color/size,
`font-size:` outside token files. Keep the allowlist model (token files may hold raw
values; feature code may not).
