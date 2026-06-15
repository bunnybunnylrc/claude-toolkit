# Framer MCP — Usage Reference

The Framer MCP exposes the "First Minds" project XML, color styles, text
styles, and font search. The full `--<TOKEN_PREFIX>-*` token contract is embedded in the
exported SVG/XML as inline `style=` attributes — not as a structured variable
list, so you must grep for it.

---

## Primary extraction tools

### `getProjectXml`

Returns the full XML for the active Framer project. This is the widest net —
use it when you want to extract all `--<TOKEN_PREFIX>-*` tokens in one call.

After receiving the XML, extract the token contract:
```bash
# Save the XML to a file, then:
grep -oE '--<TOKEN_PREFIX>-[a-zA-Z0-9_-]+:\s*[^;"><]+' framer-export.xml \
  | sed 's/\s*//' \
  | sort -u
```

Expected output lines:
```
--<TOKEN_PREFIX>-btn-height: 48px
--<TOKEN_PREFIX>-btn-label-size: 15px
--<TOKEN_PREFIX>-btn-radius: 12px
--<TOKEN_PREFIX>-r-full: 999px
--<TOKEN_PREFIX>-r-lg: 16px
--<TOKEN_PREFIX>-r-md: 12px
--<TOKEN_PREFIX>-r-sm: 8px
--<TOKEN_PREFIX>-r-xs: 4px
--<TOKEN_PREFIX>-s-1: 4px
--<TOKEN_PREFIX>-s-2: 8px
--<TOKEN_PREFIX>-s-3: 12px
--<TOKEN_PREFIX>-s-4: 16px
--<TOKEN_PREFIX>-s-5: 20px
--<TOKEN_PREFIX>-s-6: 23px
--<TOKEN_PREFIX>-s-7: 24px
--<TOKEN_PREFIX>-s-8: 28px
--<TOKEN_PREFIX>-s-9: 36px
--<TOKEN_PREFIX>-scrim: rgba(0,0,0,0.5)
--<TOKEN_PREFIX>-shadow-card: 0px 20px 50px rgba(0,0,0,0.04)
--<TOKEN_PREFIX>-shadow-feed-card: 0px 1px 2px rgba(0,0,0,0.05)
--<TOKEN_PREFIX>-shadow-menu: 0px 4px 12px rgba(0,0,0,0.1)
```

Strip `px` suffixes to get raw numbers before comparing to Dart constants.

### `getNodeXml`

Returns XML for a specific node by ID. Use this when you only need a single
frame or component — cheaper than the full project XML. Useful for extracting
tokens from the button component or a specific layout frame.

### `getSelectedNodesXml`

Returns XML for whatever the user currently has selected in Framer. Use this
during an interactive session when the designer has the relevant component open.

---

## Style management tools

### `manageColorStyle`

Lists (or creates/updates) named color styles in the Framer project. Run in
read mode to confirm that named color styles match the `<ColorTokens>.*` semantic
roles. Example: a style named `actionPrimary` should resolve to `#006D34`.

### `manageTextStyle`

Lists (or creates/updates) named text styles. Run in read mode to get the
exact `font-family`, `font-size`, `font-weight`, `line-height`, and
`letter-spacing` for every text role. Feed these values directly to the
`typography-scale` skill.

Expected fields per style:
```
name:          "sectionHeader"
font-family:   "Plus Jakarta Sans"
font-size:     16px
font-weight:   600
line-height:   1.3
letter-spacing: 0px
```

### `searchFonts`

Confirms the exact font family name as registered in Framer. Always verify
the font name here before updating `<TypeTokens>` — "PlusJakartaSans",
"Plus Jakarta Sans", and "Plus Jakarta Sans Display" are different entries and
the wrong one will silently fall back to the system font on device.

---

## Token families in the XML

When grepping the XML output, these `--<TOKEN_PREFIX>-` prefixes correspond to code homes:

| Grep pattern | Code location | Dart symbols |
|---|---|---|
| `--<TOKEN_PREFIX>-s-[0-9]` | `app_spacing.dart` | `<SpacingTokens>.s1`–`s9` |
| `--<TOKEN_PREFIX>-r-` | `app_spacing.dart` | `<RadiusTokens>.*` |
| `--<TOKEN_PREFIX>-shadow-` | `app_spacing.dart` | `<ShadowTokens>.*` |
| `--<TOKEN_PREFIX>-scrim` | `app_colors.dart` | `<ColorTokens>.scrim` |
| `--<TOKEN_PREFIX>-btn-` | `app_button.dart` | button height/radius/label constants |
| Color names (no `--<TOKEN_PREFIX>-` prefix) | `app_colors.dart` | `<ColorTokens>.*` semantic roles |

Color variables in Framer are often stored as named styles rather than
`--<TOKEN_PREFIX>-` CSS variables. Use `manageColorStyle` for those.

---

## Offline / no Framer connection

If `getProjectXml` returns an error or empty body, state this explicitly and
fall back to the values already recorded in `docs/design-system.md`. Do not
estimate or interpolate token values.
