#!/usr/bin/env bash
# Radarr API helper script
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

check_env() {
  [ -z "${RADARR_URL:-}" ] && die "Set RADARR_URL (e.g. http://nas:7878)"
  [ -z "${RADARR_API_KEY:-}" ] && die "Set RADARR_API_KEY"
}

case "${1:-help}" in
  help|--help|-h)
    echo "Usage: bash radarr.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  movie list                     List all monitored movies"
    echo "  movie lookup <name>            Search for a movie"
    echo "  movie add <tmdbId> <rootPath>  Add a movie (monitored)"
    echo "  movie get <movieId>            Get movie details"
    echo "  movie search <movieId>         Trigger manual search"
    echo "  wanted                         List missing movies"
    echo "  queue                          Check active download queue"
    echo "  health                         System health check"
    echo "  calendar                       Upcoming releases (30 days)"
    echo ""
    echo "Env vars: RADARR_URL, RADARR_API_KEY"
    exit 0
    ;;
  movie)
    check_env
    API="${RADARR_URL}/api/v3"
    HEADER="X-Api-Key: ${RADARR_API_KEY}"
    case "${2:-list}" in
      list)
        curl -sfH "$HEADER" "$API/movie" | jq -r '.[] | "\(.id)\t\(.title) (\(.year))\t\(.status)\t\(.tmdbId)"'
        ;;
      lookup)
        [ -z "${3:-}" ] && die "Usage: movie lookup <name>"
        QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${3}'))")
        curl -sfH "$HEADER" "$API/movie/lookup?term=$QUERY" | jq -r '.[] | "\(.tmdbId)\t\(.title) (\(.year))\t\(.status // "available")"'
        ;;
      add)
        [ -z "${3:-}" ] && die "Usage: movie add <tmdbId> <rootPath> [qualityProfileId]"
        [ -z "${4:-}" ] && die "Usage: movie add <tmdbId> <rootPath> [qualityProfileId]"
        TMDB_ID="${3}"
        ROOT_PATH="${4}"
        QUALITY_PROFILE="${5:-1}"
        MOVIE_JSON=$(curl -sfH "$HEADER" "$API/movie/lookup?term=tmdb:$TMDB_ID" | jq '.[0]')
        [ "$MOVIE_JSON" = "null" ] && die "Movie not found for tmdbId=$TMDB_ID"
        PAYLOAD=$(echo "$MOVIE_JSON" | jq --arg rp "$ROOT_PATH" --argjson qp "$QUALITY_PROFILE" '{
          title: .title,
          tmdbId: .tmdbId,
          qualityProfileId: $qp,
          rootFolderPath: $rp,
          monitored: true,
          addOptions: { searchForMovie: true }
        }')
        curl -sfH "$HEADER" -H "Content-Type: application/json" -d "$PAYLOAD" -X POST "$API/movie" | jq '{id: .id, title: .title, status: .status}'
        ;;
      get)
        [ -z "${3:-}" ] && die "Usage: movie get <movieId>"
        curl -sfH "$HEADER" "$API/movie/$3" | jq '{id: .id, title: .title, year: .year, status: .status, hasFile: .hasFile, sizeOnDisk: .sizeOnDisk}'
        ;;
      search)
        [ -z "${3:-}" ] && die "Usage: movie search <movieId>"
        curl -sfH "$HEADER" -X POST "$API/command" -H "Content-Type: application/json" \
          -d "{\"name\":\"MoviesSearch\",\"movieIds\":[$3]}" | jq '{id: .id, status: .status}'
        ;;
      *)
        die "Unknown movie subcommand: ${2:-}. Use: list|lookup|add|get|search"
        ;;
    esac
    ;;
  wanted)
    check_env
    API="${RADARR_URL}/api/v3"
    HEADER="X-Api-Key: ${RADARR_API_KEY}"
    curl -sfH "$HEADER" "$API/wanted/missing?sortKey=releaseDate&sortDir=desc&pageSize=50" | jq -r '.records[] | "\(.title) (\(.year))\t\(.releaseDate // "TBA")"'
    ;;
  queue)
    check_env
    API="${RADARR_URL}/api/v3"
    HEADER="X-Api-Key: ${RADARR_API_KEY}"
    curl -sfH "$HEADER" "$API/queue" | jq -r '.records[] | "\(.movie?.title // "?")\t\(.status)\t\(.progress // 0)%"'
    ;;
  health)
    check_env
    API="${RADARR_URL}/api/v3"
    HEADER="X-Api-Key: ${RADARR_API_KEY}"
    curl -sfH "$HEADER" "$API/health" | jq -r '.[] | "\(.type)\t\(.message)"'
    ;;
  calendar)
    check_env
    API="${RADARR_URL}/api/v3"
    HEADER="X-Api-Key: ${RADARR_API_KEY}"
    FROM=$(date -u +%Y-%m-%dT00:00:00Z)
    TO=$(date -u -d "+30 days" +%Y-%m-%dT00:00:00Z 2>/dev/null || date -u -v+30d +%Y-%m-%dT00:00:00Z 2>/dev/null || echo "")
    [ -z "$TO" ] && die "Cannot calculate date +30 days"
    curl -sfH "$HEADER" "$API/calendar?start=$FROM&end=$TO" | jq -r '.[] | "\(.title) (\(.year))\t\(.digitalRelease // .physicalRelease // "TBA")"'
    ;;
  *)
    echo "Unknown command: ${1:-}. Run 'bash radarr.sh help' for usage."
    exit 1
    ;;
esac
