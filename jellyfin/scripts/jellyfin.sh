#!/usr/bin/env bash
# Jellyfin API helper script
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

check_env() {
  [ -z "${JELLYFIN_URL:-}" ] && die "Set JELLYFIN_URL (e.g. http://nas:8096)"
  [ -z "${JELLYFIN_API_KEY:-}" ] && die "Set JELLYFIN_API_KEY"
}

case "${1:-help}" in
  help|--help|-h)
    echo "Usage: bash jellyfin.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  library list                    List all libraries"
    echo "  library scan [libraryId]        Trigger library scan (all or specific)"
    echo "  items list <libraryId>          Browse items in a library"
    echo "  items search <query>            Search across all media"
    echo "  items detail <itemId>           Get item metadata"
    echo "  active                          Show active sessions/playback"
    echo "  users                           List users"
    echo "  health                          Server system info"
    echo "  collections                     List collections"
    echo ""
    echo "Env vars: JELLYFIN_URL, JELLYFIN_API_KEY"
    exit 0
    ;;
  library)
    check_env
    AUTH="MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
    HEADER="X-Emby-Authorization: $AUTH"
    API="${JELLYFIN_URL}"
    case "${2:-list}" in
      list)
        curl -sfH "$HEADER" "$API/Library/VirtualFolders" | jq -r '.[] | "\(.ItemId)\t\(.Name)\t\(.CollectionType // "mixed")"'
        ;;
      scan)
        if [ -n "${3:-}" ]; then
          curl -sfH "$HEADER" -X POST "$API/Items/$3/Refresh?Recursive=true" && echo "Scan triggered for library $3"
        else
          curl -sfH "$HEADER" -X POST "$API/Library/Refresh" && echo "Full library scan triggered"
        fi
        ;;
      *)
        die "Unknown library subcommand: ${2:-}. Use: list|scan"
        ;;
    esac
    ;;
  items)
    check_env
    AUTH="MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
    HEADER="X-Emby-Authorization: $AUTH"
    API="${JELLYFIN_URL}"
    case "${2:-list}" in
      list)
        [ -z "${3:-}" ] && die "Usage: items list <parentId>"
        curl -sfH "$HEADER" "$API/Items?ParentId=$3&Limit=50&SortBy=SortName&SortOrder=Ascending" \
          | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
        ;;
      search)
        [ -z "${3:-}" ] && die "Usage: items search <query>"
        QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${3}'))")
        curl -sfH "$HEADER" "$API/Items?SearchTerm=$QUERY&Limit=20" \
          | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
        ;;
      detail)
        [ -z "${3:-}" ] && die "Usage: items detail <itemId>"
        curl -sfH "$HEADER" "$API/Items/$3" | jq '{id: .Id, name: .Name, type: .Type, year: .ProductionYear, overview: .Overview, rating: .CommunityRating, genres: .Genres, path: .Path}'
        ;;
      *)
        die "Unknown items subcommand: ${2:-}. Use: list|search|detail"
        ;;
    esac
    ;;
  active)
    check_env
    AUTH="MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
    HEADER="X-Emby-Authorization: $AUTH"
    API="${JELLYFIN_URL}"
    RESULT=$(curl -sfH "$HEADER" "$API/Sessions?ActiveWithinSeconds=300" | jq -r '.[] | select(.NowPlayingItem != null) | "\(.UserName // "unknown")\t\(.NowPlayingItem.Name)\t\(.PlayState?.IsPaused // false ? "paused" : "playing")\t\(.Client)"')
    [ -z "$RESULT" ] && echo "No active sessions" || echo "$RESULT"
    ;;
  users)
    check_env
    AUTH="MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
    HEADER="X-Emby-Authorization: $AUTH"
    API="${JELLYFIN_URL}"
    curl -sfH "$HEADER" "$API/Users" | jq -r '.[] | "\(.Id)\t\(.Name)\t\(.Policy?.IsAdministrator // false ? "admin" : "user")"'
    ;;
  health)
    check_env
    AUTH="MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
    HEADER="X-Emby-Authorization: $AUTH"
    API="${JELLYFIN_URL}"
    curl -sfH "$HEADER" "$API/System/Info" | jq '{serverName: .ServerName, version: .Version, operatingSystem: .OperatingSystem, startupWizardCompleted: .StartupWizardCompleted}'
    ;;
  collections)
    check_env
    AUTH="MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
    HEADER="X-Emby-Authorization: $AUTH"
    API="${JELLYFIN_URL}"
    curl -sfH "$HEADER" "$API/Items?IncludeItemTypes=BoxSet&Limit=50" | jq -r '.Items[] | "\(.Id)\t\(.Name)\t\(.ChildCount // 0) items"'
    ;;
  *)
    echo "Unknown command: ${1:-}. Run 'bash jellyfin.sh help' for usage."
    exit 1
    ;;
esac
