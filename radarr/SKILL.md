---
name: radarr
description: Manage Radarr movie library via its REST API v3/v4. Full CRUD on movies and movie files. Trigger searches, check queue, calendar, wanted movies, history. Manage quality profiles, custom formats, indexers, download clients, root folders, collections. Use when working with movies, Radarr, film management, or media library movie content.
---

# Radarr Skill

Complete Radarr v3/v4 API integration.

## Configuration

```bash
export RADARR_URL="http://your-nas:7878"
export RADARR_API_KEY="your-api-key"
```

## Scripts

All via `bash scripts/radarr.sh <command>`.

### Movies
- `movie list` — all movies
- `movie lookup "<name>"` — search TMDB
- `movie get <id>` — details + file info
- `movie add <tmdbId> <rootPath> [qualityProfileId]` — add (auto-search)
- `movie update <id> <json>` — update fields
- `movie delete <id> [deleteFiles]` — remove movie
- `movie search <id>` — search for movie
- `movie search-multiple <id,id,...>` — search multiple

### Movie Files
- `moviefile list <movieId>` — files for a movie
- `moviefile get <id>` — file details with mediainfo
- `moviefile delete <id>` — delete file
- `moviefile update <id> <json>` — update file quality

### Search
- `search movie <id>` — search single movie
- `search movies <id,id,...>` — search multiple
- `search wanted` — search all wanted movies

### Queue
- `queue` — list queue
- `queue get <id>` — item details
- `queue delete <id> [removeFromClient]` — remove
- `queue grab <id>` — manually grab

### Calendar & Wanted
- `calendar [days=30]` — upcoming releases
- `wanted missing [page] [size]` — missing files
- `wanted cutoff [page] [size]` — below cutoff

### History
- `history [page] [size]` — download history
- `history since <date>` — since date
- `history movie <id>` — for a movie

### Collections
- `collection list` — movie collections
- `collection get <id>` — collection details

### System
- `status` — version/build
- `health` — health checks
- `logs [page] [size]` — logs

### Config
- `rootfolder`, `qualityprofile`, `qualitydefinition`, `customformat`
- `indexer`, `downloadclient`, `notification`, `importlist`, `tag`

### Commands
- `command refresh <id>`, `command rescan <id>`
- `command rss`, `command rename <id>`, `command backup [type]`
- `command import <path>`

### Parse
- `parse "<title>"` — parse release title

## API Reference
See `references/api.md` for complete documentation.

## Safety
- Read → safe
- Add/modify → ask first
- Delete → never without approval
