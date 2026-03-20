#!/usr/bin/env bash
# Bazarr API v1 wrapper — full endpoint coverage
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }
need_jq() { command -v jq &>/dev/null || die "jq required"; }

check_env() {
  [ -z "${BAZARR_URL:-}" ] && die "Set BAZARR_URL (e.g. http://nas:6767)"
  [ -z "${BAZARR_API_KEY:-}" ] && die "Set BAZARR_API_KEY"
  need_jq
}

_api() { curl -sf "$@"; }
_api_post() { curl -sf -H "Content-Type: application/json" "$@"; }
_ak() { echo "${BAZARR_URL}/api${1}?apikey=${BAZARR_API_KEY}"; }

case "${1:-help}" in
  help|--help|-h) cat <<'EOF'
Usage: bazarr.sh <command> [args...]

SERIES
  series list                              List all series
  series get <id>                          Series details
  series missing                           Series missing subs
  series update <id> <json>                Update series settings

EPISODES
  episodes list <seriesId>                 Episodes with missing subs
  episodes get <id>                        Episode details

MOVIES
  movies list                              List all movies
  movies get <id>                          Movie details
  movies missing                           Movies missing subs
  movies update <id> <json>                Update movie settings

SUBTITLES
  subtitle search movie <id> [lang]        Search subs for movie
  subtitle search series <id> [lang]       Search subs for episode
  subtitle upload movie <id> <lang> <file> Upload subtitle
  subtitle delete movie <id> <lang>        Delete movie subtitle
  subtitle delete series <id> <lang>       Delete episode subtitle

HISTORY
  history [page] [size]                    Download history
  history series <seriesId>                For series
  history movie <radarrId>                 For movie

PROVIDERS
  provider list                            List providers
  provider add <json>                      Add provider
  provider update <id> <json>              Update provider
  provider delete <id>                     Remove provider
  provider test <id>                       Test connection

LANGUAGES
  language list                            Available languages
  language wanted                          Wanted languages

PROFILES
  profile list                             Language profiles
  profile get <id>                         Profile details
  profile add <json>                       Create profile
  profile update <id> <json>               Update profile
  profile delete <id>                      Delete profile

SYSTEM
  status | settings | restart

COMMANDS
  command search-series                    Search all series subs
  command search-movies                    Search all movie subs

Default search language: zh
EOF
    exit 0 ;;
esac

check_env

case "${1:-}" in

series)
  case "${2:-list}" in
    list)
      _api "$(_ak /series)" | jq -r '.data[] | "\(.sonarrId)\t\(.title)\tmissing=\(.missing_subtitles | length)"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: series get <id>"
      _api "$(_ak /series/$3)" | jq .
      ;;
    missing)
      _api "$(_ak /series)" | jq -r '.data[] | select(.missing_subtitles | length > 0) | "\(.sonarrId)\t\(.title)\tmissing: [\(.missing_subtitles | map(.name2) | join(", "))]"'
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: series update <id> <json>"
      _api_post -d "$4" -X PATCH "$(_ak /series/$3)" | jq .
      ;;
    *) die "Unknown: series ${2:-}" ;;
  esac
  ;;

episodes)
  case "${2:-list}" in
    list)
      [ -z "${3:-}" ] && die "Usage: episodes list <seriesId>"
      _api "$(_ak /episodes?seriesid=$3)" | jq -r '.data[] | "S\(.season)E\(.episode)\t\(.title)\tmissing=\(.missing_subtitles | length)"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: episodes get <id>"
      _api "$(_ak /episodes/$3)" | jq .
      ;;
    *) die "Unknown: episodes ${2:-}" ;;
  esac
  ;;

movies)
  case "${2:-list}" in
    list)
      _api "$(_ak /movies)" | jq -r '.data[] | "\(.radarrId)\t\(.title) (\(.year))\tmissing=\(.missing_subtitles | length)"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: movies get <id>"
      _api "$(_ak /movies/$3)" | jq .
      ;;
    missing)
      _api "$(_ak /movies)" | jq -r '.data[] | select(.missing_subtitles | length > 0) | "\(.radarrId)\t\(.title) (\(.year))\tmissing: [\(.missing_subtitles | map(.name2) | join(", "))]"'
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: movies update <id> <json>"
      _api_post -d "$4" -X PATCH "$(_ak /movies/$3)" | jq .
      ;;
    *) die "Unknown: movies ${2:-}" ;;
  esac
  ;;

