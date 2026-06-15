---
name: linear-setup
description: >
  Interactive wizard that connects this machine to Linear so the linear-dev-workflow
  skills (fix-issue, take-a-look, to-prd, to-issues) work. Walks the user through
  creating a Linear personal API key, storing it safely in ~/.claude/settings.json,
  installing the linear CLI to the path the skills expect, adding and authenticating
  the Linear MCP server (linear-server) for embedded media, verifying connectivity,
  discovering the team key (the <TEAM> placeholder), and checking the workflow
  states/labels the skills rely on. Use when the user says "set up Linear",
  "configure the Linear API", "connect Linear", or runs the linear-dev-workflow skills for
  the first time and auth is missing.
metadata:
  version: 1.0.0
  tags: [linear, setup, wizard, onboarding, linear-dev-workflow]
related_skills:
  - linear        # the CLI this wizard configures auth for
  - fix-issue
  - take-a-look
  - to-prd
  - to-issues
---

# linear-setup — Linear API setup wizard

Run this once per machine before using `fix-issue`, `take-a-look`, `to-prd`, or
`to-issues`. Those skills drive Linear **two ways**:

- the **`linear` CLI** (`linear_api.py`) for all issue **state** — reading
  issues/comments, posting comments, status, labels. It reads a personal API key
  from the `env` block of `~/.claude/settings.json`.
- the **Linear MCP** (`mcp__linear-server__*`) **only** for content the CLI can't
  reach — embedded screenshots/images (`extract_images`) and attachments
  (`get_attachment`). **Issue state is never mutated through the MCP.**

This wizard sets up both (Part A = CLI, Part B = MCP).

Go through the steps **in order**, pausing for the user where indicated. Don't
batch them — each step verifies before moving on.

---

## Part A — `linear` CLI (issue state)

## Step 0 — Preconditions

```bash
command -v python3 >/dev/null && echo "python3 ok" || echo "python3 MISSING — install it first"
```

Ensure the `linear` CLI is reachable at the path the other skills hardcode. If this
plugin is installed, copy the bundled copy into place:

```bash
TARGET="$HOME/.claude/skills/linear/scripts/linear_api.py"
if [ ! -f "$TARGET" ]; then
  mkdir -p "$(dirname "$TARGET")"
  cp "${CLAUDE_PLUGIN_ROOT}/skills/linear/scripts/linear_api.py" "$TARGET" \
    && echo "Installed linear CLI → $TARGET" \
    || echo "Could not auto-copy — install the 'linear' skill manually."
fi
```

`fix-issue` / `take-a-look` locate it with
`find ~/.claude/skills/linear/scripts/linear_api.py` — so it must live there even
when this plugin is installed elsewhere.

---

## Step 1 — Create a Linear personal API key

