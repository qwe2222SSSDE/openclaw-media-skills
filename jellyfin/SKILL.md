---
name: jellyfin
description: Manage Jellyfin media server via its REST API. Browse libraries, search items, get metadata, manage playback sessions, users, system health, scheduled tasks, plugins, and API keys. Trigger library scans and refreshes. Use when working with Jellyfin, media server, library browsing, playback status, or media management.
---

# Jellyfin Skill

Complete Jellyfin v10.8+ API integration.

## Configuration

```bash
export JELLYFIN_URL="http://your-nas:8096"
export JELLYFIN_API_KEY="your-api-key"
```

## Scripts

All via `bash scripts/jellyfin.sh <command>`.

### Items
- `item list <parentId> [limit] [sortBy]` — browse items
- `item search "<query>" [limit]` — full-text search
- `item get <id>` — full metadata
- `item update <id> <json>` — update metadata
- `item delete <id>` — delete item

### Libraries
- `library list` — virtual folders/libraries
- `library add <json>` — add library
- `library delete <name>` — remove library
- `library scan [libraryId]` — refresh library
- `library physical-paths` — list physical paths
- `library recently-added [limit]` — recent additions

### Playback & Sessions
- `session list [activeSeconds]` — sessions
- `session get <id>` — session details
- `session command <id> <command>` — send command
- `playback start <sessionId> <itemId>` — start playback
- `playback stop <sessionId>` — stop playback
- `playback ping <sessionId>` — keep-alive

### Users
- `user list` — all users
- `user get <id>` — user details
- `user add <name>` — create user
- `user update <id> <json>` — update user
- `user delete <id>` — delete user
- `user views <id>` — user library views
- `user items <id>` — user accessible items

### Images
- `image get <itemId> [type]` — get item image
- `image list <itemId>` — list item images

### System
- `status` — server info
- `status-public` — public info (no auth)
- `ping` — health check
- `logs [page] [size]` — log files
- `activity [page] [size]` — activity log

### Scheduled Tasks
- `task list` — all tasks
- `task get <id>` — task details
- `task run <id>` — run task
- `task update-triggers <id> <json>` — update schedule

### Plugins
- `plugin list` — installed plugins
- `plugin get <id>` — plugin details
- `plugin delete <id>` — uninstall

### API Keys
- `apikey list` — list keys
- `apikey add <name>` — create key
- `apikey delete <key>` — delete key

### Configuration
- `config get` — server config
- `config update <json>` — update config
- `config metadata-savers` — available metadata savers

## API Reference
See `references/api.md` for complete documentation.

## Safety
- Read/browsing → safe
- Library scan → safe (non-destructive)
- Delete items → never without approval
- User management → ask first
- Config changes → ask first
