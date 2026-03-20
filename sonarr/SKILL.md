---
name: sonarr
description: Manage Sonarr TV series library via its REST API v3/v4. Full CRUD on series, episodes, episode files. Trigger searches, check queue, calendar, wanted episodes, history. Manage quality profiles, indexers, download clients, root folders. Use when working with TV shows, Sonarr, series management, or media library TV content.
---

# Sonarr Skill

Complete Sonarr v3/v4 API integration.

## Configuration

```bash
export SONARR_URL="http://your-nas:8989"
export SONARR_API_KEY="your-api-key"
```

## Scripts

All via `bash scripts/sonarr.sh <command>`.

### Series
- `series list` — all series
- `series lookup "<name>"` — search TVDB
- `series get <id>` — details + seasons + stats
- `series add <tvdbId> <rootPath> [qualityProfileId]` — add (auto-search)
- `series update <id> <json>` — update fields
- `series delete <id> [deleteFiles]` — remove series
- `series search <id>` — search all missing episodes

### Episodes
- `episodes list <seriesId>` — all episodes for a series
- `episodes get <id>` — episode details
- `episodes update <id> <monitored:true|false>` — toggle monitoring
- `episodes bulk <json>` — bulk update episodes
- `episodefiles list <seriesId>` — files for a series
- `episodefiles get <id>` — file details
- `episodefiles delete <id>` — delete a file

### Search
- `search series <seriesId>` — search all missing for a series
- `search episode <episodeId>` — search single episode
- `search season <seriesId> <seasonNumber>` — search a season
- `search wanted` — trigger search for all wanted

### Queue
- `queue` — list download queue
- `queue get <id>` — queue item details
- `queue delete <id> [removeFromClient]` — remove from queue
- `queue grab <id>` — manually grab

### Calendar & Wanted
- `calendar [days=30]` — upcoming episodes
- `wanted missing [page] [pageSize]` — missing episodes
- `wanted cutoff [page] [pageSize]` — below cutoff quality

### History
- `history [page] [pageSize]` — download history
- `history since <date>` — history since date
- `history series <seriesId>` — history for a series

### System
- `status` — version, build, runtime
- `health` — health checks
- `logs [page] [pageSize]` — system logs

### Config
- `rootfolder list` — configured root folders
- `qualityprofile list` — quality profiles
- `qualitydefinition list` — quality definitions
- `languageprofile list` — language profiles (v3)
- `customformat list` — custom formats
- `indexer list` — configured indexers
- `downloadclient list` — download clients
- `notification list` — notification agents
- `importlist list` — import lists
- `tag list` — tags

### Commands
- `command refresh <seriesId>` — refresh series metadata
- `command rescan <seriesId>` — rescan disk
- `command rss` — trigger RSS sync
- `command rename <seriesId> [fileIds]` — rename files
- `command backup [scheduled|manual]` — create backup
- `command import <path>` — import from folder

### Parse
- `parse "<title>"` — parse release title to components

## API Reference

See `references/api.md` for complete endpoint documentation.

## Safety
- Read operations → safe
- Add/modify → ask user first
- Delete files → never without explicit approval
- Delete series → ask (default: keep files)