Ask the user to do this (you can't do it for them):

1. Open **Linear → Settings → Security & access → Personal API keys**
   (direct: <https://linear.app/settings/account/security>).
2. Click **New API key**, label it e.g. `claude-code`, create it.
3. Copy the key — it looks like `lin_api_XXXXXXXX…`. It is shown **once**.

> Personal API keys use the `Authorization: <key>` header with **no** `Bearer`
> prefix. That's expected.

Pause and ask the user to paste the key into the chat.

---

## Step 2 — Store the key safely in settings.json

The key is a **secret**. It belongs ONLY in `~/.claude/settings.json` (a
user-level, untracked file) under the `env` block. **Never** write it into this
repo, a skill file, a commit, or anywhere version-controlled.

Merge it without clobbering existing settings. Replace `PASTE_KEY_HERE` with the
key the user gave you:

```bash
LINEAR_KEY="PASTE_KEY_HERE" python3 - <<'PY'
import json, os
p = os.path.expanduser("~/.claude/settings.json")
key = os.environ["LINEAR_KEY"].strip()
data = {}
if os.path.exists(p):
    with open(p) as f:
        data = json.load(f)
data.setdefault("env", {})["LINEAR_API_KEY"] = key
with open(p, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
print("Wrote LINEAR_API_KEY into", p, "(env block)")
PY
```

Passing the key via an inline env var (not as an argv) keeps it out of the process
list. The settings change takes effect in a **new** Claude Code session (the `env`
block is injected at startup) — but the wizard can verify immediately by exporting
it for the current shell:

```bash
export LINEAR_API_KEY="PASTE_KEY_HERE"
```

---

## Step 3 — Verify connectivity

```bash
SCRIPT=$(find ~/.claude/skills/linear/scripts/linear_api.py 2>/dev/null | head -1)
python3 "$SCRIPT" whoami
```

Expect the user's name/email. If you see `LINEAR_API_KEY not set`, the export in
Step 2 didn't take — re-export and retry. If you see an auth error, the key is
wrong or revoked — go back to Step 1.

---

## Step 4 — Discover the team key (this is your `<TEAM>`)

```bash
python3 "$SCRIPT" list-teams
```

Each team has a **key** (e.g. `ENG`, `PRI`, `BACK`). Ask the user which team the
linear-dev-workflow skills should target. That key is the value for every `<TEAM>-NNN`
reference in `fix-issue`, `take-a-look`, and `to-issues`.

Record it where the user wants it — options:
- Tell them to use it explicitly: `/fix-issue ENG-123`.
- Or set a default by replacing `<TEAM>` in the linear-dev-workflow skill files with their
  key (search the plugin's `skills/` for `<TEAM>`).

---

## Step 5 — Check the workflow states the skills rely on

The skills transition issues to specific states. Confirm they exist for the team:

```bash
python3 "$SCRIPT" list-states --team <TEAM>
```

Look for states the workflow uses:
- **In Progress** (`fix-issue` sets this at start)
- **In Review** (`fix-issue` sets this when tests are green)
- a **triage** state (`take-a-look` surfaces issues for human review)

If a name differs (e.g. "In review" vs "In Review", or "QA" instead), note it — the
user may need to adjust the state names referenced in the skills to match their
workspace exactly.

---

## Step 6 — (Optional) Create the triage label

`take-a-look` applies a triage label so diagnosed issues surface in a human queue.
The original used `ready-for-human`. Create one (workspace-scoped):

```bash
python3 "$SCRIPT" raw 'mutation { issueLabelCreate(input: { name: "ready-for-human", color: "#f2c94c" }) { success issueLabel { id name } } }'
```

Skip this if the user already has a triage label — just tell them which name to use.

---

## Part B — Linear MCP (embedded media only)

The CLI handles all issue **state**, but it can't see images/screenshots embedded in
issues or comments, or file attachments. For that — and **only** that — add the
official Linear MCP server. The rule the linear-dev-workflow skills follow:

> CLI for state (read **and** write). MCP for embedded media (`extract_images`,
> `get_attachment`) — **read-only; never mutate issue state through it.**

### Step 7 — Add the Linear MCP server

Register it as `linear-server` so its tools resolve as `mcp__linear-server__*`
(exactly what the skills reference):

```bash
claude mcp add --transport sse linear-server https://mcp.linear.app/sse
```

### Step 8 — Authenticate and verify

```text
/mcp
```

Pick `linear-server` → log in via Linear OAuth in the browser → approve. Run `/mcp`
again and confirm `linear-server` is **connected**, exposing media tools such as
`extract_images` and `get_attachment`. If you only work with text-only issues this
part is optional — `fix-issue` degrades gracefully and just notes it can't view
embedded media.

---

## Step 9 — (Optional) Auto status-sync hook

The `linear` skill mentions a PostToolUse hook that auto-transitions issue status
(`get-issue` → In Progress; `git commit` referencing `<TEAM>-NNN` → In Review). If
the user wants it, point them at the `linear` skill's "Ticket-status workflow"
section to wire `~/.claude/scripts/hooks/linear-status-sync.js`. It's optional — the
skills work without it, they just won't auto-advance status.

---

## Done — summary to report

Tell the user:
- ✅ Key stored in `~/.claude/settings.json` (`env.LINEAR_API_KEY`) — takes full
  effect next session.
- ✅ `linear` CLI installed at `~/.claude/skills/linear/scripts/linear_api.py`.
- ✅ `whoami` verified as `<their name>`.
- ✅ Team key is **`<their TEAM>`** — use `<TEAM>-NNN` with the linear-dev-workflow skills.
- ✅ Linear MCP `linear-server` connected (embedded media only — never mutates state).
- Any state/label mismatches they need to reconcile.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `LINEAR_API_KEY not set` | `export LINEAR_API_KEY=...` for this shell; restart Claude Code for the settings.json value to inject. |
| `Authentication failed` | Key revoked/typo — create a new one (Step 1). |
| `whoami` works but skills can't find the CLI | The CLI isn't at `~/.claude/skills/linear/scripts/linear_api.py` — re-run Step 0. |
| Wrong issues returned | Wrong `<TEAM>` — re-run `list-teams` (Step 4). |
| `mcp__linear-server__*` tools missing | Re-run `claude mcp add ... linear-server ...` (Step 7), then `/mcp` to authenticate (Step 8). |
| Need to view a screenshot in an issue | That's the MCP's job — `extract_images`; the CLI can't fetch embedded media. |
