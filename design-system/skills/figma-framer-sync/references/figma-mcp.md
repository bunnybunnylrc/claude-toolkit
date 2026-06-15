# Figma Desktop MCP — Usage Reference

Server: `http://<FIGMA_MCP_HOST>` (no auth token required — the desktop app
provides it automatically via the local bridge).

---

## Probe before use

Always confirm the server is reachable before making tool calls:

```bash
curl -s --max-time 3 http://<FIGMA_MCP_HOST>/health
# Expected: any 2xx response or JSON body.
# If you get "Connection refused" or timeout → MCP is offline.
# Fall back to docs/design-system.md and note it in the reconciliation table.
```

If the `/health` endpoint 404s, try a cheap metadata call instead:

```bash
curl -s --max-time 3 "http://<FIGMA_MCP_HOST>/mcp/call" \
  -H "Content-Type: application/json" \
  -d '{"method":"get_metadata","params":{}}'
```

A JSON response (even `{"error": ...}`) confirms the server is up.

---

## Working tools

### `get_variable_defs`

Returns all design variables defined in the currently open Figma file. This is
the primary source for `--<TOKEN_PREFIX>-*` token values.

Response shape (simplified):
```json
{
  "variableCollections": [...],
  "variables": {
    "VariableID:123": {
      "name": "--<TOKEN_PREFIX>-s-4",
      "resolvedType": "FLOAT",
      "valuesByMode": { "1:0": 16 }
    },
    "VariableID:456": {
      "name": "--<TOKEN_PREFIX>-action-primary",
      "resolvedType": "COLOR",
      "valuesByMode": { "1:0": { "r": 0, "g": 0.427, "b": 0.204, "a": 1 } }
    }
  }
}
```

Parse rules:
- `FLOAT` variables → px value is the raw number (no unit).
- `COLOR` variables → convert `{ r, g, b, a }` (0–1 floats) to hex:
  `#RRGGBB` = `(r * 255).round()` etc.
- Use `name` as the token key. Ignore `VariableID` — it is file-local.

### `get_metadata`

Returns file name, last-modified timestamp, and page list. Useful for
confirming you have the right file open before pulling variables.

### `get_screenshot`

Returns a PNG of the current viewport or a specified frame. Use for visual
reference when a token value is ambiguous (e.g., to visually verify a shadow).
Not a substitute for `get_variable_defs` for numeric values.

---

## Broken tool — DO NOT USE

### `get_design_context`

**Known-broken in this setup.** Returns incomplete or malformed output and
cannot be relied on for token extraction. Do not use it. Use `get_variable_defs`
for values and `get_metadata` for file context instead.

---

## Typical call sequence

1. `get_metadata` — confirm correct file / last-modified date.
2. `get_variable_defs` — pull all `--<TOKEN_PREFIX>-*` values.
3. `get_screenshot` — optional, only if you need visual confirmation of a
   specific frame's layout or shadow appearance.
