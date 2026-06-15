# PORTING

This plugin was extracted from a working setup and lightly genericized. Unlike the
`design-system` plugin (fully placeholdered), this one **keeps Linear** as the
assumed issue tracker, because the skills lean on Linear's concrete API/CLI calls —
abstracting them would gut the skills. Adapt as follows.

## Placeholders to fill in

| Placeholder | Meaning | Original |
|---|---|---|
| `<TEAM>` | Your issue-tracker team key (the prefix in `<TEAM>-123`) | a team key |
| `<REVIEWER>` | The human who signs off | a named reviewer |

## Assumed tools (kept verbatim, swap if different)

- **Issue tracker: Linear.** The skills reach Linear two ways: the bundled `linear`
  CLI (`linear_api.py`) for all issue **state**, and the Linear **MCP**
  (`mcp__linear-server__*`) **only** for embedded media (screenshots, attachments) —
  state is never mutated through the MCP. Both are configured by the `linear-setup`
  wizard. To use **Jira / GitHub Issues** instead, replace the CLI/MCP calls and
  label/status names with your tracker's equivalents. The *workflow*
  (triage → diagnose → fix test-first → review) is tracker-agnostic; only the API
  surface changes.
- **Test runner examples are illustrative.** `tdd-workflow` shows Jest-style
  examples — substitute your runner (pytest, go test, cargo test, vitest, …).

## Bundled dependencies (already included)

These are in this plugin, so the skills work out of the box:

- `architect` agent — required by `take-a-look`, `fix-issue`, `to-issues`.
- `linear` skill — the `linear_api.py` CLI every issue skill drives for issue state.
- `linear-setup` skill — one-time wizard that configures the CLI auth **and** the
  Linear MCP. Run it first (`/linear-setup`).
- `model-route` command — used by `fix-issue`.
- `to-prd` skill — referenced by `fix-issue`.

## Optional pieces NOT bundled (install separately if you use those paths)

The skills *mention* these, but they are not required for the core flow and were
left out by design:

- **`tdd-guide` agent** — `fix-issue` can dispatch a dedicated TDD implementer
  agent by this name. Without it, the bundled **`tdd-workflow` skill** still
  supplies the methodology; the implementer just runs in the main loop.
- **`triage` skill + triage label workflow** — `take-a-look` can apply a
  "ready-for-human" style label and slot issues into a triage state machine. If you
  don't have a `triage` skill, the diagnosis-and-comment behavior still works; only
  the labeling/state-machine step is skipped.

If you want these too, copy them from your source `~/.claude/` into this plugin's
`agents/` and `skills/` and re-run `/plugin marketplace update`.
