#!/usr/bin/env bash
# Jellyfin API v10.8+ wrapper — full endpoint coverage
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }
need_jq() { command -v jq &>/dev/null || die "jq required"; }

check_env() {
  [ -z "${JELLYFIN_URL:-}" ] && die "Set JELLYFIN_URL (e.g. http://nas:8096)"
  [ -z "${JELLYFIN_API_KEY:-}" ] && die "Set JELLYFIN_API_KEY"
  need_jq
}

AUTH_HDR="X-Emby-Authorization: MediaBrowser Token=${JELLYFIN_API_KEY:-PLACEHOLDER}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""

_api() { curl -sfH "$AUTH_HDR" "$@"; }
_api_post() { curl -sfH "$AUTH_HDR" -H "Content-Type: application/json" "$@"; }
_urlencode() { python3 -c "import urllib.parse; print(urllib.parse.quote('$1'))"; }

case "${1:-help}" in
  help|--help|-h) cat <<'EOF'
Usage: jellyfin.sh <command> [args...]

ITEMS
  item list <parentId> [limit] [sortBy]      Browse items
  item search <query> [limit]                Full-text search
  item get <id>                              Full metadata
  item update <id> <json>                    Update metadata
  item delete <id>                           Delete item

LIBRARIES
  library list                               Libraries
  library add <json>                         Add library
  library delete <name>                      Remove library
  library scan [libraryId]                   Refresh library
  library physical-paths                     Physical paths
  library recently-added [limit]             Recent additions

PLAYBACK & SESSIONS
  session list [activeSeconds]               Sessions
  session get <id>                           Session details
  session command <id> <command>             Send command
  playback start <sessionId> <itemId>        Start playback
  playback stop <sessionId>                  Stop playback
  playback ping <sessionId>                  Keep-alive

USERS
  user list                                  All users
  user get <id>                              User details
  user add <name>                            Create user
  user update <id> <json>                    Update user
  user delete <id>                           Delete user
  user views <id>                            Library views
  user items <id>                            Accessible items

IMAGES
  image get <itemId> [type]                  Get image
  image list <itemId>                        List images

SYSTEM
  status | status-public | ping
  logs [page] [size] | activity [page] [size]

SCHEDULED TASKS
  task list | task get <id> | task run <id>
  task update-triggers <id> <json>

PLUGINS
  plugin list | plugin get <id> | plugin delete <id>

API KEYS
  apikey list | apikey add <name> | apikey delete <key>

CONFIG
  config get | config update <json> | config metadata-savers
EOF
    exit 0 ;;
esac

check_env
AUTH_HDR="X-Emby-Authorization: MediaBrowser Token=${JELLYFIN_API_KEY}, Client=\"OpenClaw\", Device=\"CLI\", DeviceId=\"openclaw-cli\", Version=\"1.0.0\""
BASE="${JELLYFIN_URL}"

case "${1:-}" in

item)
  case "${2:-list}" in
    list)
      [ -z "${3:-}" ] && die "Usage: item list <parentId> [limit] [sortBy]"
      LIM="${4:-50}" SORT="${5:-SortName}"
      _api "$BASE/Items?ParentId=$3&Limit=$LIM&SortBy=$SORT&SortOrder=Ascending" \
        | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
      ;;
    search)
      [ -z "${3:-}" ] && die "Usage: item search <query> [limit]"
      LIM="${4:-20}"
      Q=$(_urlencode "$3")
      _api "$BASE/Items?SearchTerm=$Q&Limit=$LIM" \
        | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: item get <id>"
      _api "$BASE/Items/$3" | jq .
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: item update <id> <json>"
      _api_post -d "$4" -X POST "$BASE/Items/$3" && echo "Updated item $3"
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: item delete <id>"
      _api -X DELETE "$BASE/Items/$3" && echo "Deleted item $3"
      ;;
    *) die "Unknown: item ${2:-}" ;;
  esac
  ;;

