#!/usr/bin/env bash
# Sonarr API helper script
# Usage: bash sonarr.sh <command> [args...]
set -euo pipefail

: "${SONARR_URL:?Set SONARR_URL (e.g. http://nas:8989)}"
: "${SONARR_API_KEY:?Set SONARR_API_KEY}"

API="${SONARR_URL}/api/v3"
HEADER="X-Api-Key: ${SONARR_API_KEY}"

die() { echo "ERROR: $*" >&2; exit 1; }

case "${1:-help}" in
  series)
    case "${2:-list}" in
      list)
        curl -sH "$HEADER" "$API/series" | jq -r '.[] | "\(.id)\t\(.title)\t\(.status)\t\(.tvdbId)"'
        ;;
      lookup)
        [ -z "${3:-}" ] && die "Usage: series lookup <name>"
        QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${3}'))")
        curl -sH "$HEADER" "$API/series/lookup?term=$QUERY" | jq -r '.[] | "\(.tvdbId)\t\(.title) (\(.year))\t\(.status)"'
        ;;
      add)
        [ -z "${3:-}" ] && die "Usage: series add <tvdbId> <rootPath> [qualityProfileId]"
        [ -z "${4:-}" ] && die "Usage: series add <tvdbId> <rootPath> [qualityProfileId]"
        TVDB_ID="${3}"
        ROOT_PATH="${4}"
        QUALITY_PROFILE="${5:-1}"  # default: profile ID 1
        # Fetch series info from lookup
        SERIES_JSON=$(curl -sH "$HEADER" "$API/series/lookup?term=tvdb:$TVDB_ID" | jq '.[0]')
        [ "$SERIES_JSON" = "null" ] && die "Series not found for tvdbId=$TVDB_ID"
        # Build add payload
        PAYLOAD=$(echo "$SERIES_JSON" | jq --arg rp "$ROOT_PATH" --argjson qp "$QUALITY_PROFILE" '{
          title: .title,
          tvdbId: .tvdbId,
          qualityProfileId: $qp,
          rootFolderPath: $rp,
          monitored: true,
          seasonFolder: true,
          addOptions: { searchForMissingEpisodes: true }
        }')
        curl -sH "$HEADER" -H "Content-Type: application/json" -d "$PAYLOAD" -X POST "$API/series" | jq '{id: .id, title: .title, status: .status}'
        ;;
      get)
        [ -z "${3:-}" ] && die "Usage: series get <seriesId>"
        curl -sH "$HEADER" "$API/series/$3" | jq '{id: .id, title: .title, status: .status, seasons: [.seasons[] | {seasonNumber: .seasonNumber, monitored: .monitored, statistics: .statistics}]}'
        ;;
      search)
        [ -z "${3:-}" ] && die "Usage: series search <seriesId>"
        curl -sH "$HEADER" -X POST "$API/command" -H "Content-Type: application/json" \
          -d "{\"name\":\"SeriesSearch\",\"seriesId\":$3}" | jq '{id: .id, status: .status}'
        ;;
      *)
        die "Unknown series subcommand: $2. Use: list|lookup|add|get|search"
        ;;
    esac
    ;;
  episodes)
    [ -z "${2:-}" ] && die "Usage: episodes <seriesId>"
    curl -sH "$HEADER" "$API/episode?seriesId=$2" | jq -r '.[] | "\(.seasonNumber)E\(.episodeNumber // "?")\t\(.title)\t\(.hasFile)\t\(.monitored)"'
    ;;
  wanted)
    curl -sH "$HEADER" "$API/wanted/missing?sortKey=airDateUtc&sortDir=desc&pageSize=50" | jq -r '.records[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)\t\(.airDate // "TBA")"'
    ;;
  queue)
    curl -sH "$HEADER" "$API/queue" | jq -r '.records[] | "\(.series?.title // "?")\t\(.episode?.title // "?")\t\(.status)\t\(.progress // 0)%"'
    ;;
  health)
    curl -sH "$HEADER" "$API/health" | jq -r '.[] | "\(.type)\t\(.message)"'
    ;;
  calendar)
    FROM=$(date -u +%Y-%m-%dT00:00:00Z)
    TO=$(date -u -d "+30 days" +%Y-%m-%dT00:00:00Z 2>/dev/null || date -u -v+30d +%Y-%m-%dT00:00:00Z)
    curl -sH "$HEADER" "$API/calendar?start=$FROM&end=$TO" | jq -r '.[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)\t\(.airDate)"'
    ;;
  help|*)
    echo "Usage: bash sonarr.sh <command> [args]"
    echo ""
    echo "Commands:"
    echo "  series list|lookup|add|get|search"
    echo "  episodes <seriesId>"
    echo "  wanted"
    echo "  queue"
    echo "  health"
    echo "  calendar"
    ;;
esac
