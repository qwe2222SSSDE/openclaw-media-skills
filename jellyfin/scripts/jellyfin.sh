#!/usr/bin/env bash
# Jellyfin API helper script
set -euo pipefail

: "${JELLYFIN_URL:?Set JELLYFIN_URL (e.g. http://nas:8096)}"
: "${JELLYFIN_API_KEY:?Set JELLYFIN_API_KEY}"

# Jellyfin uses MediaBrowser auth scheme
AUTH="MediaBrowser Token=$JELLYFIN_API_KEY, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
HEADER="X-Emby-Authorization: $AUTH"
API="${JELLYFIN_URL}"

die() { echo "ERROR: $*" >&2; exit 1; }

case "${1:-help}" in
  library)
    case "${2:-list}" in
      list)
        curl -sH "$HEADER" "$API/Library/VirtualFolders" | jq -r '.[] | "\(.ItemId)\t\(.Name)\t\(.CollectionType // "mixed")"'
        ;;
      scan)
        if [ -n "${3:-}" ]; then
          curl -sH "$HEADER" -X POST "$API/Items/$3/Refresh?Recursive=true" && echo "Scan triggered for library $3"
        else
          curl -sH "$HEADER" -X POST "$API/Library/Refresh" && echo "Full library scan triggered"
        fi
        ;;
      *)
        die "Unknown library subcommand: $2. Use: list|scan"
        ;;
    esac
    ;;
  items)
    case "${2:-list}" in
      list)
        [ -z "${3:-}" ] && die "Usage: items list <parentId>"
        curl -sH "$HEADER" "$API/Items?ParentId=$3&Limit=50&SortBy=SortName&SortOrder=Ascending" \
          | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
        ;;
      search)
        [ -z "${3:-}" ] && die "Usage: items search <query>"
        QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${3}'))")
        curl -sH "$HEADER" "$API/Items?SearchTerm=$QUERY&Limit=20" \
          | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
        ;;
      detail)
        [ -z "${3:-}" ] && die "Usage: items detail <itemId>"
        curl -sH "$HEADER" "$API/Items/$3" | jq '{id: .Id, name: .Name, type: .Type, year: .ProductionYear, overview: .Overview, rating: .CommunityRating, genres: .Genres, path: .Path}'
        ;;
      *)
        die "Unknown items subcommand: $2. Use: list|search|detail"
        ;;
    esac
    ;;
  active)
    curl -sH "$HEADER" "$API/Sessions?ActiveWithinSeconds=300" | jq -r '.[] | select(.NowPlayingItem != null) | "\(.UserName // "unknown")\t\(.NowPlayingItem.Name)\t\(.PlayState?.IsPaused // false ? "paused" : "playing")\t\(.Client)"'
    [ $? -eq 0 ] || echo "No active sessions"
    ;;
  users)
    curl -sH "$HEADER" "$API/Users" | jq -r '.[] | "\(.Id)\t\(.Name)\t\(.Policy?.IsAdministrator // false ? "admin" : "user")"'
    ;;
  health)
    curl -sH "$HEADER" "$API/System/Info" | jq '{serverName: .ServerName, version: .Version, operatingSystem: .OperatingSystem, startupWizardCompleted: .StartupWizardCompleted}'
    ;;
  collections)
    curl -sH "$HEADER" "$API/Items?IncludeItemTypes=BoxSet&Limit=50" | jq -r '.Items[] | "\(.Id)\t\(.Name)\t\(.ChildCount // 0) items"'
    ;;
  help|*)
    echo "Usage: bash jellyfin.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  library list|scan [id]"
    echo "  items list <parentId>|search <query>|detail <id>"
    echo "  active"
    echo "  users"
    echo "  health"
    echo "  collections"
    ;;
esac
