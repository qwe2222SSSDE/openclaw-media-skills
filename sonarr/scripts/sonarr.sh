#!/usr/bin/env bash
# Sonarr API helper script
# Usage: bash sonarr.sh <command> [args...]
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

check_env() {
  [ -z "${SONARR_URL:-}" ] && die "Set SONARR_URL (e.g. http://nas:8989)"
  [ -z "${SONARR_API_KEY:-}" ] && die "Set SONARR_API_KEY"
}

case "${1:-help}" in
  help|--help|-h)
    echo "Usage: bash sonarr.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  series list                    List all monitored series"
    echo "  series lookup <name>           Search Sonarr/TVDB for a series"
    echo "  series add <tvdbId> <rootPath> Add a series (monitored)"
    echo "  series get <seriesId>          Get series details"
    echo "  series search <seriesId>       Trigger manual search for missing"
    echo "  episodes <seriesId>            List episodes for a series"
    echo "  wanted                         List missing/wanted episodes"
    echo "  queue                          Check active download queue"
    echo "  health                         Run system health check"
    echo "  calendar                       Show upcoming episodes (30 days)"
    echo ""
    echo "Env vars: SONARR_URL, SONARR_API_KEY"
    exit 0
    ;;
  series)
    check_env
    API="${SONARR_URL}/api/v3"
    HEADER="X-Api-Key: ${SONARR_API_KEY}"
    case "${2:-list}" in
      list)
        curl -sfH "$HEADER" "$API/series" | jq -r '.[] | "\(.id)\t\(.title)\t\(.status)\t\(.tvdbId)"'
        ;;
      lookup)
        [ -z "${3:-}" ] && die "Usage: series lookup <name>"
        QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${3}'))")
        curl -sfH "$HEADER" "$API/series/lookup?term=$QUERY" | jq -r '.[] | "\(.tvdbId)\t\(.title) (\(.year))\t\(.status)"'
        ;;
      add)
        [ -z "${3:-}" ] && die "Usage: series add <tvdbId> <rootPath> [qualityProfileId]"
        [ -z "${4:-}" ] && die "Usage: series add <tvdbId> <rootPath> [qualityProfileId]"
        TVDB_ID="${3}"
        ROOT_PATH="${4}"
        QUALITY_PROFILE="${5:-1}"
        SERIES_JSON=$(curl -sfH "$HEADER" "$API/series/lookup?term=tvdb:$TVDB_ID" | jq '.[0]')
        [ "$SERIES_JSON" = "null" ] && die "Series not found for tvdbId=$TVDB_ID"
        PAYLOAD=$(echo "$SERIES_JSON" | jq --arg rp "$ROOT_PATH" --argjson qp "$QUALITY_PROFILE" '{
          title: .title,
          tvdbId: .tvdbId,
          qualityProfileId: $qp,
          rootFolderPath: $rp,
          monitored: true,
          seasonFolder: true,
          addOptions: { searchForMissingEpisodes: true }
        }')
        curl -sfH "$HEADER" -H "Content-Type: application/json" -d "$PAYLOAD" -X POST "$API/series" | jq '{id: .id, title: .title, status: .status}'
        ;;
      get)
        [ -z "${3:-}" ] && die "Usage: series get <seriesId>"
        curl -sfH "$HEADER" "$API/series/$3" | jq '{id: .id, title: .title, status: .status, seasons: [.seasons[] | {seasonNumber: .seasonNumber, monitored: .monitored, statistics: .statistics}]}'
        ;;
      search)
        [ -z "${3:-}" ] && die "Usage: series search <seriesId>"
        curl -sfH "$HEADER" -X POST "$API/command" -H "Content-Type: application/json" \
          -d "{\"name\":\"SeriesSearch\",\"seriesId\":$3}" | jq '{id: .id, status: .status}'
        ;;
      *)
        die "Unknown series subcommand: ${2:-}. Use: list|lookup|add|get|search"
        ;;
    esac
    ;;
  episodes)
    check_env
    API="${SONARR_URL}/api/v3"
    HEADER="X-Api-Key: ${SONARR_API_KEY}"
    [ -z "${2:-}" ] && die "Usage: episodes <seriesId>"
    curl -sfH "$HEADER" "$API/episode?seriesId=$2" | jq -r '.[] | "S\(.seasonNumber)E\(.episodeNumber // "?")\t\(.title)\thasFile=\(.hasFile)\tmonitored=\(.monitored)"'
    ;;
  wanted)
    check_env
    API="${SONARR_URL}/api/v3"
    HEADER="X-Api-Key: ${SONARR_API_KEY}"
    curl -sfH "$HEADER" "$API/wanted/missing?sortKey=airDateUtc&sortDir=desc&pageSize=50" | jq -r '.records[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)\t\(.airDate // "TBA")"'
    ;;
  queue)
    check_env
    API="${SONARR_URL}/api/v3"
    HEADER="X-Api-Key: ${SONARR_API_KEY}"
    curl -sfH "$HEADER" "$API/queue" | jq -r '.records[] | "\(.series?.title // "?")\t\(.episode?.title // "?")\t\(.status)\t\(.progress // 0)%"'
    ;;
  health)
    check_env
    API="${SONARR_URL}/api/v3"
    HEADER="X-Api-Key: ${SONARR_API_KEY}"
    curl -sfH "$HEADER" "$API/health" | jq -r '.[] | "\(.type)\t\(.message)"'
    ;;
  calendar)
    check_env
    API="${SONARR_URL}/api/v3"
    HEADER="X-Api-Key: ${SONARR_API_KEY}"
    FROM=$(date -u +%Y-%m-%dT00:00:00Z)
    TO=$(date -u -d "+30 days" +%Y-%m-%dT00:00:00Z 2>/dev/null || date -u -v+30d +%Y-%m-%dT00:00:00Z 2>/dev/null || echo "")
    [ -z "$TO" ] && die "Cannot calculate date +30 days"
    curl -sfH "$HEADER" "$API/calendar?start=$FROM&end=$TO" | jq -r '.[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)\t\(.airDate)"'
    ;;
  *)
    echo "Unknown command: ${1:-}. Run 'bash sonarr.sh help' for usage."
    exit 1
    ;;
esac
