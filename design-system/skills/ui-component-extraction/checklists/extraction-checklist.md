# Extraction Checklist

Run this before opening a PR for any widget or metric-class extraction.

---

## Before Writing Code

- [ ] Component spec (`templates/component-spec.md`) is complete and reviewed.
- [ ] Identified ≥ 2 independent call sites — not a single site, not a loop.
- [ ] `token-migration` has run on all target call sites — no raw literals at those sites.
- [ ] `git status` / `git diff` checked — no other agent's in-flight changes overlap with target files.

---

## Metric Class (if extracting one)

- [ ] Class is in `<TOKEN_DIR>/app_spacing.dart`, below existing metric classes.
- [ ] Constructor is private: `ClassName._();`
- [ ] Every constant is `static const`.
- [ ] Every constant maps to an `<SpacingTokens>`, `<RadiusTokens>`, `<ColorTokens>`, or `<ShadowTokens>` token, or documents its design-file source in a comment.
- [ ] No "dumping ground" constants — every value belongs to this component's geometry, not to some other unrelated use.
- [ ] Class name follows `App[Noun]Metrics` convention (e.g. `AppFeedCardMetrics`, `EntryCardMetrics`).

---

## Widget (if extracting one)

- [ ] Widget lives in `<WIDGETS_DIR>/[name].dart`.
- [ ] Widget is `StatelessWidget` unless it genuinely needs local state (if stateful, explain why in a comment).
- [ ] Widget uses `AppFeedCardMetrics` (or its own metric class) — zero raw numeric literals in the widget's `build` method.
- [ ] API surface is minimal: only parameters actually needed by the call sites.
- [ ] No more than 3 boolean parameters — if more are needed, use named variants instead.
- [ ] Named variants (if any) use factory constructors, not a single constructor with an `isX` flag.
- [ ] `const` constructor is present and used where possible.
- [ ] Dartdoc comment on the class explains what chrome it owns and which metric class governs it.

---

## Call Sites

- [ ] Every identified call site has been updated to use the new widget / metric class.
- [ ] No call site still contains the extracted chrome inline.
- [ ] Each call site passes only content (body, header, callbacks) — not geometry.
- [ ] Diff is readable: old chrome removed, new widget added, body content unchanged.

---

## Appearance Verification

- [ ] App builds without warnings: `<LINT_CMD>`
- [ ] Pixel-level check: scrolled through affected screens on a simulator — nothing shifted.
- [ ] If any screen has golden tests, they pass (or are intentionally updated with visual rationale).

---

## Post-Extraction

- [ ] `design-token-audit` has been run — no raw literals in the new widget file.
- [ ] `design-system-docs` updated with the new component's name, variants, metric class, and location.
- [ ] PR description names the call sites replaced and confirms no superficially-similar-but-different components were merged.
