#!/usr/bin/env bash
# Bazarr API helper script
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

check_env() {
  [ -z "${BAZARR_URL:-}" ] && die "Set BAZARR_URL (e.g. http://nas:6767)"
  [ -z "${BAZARR_API_KEY:-}" ] && die "Set BAZARR_API_KEY"
}

case "${1:-help}" in
  help|--help|-h)
    echo "Usage: bash bazarr.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  movies list                     List monitored movies"
    echo "  movies missing                  Movies missing subtitles"
    echo "  series list                     List monitored series"
    echo "  series missing                  Series missing subtitles"
    echo "  search movie <id> [lang]        Search subtitles for a movie"
    echo "  search series <id> [lang]       Search subtitles for an episode"
    echo "  history                         Recent subtitle downloads"
    echo "  providers                       List configured providers"
    echo "  languages                       List wanted languages"
    echo ""
    echo "Env vars: BAZARR_URL, BAZARR_API_KEY"
    echo "Default search language: zh (Chinese)"
    exit 0
    ;;
  movies)
    check_env
    API="${BAZARR_URL}/api"
    case "${2:-list}" in
      list)
        curl -sf "$API/movies?apikey=$BAZARR_API_KEY" | jq -r '.data[] | "\(.radarrId)\t\(.title) (\(.year))\tmissing: \(.missing_subtitles | length)"'
        ;;
      missing)
        curl -sf "$API/movies?apikey=$BAZARR_API_KEY" | jq -r '.data[] | select(.missing_subtitles | length > 0) | "\(.radarrId)\t\(.title) (\(.year))\tmissing: [\(.missing_subtitles | map(.name2) | join(", "))]"'
        ;;
      *)
        die "Unknown movies subcommand: ${2:-}. Use: list|missing"
        ;;
    esac
    ;;
  series)
    check_env
    API="${BAZARR_URL}/api"
    case "${2:-list}" in
      list)
        curl -sf "$API/series?apikey=$BAZARR_API_KEY" | jq -r '.data[] | "\(.sonarrId)\t\(.title)\tmissing: \(.missing_subtitles | length)"'
        ;;
      missing)
        curl -sf "$API/series?apikey=$BAZARR_API_KEY" | jq -r '.data[] | select(.missing_subtitles | length > 0) | "\(.sonarrId)\t\(.title)\tmissing: [\(.missing_subtitles | map(.name2) | join(", "))]"'
        ;;
      *)
        die "Unknown series subcommand: ${2:-}. Use: list|missing"
        ;;
    esac
    ;;
  search)
    check_env
    API="${BAZARR_URL}/api"
    case "${2:-movie}" in
      movie)
        [ -z "${3:-}" ] && die "Usage: search movie <radarrId> [language]"
        LANG_CODE="${4:-zh}"
        curl -sf -X POST "$API/movies/subtitles?apikey=$BAZARR_API_KEY" \
          -H "Content-Type: application/json" \
          -d "{\"radarrId\":$3,\"language\":\"$LANG_CODE\"}" | jq .
        echo "Search triggered for movie $3 in $LANG_CODE"
        ;;
      series)
        [ -z "${3:-}" ] && die "Usage: search series <episodeId> [language]"
        LANG_CODE="${4:-zh}"
        curl -sf -X POST "$API/episodes/subtitles?apikey=$BAZARR_API_KEY" \
          -H "Content-Type: application/json" \
          -d "{\"sonarrId\":$3,\"language\":\"$LANG_CODE\"}" | jq .
        echo "Search triggered for episode $3 in $LANG_CODE"
        ;;
      *)
        die "Unknown search subcommand: ${2:-}. Use: movie|series"
        ;;
    esac
    ;;
  history)
    check_env
    API="${BAZARR_URL}/api"
    curl -sf "$API/history?apikey=$BAZARR_API_KEY" | jq -r '.data[:20][] | "\(.timestamp // "?")\t\(.media?.title // "?")\t\(.language)\t\(.provider)\t\(.action)"'
    ;;
  providers)
    check_env
    API="${BAZARR_URL}/api"
    curl -sf "$API/providers?apikey=$BAZARR_API_KEY" | jq -r '.[] | "\(.name)\tenabled=\(.enabled)\t\(.type)"'
    ;;
  languages)
    check_env
    API="${BAZARR_URL}/api"
    curl -sf "$API/languages?apikey=$BAZARR_API_KEY" | jq -r '.[] | "\(.code2)\t\(.name)"'
    ;;
  *)
    echo "Unknown command: ${1:-}. Run 'bash bazarr.sh help' for usage."
    exit 1
    ;;
esac