subtitle)
  case "${2:-search}" in
    search)
      case "${3:-movie}" in
        movie)  [ -z "${4:-}" ] && die "Usage: subtitle search movie <id> [lang]"
                LANG="${5:-zh}"
                _api_post -d "{\"radarrId\":$4,\"language\":\"$LANG\"}" -X POST "$(_ak /movies/subtitles)" | jq .
                echo "Search triggered: movie $4 lang=$LANG" ;;
        series) [ -z "${4:-}" ] && die "Usage: subtitle search series <id> [lang]"
                LANG="${5:-zh}"
                _api_post -d "{\"sonarrId\":$4,\"language\":\"$LANG\"}" -X POST "$(_ak /episodes/subtitles)" | jq .
                echo "Search triggered: episode $4 lang=$LANG" ;;
        *) die "Unknown: search ${3:-}" ;;
      esac
      ;;
    upload)
      case "${3:-movie}" in
        movie) [ -z "${6:-}" ] && die "Usage: subtitle upload movie <id> <lang> <file>"
               curl -sf -X POST "$(_ak /movies/subtitles/$4)" \
                 -F "language=$5" -F "file=@$6" && echo "Uploaded $5 for movie $4" ;;
        series) [ -z "${6:-}" ] && die "Usage: subtitle upload series <id> <lang> <file>"
                curl -sf -X POST "$(_ak /episodes/subtitles/$4)" \
                  -F "language=$5" -F "file=@$6" && echo "Uploaded $5 for episode $4" ;;
        *) die "Unknown: upload ${3:-}" ;;
      esac
      ;;
    delete)
      case "${3:-movie}" in
        movie)  [ -z "${5:-}" ] && die "Usage: subtitle delete movie <id> <lang>"
                curl -sf -X DELETE "$(_ak /movies/subtitles/$4?language=$5)" && echo "Deleted $5 for movie $4" ;;
        series) [ -z "${5:-}" ] && die "Usage: subtitle delete series <id> <lang>"
                curl -sf -X DELETE "$(_ak /episodes/subtitles/$4?language=$5)" && echo "Deleted $5 for episode $4" ;;
        *) die "Unknown: delete ${3:-}" ;;
      esac
      ;;
    *) die "Unknown: subtitle ${2:-}" ;;
  esac
  ;;

history)
  case "${2:-list}" in
    list|"") P="${3:-1}" S="${4:-20}"
             _api "$(_ak /history&page=$P&pageSize=$S)" | jq -r '.data[] | "\(.timestamp // "?")\t\(.media?.title // "?")\t\(.language)\t\(.provider)\t\(.action)"' ;;
    series) [ -z "${3:-}" ] && die "Usage: history series <seriesId>"
            _api "$(_ak /history&seriesid=$3)" | jq -r '.data[] | "\(.timestamp)\t\(.language)\t\(.provider)\t\(.action)"' ;;
    movie) [ -z "${3:-}" ] && die "Usage: history movie <radarrId>"
           _api "$(_ak /history&radarrid=$3)" | jq -r '.data[] | "\(.timestamp)\t\(.language)\t\(.provider)\t\(.action)"' ;;
    *) die "Unknown: history ${2:-}" ;;
  esac
  ;;

provider)
  case "${2:-list}" in
    list)   _api "$(_ak /providers)" | jq -r '.[] | "\(.id)\t\(.name)\tenabled=\(.enabled)\t\(.type)"' ;;
    add)    [ -z "${3:-}" ] && die "Usage: provider add <json>"
            _api_post -d "$3" -X POST "$(_ak /providers)" | jq . ;;
    update) [ -z "${3:-}" ] && die "Usage: provider update <id> <json>"
            [ -z "${4:-}" ] && die "Usage: provider update <id> <json>"
            _api_post -d "$4" -X PUT "$(_ak /providers/$3)" | jq . ;;
    delete) [ -z "${3:-}" ] && die "Usage: provider delete <id>"
            curl -sf -X DELETE "$(_ak /providers/$3)" && echo "Deleted provider $3" ;;
    test)   [ -z "${3:-}" ] && die "Usage: provider test <id>"
            curl -sf -X POST "$(_ak /providers/$3/test)" && echo "Provider $3 OK" || echo "Provider $3 FAILED" ;;
    *) die "Unknown: provider ${2:-}" ;;
  esac
  ;;

language)
  case "${2:-list}" in
    list)   _api "$(_ak /languages)" | jq -r '.[] | "\(.code2)\t\(.name)"' ;;
    wanted) echo "Check profile configuration for wanted languages" ;;
    *) die "Unknown: language ${2:-}" ;;
  esac
  ;;

profile)
  case "${2:-list}" in
    list)   _api "$(_ak /profiles)" | jq -r '.[] | "\(.id)\t\(.name)"' ;;
    get)    [ -z "${3:-}" ] && die "Usage: profile get <id>"
            _api "$(_ak /profiles/$3)" | jq . ;;
    add)    [ -z "${3:-}" ] && die "Usage: profile add <json>"
            _api_post -d "$3" -X POST "$(_ak /profiles)" | jq . ;;
    update) [ -z "${3:-}" ] && die "Usage: profile update <id> <json>"
            [ -z "${4:-}" ] && die "Usage: profile update <id> <json>"
            _api_post -d "$4" -X PUT "$(_ak /profiles/$3)" | jq . ;;
    delete) [ -z "${3:-}" ] && die "Usage: profile delete <id>"
            curl -sf -X DELETE "$(_ak /profiles/$3)" && echo "Deleted profile $3" ;;
    *) die "Unknown: profile ${2:-}" ;;
  esac
  ;;

status)   _api "$(_ak /system/info)" | jq . ;;
settings) _api "$(_ak /system/settings)" | jq . ;;
restart)  curl -sf -X POST "$(_ak /system/restart)" && echo "Restarting Bazarr..." ;;

command)
  case "${2:-help}" in
    search-series) _api_post -X POST "$(_ak /series/search)" && echo "Series subtitle search triggered" ;;
    search-movies) _api_post -X POST "$(_ak /movies/search)" && echo "Movie subtitle search triggered" ;;
    *) echo "Commands: search-series|search-movies" ;;
  esac
  ;;

*) die "Unknown command: $1. Run with 'help' for usage." ;;
esac
