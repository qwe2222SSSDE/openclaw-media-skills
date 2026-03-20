---
name: radarr
description: Manage Radarr (movie manager) via its REST API. Use when: listing/adding/searching/updating movies, checking download queue, triggering movie searches, or monitoring Radarr health. Triggers on mentions of Radarr, movies, film management, or media library movie content.
---

# Radarr Skill

Manage movies through the Radarr v3/v4 API.

## Configuration

Before first use, set env vars:

```bash
export RADARR_URL="http://your-nas:7878"
export RADARR_API_KEY="your-api-key"
```

## Quick Reference

Run via `bash scripts/radarr.sh <command> [args]`:

| Command | Description |
|---------|-------------|
| `movie list` | List all monitored movies |
| `movie lookup "<name>"` | Search for a movie |
| `movie add <tmdbId> <rootPath>` | Add a movie (monitored) |
| `movie search <movieId>` | Trigger manual search |
| `movie get <movieId>` | Get movie details |
| `wanted` | List missing movies |
| `queue` | Check active download queue |
| `health` | System health check |
| `calendar` | Upcoming releases (next 30 days) |

## Workflows

### Add a movie
1. `bash scripts/radarr.sh movie lookup "Inception"`
2. Note `tmdbId`
3. `bash scripts/radarr.sh movie add 27205 "/volume1/media/movies"`
4. Radarr auto-searches

### Monitor quality
1. `bash scripts/radarr.sh movie list` → check all movies
2. Look for unmonitored or missing files

## Safety Rules
- List/search/queue/health → safe, do freely
- Add movie → **ask user first**
- Delete → **never without explicit approval**
