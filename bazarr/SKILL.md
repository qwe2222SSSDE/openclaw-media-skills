---
name: bazarr
description: Manage Bazarr (subtitle manager) via its REST API. Use when: searching/downloading subtitles, checking subtitle status for movies or series, triggering subtitle searches, or managing subtitle providers. Triggers on mentions of Bazarr, subtitles, 字幕, subtitle matching, or subtitle downloads.
---

# Bazarr Skill

Manage subtitles for movies and TV shows through the Bazarr API.

## Configuration

Before first use, set env vars:

```bash
export BAZARR_URL="http://your-nas:6767"
export BAZARR_API_KEY="your-api-key"
```

## Quick Reference

Run via `bash scripts/bazarr.sh <command> [args]`:

| Command | Description |
|---------|-------------|
| `movies list` | List monitored movies |
| `series list` | List monitored series |
| `movies missing` | Movies missing subtitles |
| `series missing` | Series missing subtitles |
| `search movie <id> [lang]` | Search subtitles for a movie |
| `search series <id> [lang]` | Search subtitles for an episode |
| `history` | Recent subtitle download history |
| `providers` | List configured providers |
| `languages` | List wanted languages |

## Workflows

### Find missing subtitles
1. `bash scripts/bazarr.sh movies missing` → see which movies lack subtitles
2. `bash scripts/bazarr.sh search movie <id> zh` → search Chinese subs
3. Bazarr auto-downloads best match if configured

### Bulk search for a language
1. `bash scripts/bazarr.sh movies missing` → get IDs
2. Loop through and search each one

## Safety Rules
- Search/status → safe, do freely
- Download → safe (Bazarr handles placement)
- **Never delete** subtitle files without approval
