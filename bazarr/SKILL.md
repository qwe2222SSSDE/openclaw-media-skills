---
name: bazarr
description: Manage Bazarr subtitle manager via its REST API. Search, download, and manage subtitles for movies and TV shows. Check missing subtitles by language, manage subtitle providers, language profiles, and view download history. Use when working with subtitles, 字幕, Bazarr, subtitle matching, or subtitle downloads.
---

# Bazarr Skill

Complete Bazarr v1.x API integration.

## Configuration

```bash
export BAZARR_URL="http://your-nas:6767"
export BAZARR_API_KEY="your-api-key"
```

## Scripts

All via `bash scripts/bazarr.sh <command>`.

### Series
- `series list` — all monitored series with missing count
- `series get <id>` — series details
- `series missing` — series missing subtitles
- `series update <id> <json>` — update series subtitle settings

### Episodes
- `episodes list <seriesId>` — episodes for series with missing subs
- `episodes get <id>` — episode details

### Movies
- `movies list` — all monitored movies with missing count
- `movies get <id>` — movie details
- `movies missing` — movies missing subtitles
- `movies update <id> <json>` — update movie subtitle settings

### Subtitles
- `subtitle search movie <radarrId> [lang]` — search subs for movie
- `subtitle search series <episodeId> [lang]` — search subs for episode
- `subtitle upload movie <id> <lang> <file>` — upload subtitle file
- `subtitle delete movie <id> <lang>` — delete subtitle
- `subtitle delete series <id> <lang>` — delete subtitle

### History
- `history [page] [size]` — download history
- `history series <seriesId>` — for a series
- `history movie <radarrId>` — for a movie

### Providers
- `provider list` — configured providers
- `provider add <json>` — add provider
- `provider update <id> <json>` — update provider
- `provider delete <id>` — remove provider
- `provider test <id>` — test provider

### Languages
- `language list` — all available languages
- `language wanted` — currently wanted languages

### Profiles
- `profile list` — language profiles
- `profile get <id>` — profile details
- `profile add <json>` — create profile
- `profile update <id> <json>` — update profile
- `profile delete <id>` — delete profile

### System
- `status` — system info and health
- `settings` — current settings
- `restart` — restart Bazarr

### Commands
- `command search-series` — search all series missing subs
- `command search-movies` — search all movies missing subs

## Language Codes
`en` `zh` `zht` `ja` `ko` `fr` `de` `es` `pt` `ru`

## API Reference
See `references/api.md` for complete documentation.

## Safety
- Read/search → safe
- Download → safe (Bazarr handles file placement)
- Provider changes → ask first
- Delete subtitles → ask first
