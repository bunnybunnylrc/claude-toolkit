# Type Scale Template

_Fill this in during the `typography-scale` skill run.  Save the completed
file to `.claude/plan/type-scale.md` in the repo for the handoff to
`token-migration`._

---

## Part 1 — Base role definitions

For each role, record confirmed values from **figma-framer-sync** or mark as
`[ESTIMATE]`.  Do not fill in `app_typography.dart` until at least one value
per role is confirmed.

| Role | Family | Weight | Size (px) | Line height | Letter spacing | Status |
|---|---|---|---|---|---|---|
| `roleDisplay` | Plus Jakarta Sans | w800 | | | — | [ ] confirmed |
| `roleHeading` | Plus Jakarta Sans | w700 | | | — | [ ] confirmed |
| `roleBody` | Inter | w400 | | | — | [ ] confirmed |
| `roleMeta` | Inter | w500 | | | — | [ ] confirmed |
| `roleEyebrow` | Inter | w600 | | uppercase, ~0.8px tracked | [ ] confirmed |

**Figma node(s) used for confirmation:**
_e.g. `node-id: 249-849`, screen: EntryList_

---

## Part 2 — Old-token → base-role migration map

One row per existing token.  For each row, record its current value so you can
detect whether collapsing it changes anything.

> Rule: if "Current value" differs from the base role's confirmed value, mark
> "Visual change?" = YES.  Those rows require a separate visual-change slice
> via `token-migration` — do not collapse in the additive pass.

| Old token name | Current value (size/weight/family) | Collapses into | Visual change? | Notes |
|---|---|---|---|---|
| `timestamp` | _fill in_ | `roleMeta` | ? | |
| `justNow` | _fill in_ | `roleMeta` | ? | |
| `linkDomain` | _fill in_ | `roleMeta` | ? | |
| `detailMetaLabel` | _fill in_ | `roleMeta` | ? | |
| `cardCaption` | _fill in_ | `roleHeading` | ? | |
| `entryBodyDetail` | _fill in_ | `roleDisplay` | ? | |
| `captionMediaDetail` | _fill in_ | `roleDisplay` | ? | |
| `cardBodyPreview` | _fill in_ | `roleBody` | ? | |
| `bodyInput` | _fill in_ | `roleBody` | ? | |
| `overline` | _fill in_ | `roleEyebrow` | ? | |
| `tagDisplay` | _fill in_ | `roleEyebrow` | ? | |
| `tagEdit` | _fill in_ | `roleEyebrow` | ? | |
| _(add rows from design-token-audit inventory)_ | | | | |

---

## Part 3 — Component field→role assignments

One block per component.  Fill in after Part 2 is approved.

```
Component: _______________
  field: _______________  → role: ___________
  field: _______________  → role: ___________
  field: _______________  → role: ___________
```

```
Component: _______________
  field: _______________  → role: ___________
  field: _______________  → role: ___________
```

_(copy block as needed)_

---

## Part 4 — Handoff notes for token-migration

List every row from Part 2 where "Visual change? = YES".  These are the tokens
that require screenshot-diff review before migration.

| Token | Old value | New value (base role) | Screen(s) to diff |
|---|---|---|---|
| | | | |

Attach or link before/after screenshots here once captured.

---

## Approval

- [ ] Part 1 values confirmed via Figma (no ESTIMATEs remain)
- [ ] Part 2 map reviewed — all YES rows listed in Part 4
- [ ] Part 3 assignments reviewed by implementer
- [ ] Handed off to `token-migration` for visual-change rows
- [ ] Handed off to `design-system-docs` to record final scale
