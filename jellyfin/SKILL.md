---
name: jellyfin
description: Manage Jellyfin (media server) via its REST API. Use when: browsing media libraries, checking playback status, managing users, triggering library scans, checking server health, or querying media metadata. Triggers on mentions of Jellyfin, media server, library scan, playback, or media browsing.
---

# Jellyfin Skill

Manage the Jellyfin media server through its REST API.

## Configuration

Before first use, set env vars:

```bash
export JELLYFIN_URL="http://your-nas:8096"
export JELLYFIN_API_KEY="your-api-key"
```

## Quick Reference

Run via `bash scripts/jellyfin.sh <command> [args]`:

| Command | Description |
|---------|-------------|
| `library list` | List all libraries |
| `library scan [libraryId]` | Trigger library scan (all or specific) |
| `items list [libraryId]` | Browse items in a library |
| `items search "<query>"` | Search across all media |
| `items detail <itemId>` | Get item metadata |
| `active` | Show active sessions/playback |
| `users` | List users |
| `health` | Server system info and health |
| `collections` | List collections |

## Workflows

### Trigger library scan after adding content
1. Content downloaded by Sonarr/Radarr
2. `bash scripts/jellyfin.sh library scan` → refresh all libraries
3. `bash scripts/jellyfin.sh library list` → confirm new content visible

### Check who's watching
1. `bash scripts/jellyfin.sh active` → see active sessions
2. Useful for knowing if transcode is happening

### Browse your media
1. `bash scripts/jellyfin.sh library list` → get library IDs
2. `bash scripts/jellyfin.sh items list <id>` → browse contents

## Safety Rules
- All read operations → safe, do freely
- Library scan → safe (non-destructive)
- **Never delete** media without explicit user approval
- **Never modify** user accounts without asking
