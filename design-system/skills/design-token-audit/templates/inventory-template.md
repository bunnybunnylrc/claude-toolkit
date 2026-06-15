# Token Audit Inventory

**Audit date**: <!-- YYYY-MM-DD -->
**Auditor**: <!-- agent session or engineer name -->
**Scope**: <!-- full tree / feature path / PR #NNN -->
**Branch**: <!-- git branch -->

---

## Legend

| Bucket | Meaning |
|---|---|
| REPLACE | Byte-identical to an existing token. Swap with no visual change. |
| METRIC | Exact component-specific value, not on global scale. Name in a `*Metrics` class. |
| EXCEPTION | Intentional deviation. Keep literal; add `// --<TOKEN_PREFIX>-exception: <reason>` doc comment. |
| DEFER | Needs design review. Do not migrate until signed off. File a ticket. |

---

## Summary counts

| Bucket | Count |
|---|---|
| REPLACE | 0 |
| METRIC | 0 |
| EXCEPTION | 0 |
| DEFER | 0 |
| **Total** | **0** |

---

<!-- Copy the surface block below for each screen or component group. -->

## Surface: <!-- e.g., Feed Cards, Settings Screen, Entry Detail -->

| file:line | observed value | bucket | proposed token / action |
|---|---|---|---|
| <!-- lib/features/feed/text_card.dart:42 --> | <!-- Color(0x0D000000) --> | <!-- REPLACE --> | <!-- <ColorTokens>.shadowSubtle --> |

---

## Surface: <!-- next surface -->

| file:line | observed value | bucket | proposed token / action |
|---|---|---|---|
| | | | |

---

## Deferred items (requires design sign-off)

List DEFER rows here with the ticket that tracks them.

| file:line | observed value | reason for deferral | ticket |
|---|---|---|---|
| | | | |

---

## Hand-off notes

**To `token-migration`**: all REPLACE rows above are safe to migrate — no visual delta expected. Start with color and shadow REPLACE rows (highest confidence), then spacing, then radii.

**To `typography-scale`**: typography REPLACE and METRIC rows require the type scale to be locked first. Do not migrate font sizes until `typography-scale` has produced the canonical hierarchy.

**To `ui-component-extraction`**: METRIC rows with component-specific geometry (border widths, link preview paddings, icon gaps) belong in a `*Metrics` class. See `EntryCardMetrics` and `AppFeedCardMetrics` in `<TOKEN_DIR>/app_spacing.dart` for the established pattern.

**To `design-token-guardrails`**: EXCEPTION rows that are intentional deviations must be documented with a `// --<TOKEN_PREFIX>-exception: <reason>` comment before the guardrails lint is enabled, or they will flag as violations.
