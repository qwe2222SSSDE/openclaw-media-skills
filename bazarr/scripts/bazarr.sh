#!/usr/bin/env bash
# Bazarr API helper script
set -euo pipefail

: "${BAZARR_URL:?Set BAZARR_URL (e.g. http://nas:6767)}"
: "${BAZARR_API_KEY:?Set BAZARR_API_KEY}"

API="${BAZARR_URL}/api"
HEADER="X-API-KEY: ${BAZARR_API_KEY}"

die() { echo "ERROR: $*" >&2; exit 1; }

case "${1:-help}" in
  movies)
    case "${2:-list}" in
      list)
        curl -sH "$HEADER" "$API/movies?apikey=$BAZARR_API_KEY" | jq -r '.data[] | "\(.radarrId)\t\(.title) (\(.year))\tsubtitles: \(.missing_subtitles | length) missing"'
        ;;
      missing)
        curl -sH "$HEADER" "$API/movies?apikey=$BAZARR_API_KEY" | jq -r '.data[] | select(.missing_subtitles | length > 0) | "\(.radarrId)\t\(.title) (\(.year))\tmissing: [.missing_subtitles[].name2] | join(", ")"'
        ;;
      *)
        die "Unknown movies subcommand: $2. Use: list|missing"
        ;;
    esac
    ;;
  series)
    case "${2:-list}" in
      list)
        curl -sH "$HEADER" "$API/series?apikey=$BAZARR_API_KEY" | jq -r '.data[] | "\(.sonarrId)\t\(.title)\tsubtitles: \(.missing_subtitles | length) missing"'
        ;;
      missing)
        curl -sH "$HEADER" "$API/series?apikey=$BAZARR_API_KEY" | jq -r '.data[] | select(.missing_subtitles | length > 0) | "\(.sonarrId)\t\(.title)\tmissing: [.missing_subtitles[].name2] | join(", ")"'
        ;;
      *)
        die "Unknown series subcommand: $2. Use: list|missing"
        ;;
    esac
    ;;
  search)
    case "${2:-movie}" in
      movie)
        [ -z "${3:-}" ] && die "Usage: search movie <radarrId> [language]"
        LANG_CODE="${4:-zh}"
        curl -sH "$HEADER" -X POST "$API/movies/subtitles?apikey=$BAZARR_API_KEY" \
          -H "Content-Type: application/json" \
          -d "{\"radarrId\":$3,\"language\":\"$LANG_CODE\"}" | jq '.'
        echo "Search triggered for movie $3 in $LANG_CODE"
        ;;
      series)
        [ -z "${3:-}" ] && die "Usage: search series <episodeId> [language]"
        LANG_CODE="${4:-zh}"
        curl -sH "$HEADER" -X POST "$API/episodes/subtitles?apikey=$BAZARR_API_KEY" \
          -H "Content-Type: application/json" \
          -d "{\"sonarrId\":$3,\"language\":\"$LANG_CODE\"}" | jq '.'
        echo "Search triggered for episode $3 in $LANG_CODE"
        ;;
      *)
        die "Unknown search subcommand: $2. Use: movie|series"
        ;;
    esac
    ;;
  history)
    curl -sH "$HEADER" "$API/history?apikey=$BAZARR_API_KEY" | jq -r '.data[] | "\(.timestamp)\t\(.media?.title // "?")\t\(.language)\t\(.provider)\t\(.action)"'
    ;;
  providers)
    curl -sH "$HEADER" "$API/providers?apikey=$BAZARR_API_KEY" | jq -r '.[] | "\(.name)\t\(.enabled)\t\(.type)"'
    ;;
  languages)
    curl -sH "$HEADER" "$API/languages?apikey=$BAZARR_API_KEY" | jq -r '.[] | "\(.code2)\t\(.name)"'
    ;;
  help|*)
    echo "Usage: bash bazarr.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  movies list|missing"
    echo "  series list|missing"
    echo "  search movie <id> [lang]"
    echo "  search series <id> [lang]"
    echo "  history"
    echo "  providers"
    echo "  languages"
    ;;
esac