library)
  case "${2:-list}" in
    list)
      _api "$BASE/Library/VirtualFolders" | jq -r '.[] | "\(.ItemId)\t\(.Name)\t\(.CollectionType // "mixed")"'
      ;;
    add)
      [ -z "${3:-}" ] && die "Usage: library add <json>"
      _api_post -d "$3" -X POST "$BASE/Library/VirtualFolders" && echo "Library added"
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: library delete <name>"
      Q=$(_urlencode "$3")
      _api -X DELETE "$BASE/Library/VirtualFolders?name=$Q" && echo "Library removed"
      ;;
    scan)
      if [ -n "${3:-}" ]; then
        _api -X POST "$BASE/Items/$3/Refresh?Recursive=true" && echo "Scan: library $3"
      else
        _api -X POST "$BASE/Library/Refresh" && echo "Scan: all libraries"
      fi
      ;;
    physical-paths)
      _api "$BASE/Library/PhysicalPaths" | jq -r '.[]'
      ;;
    recently-added)
      LIM="${3:-20}"
      _api "$BASE/Items?Limit=$LIM&SortBy=DateCreated&SortOrder=Descending&Recursive=true" \
        | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)\t\(.DateCreated)"'
      ;;
    *) die "Unknown: library ${2:-}" ;;
  esac
  ;;

session)
  case "${2:-list}" in
    list)
      if [ -n "${3:-}" ]; then
        _api "$BASE/Sessions?ActiveWithinSeconds=$3" | jq -r '.[] | "\(.Id)\t\(.UserName // "?")\t\(.Client)\t\(.DeviceName)\tactive=\(.IsActive)"'
      else
        _api "$BASE/Sessions" | jq -r '.[] | "\(.Id)\t\(.UserName // "?")\t\(.Client)\t\(.DeviceName)"'
      fi
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: session get <id>"
      _api "$BASE/Sessions/$3" | jq .
      ;;
    command)
      [ -z "${3:-}" ] && die "Usage: session command <sessionId> <command>"
      [ -z "${4:-}" ] && die "Usage: session command <sessionId> <command>"
      _api_post -d "{\"Name\":\"$4\"}" -X POST "$BASE/Sessions/$3/Command" && echo "Sent '$4' to $3"
      ;;
    *) die "Unknown: session ${2:-}" ;;
  esac
  ;;

playback)
  case "${2:-start}" in
    start)
      [ -z "${3:-}" ] && die "Usage: playback start <sessionId> <itemId>"
      [ -z "${4:-}" ] && die "Usage: playback start <sessionId> <itemId>"
      _api_post -d "{\"ItemIds\":[\"$4\"],\"PlayCommand\":\"PlayNow\"}" -X POST "$BASE/Sessions/$3/Playing" && echo "Playing $4 on $3"
      ;;
    stop)
      [ -z "${3:-}" ] && die "Usage: playback stop <sessionId>"
      _api -X POST "$BASE/Sessions/$3/Playing/Stopped" && echo "Stopped on $3"
      ;;
    ping)
      [ -z "${3:-}" ] && die "Usage: playback ping <sessionId>"
      _api -X POST "$BASE/Sessions/$3/Playing/Ping" && echo "Ping OK for $3"
      ;;
    *) die "Unknown: playback ${2:-}" ;;
  esac
  ;;

user)
  case "${2:-list}" in
    list)
      _api "$BASE/Users" | jq -r '.[] | "\(.Id)\t\(.Name)\t\(.Policy?.IsAdministrator // false | if . then "admin" else "user" end)"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: user get <id>"
      _api "$BASE/Users/$3" | jq .
      ;;
    add)
      [ -z "${3:-}" ] && die "Usage: user add <name>"
      _api_post -d "{\"Name\":\"$3\"}" -X POST "$BASE/Users" | jq '{id:.Id,name:.Name}'
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: user update <id> <json>"
      _api_post -d "$4" -X POST "$BASE/Users/$3" && echo "Updated user $3"
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: user delete <id>"
      _api -X DELETE "$BASE/Users/$3" && echo "Deleted user $3"
      ;;
    views)
      [ -z "${3:-}" ] && die "Usage: user views <id>"
      _api "$BASE/Users/$3/Views" | jq -r '.Items[] | "\(.Id)\t\(.Name)\t\(.CollectionType // "?")"'
      ;;
    items)
      [ -z "${3:-}" ] && die "Usage: user items <id>"
      _api "$BASE/Users/$3/Items" | jq -r '.Items[] | "\(.Id)\t\(.Name) (\(.ProductionYear // "?"))\t\(.Type)"'
      ;;
    *) die "Unknown: user ${2:-}" ;;
  esac
  ;;

