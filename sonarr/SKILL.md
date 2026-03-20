---
name: sonarr
description: Manage Sonarr (TV series manager) via its REST API. Use when: listing/adding/searching/updating TV series, checking download queue, triggering series searches, or monitoring Sonarr health. Triggers on mentions of Sonarr, TV shows, series management, or media library TV content.
---

# Sonarr Skill

Manage TV series through the Sonarr v3/v4 API.

## Configuration

Before first use, set env vars:

```bash
export SONARR_URL="http://your-nas:8989"
export SONARR_API_KEY="your-api-key"
```

## Quick Reference

Run via `bash scripts/sonarr.sh <command> [args]`:

| Command | Description |
|---------|-------------|
| `series list` | List all monitored series |
| `series lookup "<name>"` | Search Sonarr/TVDB for a series |
| `series add <tvdbId> <rootPath>` | Add a series (monitored) |
| `series search <seriesId>` | Trigger manual search for all missing |
| `series get <seriesId>` | Get series details |
| `episodes <seriesId>` | List episodes for a series |
| `wanted` | List missing/wanted episodes |
| `queue` | Check active download queue |
| `health` | Run system health check |
| `calendar` | Show upcoming episodes (next 30 days) |

## Workflows

### Add a TV show
1. Lookup: `bash scripts/sonarr.sh series lookup "Breaking Bad"`
2. Note the `tvdbId` from results
3. Add: `bash scripts/sonarr.sh series add 81189 "/volume1/media/tv"`
4. Sonarr auto-monitors and searches

### Find missing episodes
1. `bash scripts/sonarr.sh wanted` → see what's missing
2. `bash scripts/sonarr.sh series search <id>` → trigger search

### Check download status
1. `bash scripts/sonarr.sh queue` → active downloads
2. Review warnings/errors if any

## Safety Rules
- List/search/queue/health → safe, do freely
- Add series → **ask user first**
- Delete → **never without explicit approval**
