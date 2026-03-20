#!/usr/bin/env bash
# Radarr API helper script
set -euo pipefail

: "${RADARR_URL:?Set RADARR_URL (e.g. http://nas:7878)}"
: "${RADARR_API_KEY:?Set RADARR_API_KEY}"

API="${RADARR_URL}/api/v3"
HEADER="X-Api-Key: ${RADARR_API_KEY}"

die() { echo "ERROR: $*" >&2; exit 1; }

case "${1:-help}" in
  movie)
    case "${2:-list}" in
      list)
        curl -sH "$HEADER" "$API/movie" | jq -r '.[] | "\(.id)\t\(.title) (\(.year))\t\(.status)\t\(.tmdbId)"'
        ;;
      lookup)
        [ -z "${3:-}" ] && die "Usage: movie lookup <name>"
        QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${3}'))")
        curl -sH "$HEADER" "$API/movie/lookup?term=$QUERY" | jq -r '.[] | "\(.tmdbId)\t\(.title) (\(.year))\t\(.status // "available")"'
        ;;
      add)
        [ -z "${3:-}" ] && die "Usage: movie add <tmdbId> <rootPath> [qualityProfileId]"
        [ -z "${4:-}" ] && die "Usage: movie add <tmdbId> <rootPath> [qualityProfileId]"
        TMDB_ID="${3}"
        ROOT_PATH="${4}"
        QUALITY_PROFILE="${5:-1}"
        MOVIE_JSON=$(curl -sH "$HEADER" "$API/movie/lookup?term=tmdb:$TMDB_ID" | jq '.[0]')
        [ "$MOVIE_JSON" = "null" ] && die "Movie not found for tmdbId=$TMDB_ID"
        PAYLOAD=$(echo "$MOVIE_JSON" | jq --arg rp "$ROOT_PATH" --argjson qp "$QUALITY_PROFILE" '{
          title: .title,
          tmdbId: .tmdbId,
          qualityProfileId: $qp,
          rootFolderPath: $rp,
          monitored: true,
          addOptions: { searchForMovie: true }
        }')
        curl -sH "$HEADER" -H "Content-Type: application/json" -d "$PAYLOAD" -X POST "$API/movie" | jq '{id: .id, title: .title, status: .status}'
        ;;
      get)
        [ -z "${3:-}" ] && die "Usage: movie get <movieId>"
        curl -sH "$HEADER" "$API/movie/$3" | jq '{id: .id, title: .title, year: .year, status: .status, hasFile: .hasFile, sizeOnDisk: .sizeOnDisk}'
        ;;
      search)
        [ -z "${3:-}" ] && die "Usage: movie search <movieId>"
        curl -sH "$HEADER" -X POST "$API/command" -H "Content-Type: application/json" \
          -d "{\"name\":\"MoviesSearch\",\"movieIds\":[$3]}" | jq '{id: .id, status: .status}'
        ;;
      *)
        die "Unknown movie subcommand: $2. Use: list|lookup|add|get|search"
        ;;
    esac
    ;;
  wanted)
    curl -sH "$HEADER" "$API/wanted/missing?sortKey=releaseDate&sortDir=desc&pageSize=50" | jq -r '.records[] | "\(.title) (\(.year))\t\(.releaseDate // "TBA")"'
    ;;
  queue)
    curl -sH "$HEADER" "$API/queue" | jq -r '.records[] | "\(.movie?.title // "?")\t\(.status)\t\(.progress // 0)%"'
    ;;
  health)
    curl -sH "$HEADER" "$API/health" | jq -r '.[] | "\(.type)\t\(.message)"'
    ;;
  calendar)
    FROM=$(date -u +%Y-%m-%dT00:00:00Z)
    TO=$(date -u -d "+30 days" +%Y-%m-%dT00:00:00Z 2>/dev/null || date -u -v+30d +%Y-%m-%dT00:00:00Z)
    curl -sH "$HEADER" "$API/calendar?start=$FROM&end=$TO" | jq -r '.[] | "\(.title) (\(.year))\t\(.digitalRelease // .physicalRelease // "TBA")"'
    ;;
  help|*)
    echo "Usage: bash radarr.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  movie list|lookup|add|get|search"
    echo "  wanted"
    echo "  queue"
    echo "  health"
    echo "  calendar"
    ;;
esac