image)
  case "${2:-get}" in
    get)
      [ -z "${3:-}" ] && die "Usage: image get <itemId> [type=Primary]"
      TYPE="${4:-Primary}"
      _api -o "/tmp/image_$3.jpg" "$BASE/Items/$3/Images/$TYPE" && echo "Saved to /tmp/image_$3.jpg"
      ;;
    list)
      [ -z "${3:-}" ] && die "Usage: image list <itemId>"
      _api "$BASE/Items/$3/Images" | jq -r '.[] | "\(.ImageType)\t\(.Width)x\(.Height)"'
      ;;
    *) die "Unknown: image ${2:-}" ;;
  esac
  ;;

status)
  _api "$BASE/System/Info" | jq .
  ;;
status-public)
  curl -sf "$BASE/System/Info/Public" | jq .
  ;;
ping)
  curl -sf "$BASE/System/Ping" || echo "FAIL"
  echo " OK"
  ;;
logs)
  P="${2:-0}" S="${3:-20}"
  _api "$BASE/System/Logs" | jq -r ".[$P:$((P+S))] | .[] | \"\(.Name)\t\(.Size) bytes\""
  ;;
activity)
  P="${2:-0}" S="${3:-20}"
  _api "$BASE/System/ActivityLog" | jq -r ".Items[$P:$((P+S))] | .[] | \"\(.Date)\t\(.Name)\t\(.Type)\""
  ;;

task)
  case "${2:-list}" in
    list) _api "$BASE/ScheduledTasks" | jq -r '.[] | "\(.Id)\t\(.Name)\t\(.State)"' ;;
    get) [ -z "${3:-}" ] && die "Usage: task get <id>"
         _api "$BASE/ScheduledTasks/$3" | jq . ;;
    run) [ -z "${3:-}" ] && die "Usage: task run <id>"
         _api -X POST "$BASE/ScheduledTasks/$3/Start" && echo "Task $3 started" ;;
    update-triggers) [ -z "${3:-}" ] && die "Usage: task update-triggers <id> <json>"
         [ -z "${4:-}" ] && die "Usage: task update-triggers <id> <json>"
         _api_post -d "$4" -X POST "$BASE/ScheduledTasks/$3/Triggers" && echo "Updated triggers for $3" ;;
    *) die "Unknown: task ${2:-}" ;;
  esac
  ;;

plugin)
  case "${2:-list}" in
    list)   _api "$BASE/Plugins" | jq -r '.[] | "\(.Id)\t\(.Name)\tv\(.Version)\t\(.Status)"' ;;
    get)    [ -z "${3:-}" ] && die "Usage: plugin get <id>"
            _api "$BASE/Plugins/$3" | jq . ;;
    delete) [ -z "${3:-}" ] && die "Usage: plugin delete <id>"
            _api -X DELETE "$BASE/Plugins/$3" && echo "Uninstalled plugin $3" ;;
    *) die "Unknown: plugin ${2:-}" ;;
  esac
  ;;

apikey)
  case "${2:-list}" in
    list)   _api "$BASE/Auth/Keys" | jq -r '.Items[] | "\(.AccessToken)\t\(.AppName)\t\(.DateCreated)"' ;;
    add)    [ -z "${3:-}" ] && die "Usage: apikey add <name>"
            _api_post -d "{\"App\":\"$3\"}" -X POST "$BASE/Auth/Keys" | jq '{key:.AccessToken,app:.AppName}' ;;
    delete) [ -z "${3:-}" ] && die "Usage: apikey delete <key>"
            _api -X DELETE "$BASE/Auth/Keys/$3" && echo "Deleted key" ;;
    *) die "Unknown: apikey ${2:-}" ;;
  esac
  ;;

config)
  case "${2:-get}" in
    get)             _api "$BASE/System/Configuration" | jq . ;;
    update)          [ -z "${3:-}" ] && die "Usage: config update <json>"
                     _api_post -d "$3" -X POST "$BASE/System/Configuration" && echo "Config updated" ;;
    metadata-savers) _api "$BASE/System/Configuration/MetadataSavers" | jq . ;;
    *) die "Unknown: config ${2:-}" ;;
  esac
  ;;

*) die "Unknown command: $1. Run with 'help' for usage." ;;
esac
