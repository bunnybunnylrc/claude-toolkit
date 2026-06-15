---
name: linear
description: "Linear: manage issues, projects, teams via GraphQL API."
version: 1.0.0
---

# Linear — Issue & Project Management

Manage Linear issues, projects, and teams via the GraphQL API. Auth key is already set in `~/.claude/settings.json`.

## Helper script

This skill ships a zero-dependency Python CLI at `scripts/linear_api.py`. Resolve the path once, then use it:

```bash
SCRIPT=$(find ~/.claude/skills/linear/scripts/linear_api.py 2>/dev/null | head -1)

python3 "$SCRIPT" whoami
python3 "$SCRIPT" list-teams
python3 "$SCRIPT" list-issues --team ENG --status "In Progress"
python3 "$SCRIPT" get-issue ENG-42
python3 "$SCRIPT" search-issues "login bug"
python3 "$SCRIPT" create-issue --title "Fix crash" --team ENG --priority 2
python3 "$SCRIPT" update-status ENG-42 "Done"
python3 "$SCRIPT" add-comment ENG-42 "Investigated — root cause is X."
python3 "$SCRIPT" list-documents
python3 "$SCRIPT" get-document 38359beef67c   # slugId from URL
python3 "$SCRIPT" raw 'query { viewer { name } }'
```

All subcommands: `whoami`, `list-teams`, `list-projects`, `list-states`, `list-issues`, `get-issue`, `search-issues`, `create-issue`, `update-issue`, `update-status`, `add-comment`, `list-documents`, `get-document`, `search-documents`, `raw`

## Ticket-status workflow (enforced by hook)

When working on a Linear ticket:

- **At start** — set the issue to `In Progress` before doing any work on it.
- **At finish** — set the issue to `In Review` once the commit lands. (Not `Done` — that's the user's call after review.)

A PostToolUse hook at `~/.claude/scripts/hooks/linear-status-sync.js` auto-enforces both transitions:

| Trigger | Status applied |
|---|---|
| `linear_api.py get-issue <ID>` runs | `<ID>` → `In Progress` |
| `git commit` runs with any `<TEAM>-<num>` reference in the command body | each referenced ticket → `In Review` |

The hook fires the update via `linear_api.py update-status` detached and unref'd, so a Linear outage never blocks the workflow. The hook is silent on failure — if you need to verify, run `get-issue <ID>` after.

## API directly with curl

```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query": "{ viewer { id name } }"}' | python3 -m json.tool
```

- Endpoint: `https://api.linear.app/graphql` (always POST)
- Auth: `Authorization: $LINEAR_API_KEY` — no `Bearer` prefix for personal API keys
- Always check the `errors` array — HTTP 200 can still contain GraphQL errors

## Workflow states

| Type | Meaning |
|------|---------|
| `triage` | Needs review |
| `backlog` | Acknowledged, not planned |
| `unstarted` | Ready to start |
| `started` | In progress |
| `completed` | Done |
| `canceled` | Won't do |

Priority values: 0 = None, 1 = Urgent, 2 = High, 3 = Medium, 4 = Low

## Common queries

### My assigned issues
```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query": "{ viewer { assignedIssues(first: 25) { nodes { identifier title state { name } priority url } } } }"}' | python3 -m json.tool
```

### Get a single issue
```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query": "{ issue(id: \"ENG-42\") { identifier title description state { name } assignee { name } comments { nodes { body user { name } } } url } }"}' | python3 -m json.tool
```

### Filter issues by state type
```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query": "{ issues(filter: { state: { type: { in: [\"started\"] } } }, first: 20) { nodes { identifier title assignee { name } } } }"}' | python3 -m json.tool
```

## Common mutations

### Create an issue
```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "query": "mutation($input: IssueCreateInput!) { issueCreate(input: $input) { success issue { identifier url } } }",
    "variables": { "input": { "teamId": "TEAM_UUID", "title": "Fix login bug", "priority": 2 } }
  }' | python3 -m json.tool
```

### Update status (requires stateId UUID — query workflow states first)
```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query": "mutation { issueUpdate(id: \"ENG-42\", input: { stateId: \"STATE_UUID\" }) { success issue { identifier state { name } } } }"}' | python3 -m json.tool
```

### Add a comment
```bash
curl -s -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query": "mutation { commentCreate(input: { issueId: \"ISSUE_UUID\", body: \"Done.\" }) { success } }"}' | python3 -m json.tool
```

## Documents

Document URLs: `https://linear.app/<workspace>/document/<slug>-<hexSlugId>` — the trailing hex is the `slugId`.

```bash
python3 "$SCRIPT" get-document 38359beef67c
python3 "$SCRIPT" search-documents "RFC"
python3 "$SCRIPT" list-documents --limit 20
```

Body is in the `content` field (Markdown). ProseMirror JSON is in `contentState`.

## Pagination

Relay-style cursors. Always pass `first: N`. Use `pageInfo { hasNextPage endCursor }` and pass `after: "CURSOR"` for the next page. Default: 50, max: 250.

## Filtering

Comparators: `eq`, `neq`, `in`, `nin`, `lt`, `lte`, `gt`, `gte`, `contains`, `containsIgnoreCase`, `startsWith`

Combine with `or: [...]` for OR logic; default within a filter object is AND.

## Rate limits

- 5,000 requests/hour per API key
- Always use `first: N` to limit results
- Monitor `X-RateLimit-Requests-Remaining` response header
