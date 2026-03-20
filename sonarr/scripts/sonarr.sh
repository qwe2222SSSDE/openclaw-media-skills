#!/usr/bin/env bash
# Sonarr API v3/v4 wrapper — full endpoint coverage
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }
need_jq() { command -v jq &>/dev/null || die "jq required"; }

check_env() {
  [ -z "${SONARR_URL:-}" ] && die "Set SONARR_URL (e.g. http://nas:8989)"
  [ -z "${SONARR_API_KEY:-}" ] && die "Set SONARR_API_KEY"
  need_jq
}

_api() {
  curl -sfH "X-Api-Key: ${SONARR_API_KEY}" "$@"
}

_api_post() {
  curl -sfH "X-Api-Key: ${SONARR_API_KEY}" -H "Content-Type: application/json" "$@"
}

_urlencode() {
  python3 -c "import urllib.parse; print(urllib.parse.quote('$1'))"
}

case "${1:-help}" in
  help|--help|-h) cat <<'EOF'
Usage: sonarr.sh <command> [args...]

SERIES
  series list                           List all series
  series lookup <name>                  Search TVDB
  series get <id>                       Series details
  series add <tvdbId> <rootPath> [qp]   Add series
  series update <id> <json>             Update series
  series delete <id> [deleteFiles]      Delete series
  series search <id>                    Search all missing

EPISODES
  episodes list <seriesId>              Episodes for series
  episodes get <id>                     Episode details
  episodes update <id> <bool>           Toggle monitoring
  episodes bulk <json>                  Bulk update
  episodefiles list <seriesId>          Files for series
  episodefiles get <id>                 File details
  episodefiles delete <id>              Delete file

SEARCH
  search series <id>                    Search all missing
  search episode <id>                   Search one episode
  search season <seriesId> <num>        Search a season
  search wanted                         Search all wanted

QUEUE
  queue                                 List queue
  queue get <id>                        Queue item
  queue delete <id> [rmClient]          Remove from queue
  queue grab <id>                       Grab item

CALENDAR & WANTED
  calendar [days=30]                    Upcoming episodes
  wanted missing [page] [size]          Missing episodes
  wanted cutoff [page] [size]           Below cutoff

HISTORY
  history [page] [size]                 Download history
  history since <date>                  Since date
  history series <id>                   For a series

SYSTEM
  status                                Version/build info
  health                                Health checks
  logs [page] [size]                    System logs

CONFIG
  rootfolder list                       Root folders
  qualityprofile list                   Quality profiles
  qualitydefinition list                Quality definitions
  languageprofile list                  Language profiles
  customformat list                     Custom formats
  indexer list                          Indexers
  downloadclient list                   Download clients
  notification list                     Notification agents
  importlist list                       Import lists
  tag list                              Tags

COMMANDS
  command refresh <seriesId>            Refresh metadata
  command rescan <seriesId>             Rescan disk
  command rss                           Trigger RSS sync
  command rename <seriesId> [files]     Rename files
  command backup [type]                 Create backup
  command import <path>                 Import from folder

PARSE
  parse "<title>"                       Parse release title
EOF
    exit 0
    ;;
esac

check_env
API="${SONARR_URL}/api/v3"

case "${1:-}" in

# ===== SERIES =====
series)
  case "${2:-list}" in
    list)
      _api "$API/series" | jq -r '.[] | "\(.id)\t\(.title)\t\(.status)\t\(.path)\t\(.tvdbId)"'
      ;;
    lookup)
      [ -z "${3:-}" ] && die "Usage: series lookup <name>"
      Q=$(_urlencode "$3")
      _api "$API/series/lookup?term=$Q" | jq -r '.[] | "\(.tvdbId)\t\(.title) (\(.year))\t\(.status // "?")\tnetwork=\(.network // "?")"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: series get <id>"
      _api "$API/series/$3" | jq .
      ;;
    add)
      [ -z "${3:-}" ] && die "Usage: series add <tvdbId> <rootPath> [qualityProfileId]"
      [ -z "${4:-}" ] && die "Usage: series add <tvdbId> <rootPath> [qualityProfileId]"
      SJ=$(_api "$API/series/lookup?term=tvdb:$3" | jq '.[0]')
      [ "$SJ" = "null" ] && die "Not found: tvdbId=$3"
      QP="${5:-1}"
      PAYLOAD=$(echo "$SJ" | jq --arg rp "$4" --argjson qp "$QP" \
        '{title:.title,tvdbId:.tvdbId,qualityProfileId:$qp,rootFolderPath:$rp,monitored:true,seasonFolder:true,addOptions:{searchForMissingEpisodes:true}}')
      _api_post -d "$PAYLOAD" -X POST "$API/series" | jq '{id:.id,title:.title,status:.status}'
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: series update <id> <json>"
      EXISTING=$(_api "$API/series/$3") || die "Series $3 not found"
      UPDATED=$(echo "$EXISTING" | jq --argjson patch "$4" '. * $patch')
      _api_post -d "$UPDATED" -X PUT "$API/series/$3" | jq '{id:.id,title:.title}'
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: series delete <id> [deleteFiles=true|false]"
      DF="${4:-false}"
      _api -X DELETE "$API/series/$3?deleteFiles=$DF" && echo "Deleted series $3 (files=$DF)"
      ;;
    search)
      [ -z "${3:-}" ] && die "Usage: series search <id>"
      _api_post -d "{\"name\":\"SeriesSearch\",\"seriesId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    *) die "Unknown: series ${2:-}" ;;
  esac
  ;;

# ===== EPISODES =====
episodes)
  case "${2:-list}" in
    list)
      [ -z "${3:-}" ] && die "Usage: episodes list <seriesId>"
      _api "$API/episode?seriesId=$3" | jq -r '.[] | "S\(.seasonNumber)E\(.episodeNumber)\t\(.title)\thasFile=\(.hasFile)\tmonitored=\(.monitored)"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: episodes get <id>"
      _api "$API/episode/$3" | jq .
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: episodes update <id> <true|false>"
      [ -z "${4:-}" ] && die "Usage: episodes update <id> <true|false>"
      EP=$(_api "$API/episode/$3") || die "Episode $3 not found"
      echo "$EP" | jq --argjson m "$4" '.monitored=$m' | _api_post -d @- -X PUT "$API/episode/$3" | jq '{id:.id,monitored:.monitored}'
      ;;
    bulk)
      [ -z "${3:-}" ] && die "Usage: episodes bulk <json_array>"
      _api_post -d "$3" -X PUT "$API/episode" | jq 'length' | xargs -I{} echo "Updated {} episodes"
      ;;
    *) die "Unknown: episodes ${2:-}" ;;
  esac
  ;;

# ===== EPISODE FILES =====
episodefiles)
  case "${2:-list}" in
    list)
      [ -z "${3:-}" ] && die "Usage: episodefiles list <seriesId>"
      _api "$API/episodefile?seriesId=$3" | jq -r '.[] | "\(.id)\tS\(.seasonNumber)\t\(.relativePath)\t\(.quality.quality.name)\t\(.size / 1048576 | round)MB"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: episodefiles get <id>"
      _api "$API/episodefile/$3" | jq .
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: episodefiles delete <id>"
      _api -X DELETE "$API/episodefile/$3" && echo "Deleted episode file $3"
      ;;
    *) die "Unknown: episodefiles ${2:-}" ;;
  esac
  ;;

# ===== SEARCH =====
search)
  case "${2:-series}" in
    series)
      [ -z "${3:-}" ] && die "Usage: search series <seriesId>"
      _api_post -d "{\"name\":\"SeriesSearch\",\"seriesId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    episode)
      [ -z "${3:-}" ] && die "Usage: search episode <episodeId>"
      _api_post -d "{\"name\":\"EpisodeSearch\",\"episodeIds\":[$3]}" -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    season)
      [ -z "${3:-}" ] && die "Usage: search season <seriesId> <seasonNumber>"
      [ -z "${4:-}" ] && die "Usage: search season <seriesId> <seasonNumber>"
      _api_post -d "{\"name\":\"SeasonSearch\",\"seriesId\":$3,\"seasonNumber\":$4}" -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    wanted)
      _api_post -d '{"name":"MissingEpisodeSearch"}' -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    *) die "Unknown: search ${2:-}" ;;
  esac
  ;;

# ===== QUEUE =====
queue)
  case "${2:-list}" in
    list|"")
      _api "$API/queue" | jq -r '.records[] | "\(.id)\t\(.series?.title // "?")\t\(.episode?.title // "?")\t\(.status)\t\(.progress // 0)%"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: queue get <id>"
      _api "$API/queue/$3" | jq .
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: queue delete <id> [removeFromClient]"
      RM="${4:-false}"
      _api -X DELETE "$API/queue/$3?removeFromClient=$RM" && echo "Removed queue item $3"
      ;;
    grab)
      [ -z "${3:-}" ] && die "Usage: queue grab <id>"
      _api_post -X POST "$API/queue/grab/$3" && echo "Grabbed $3"
      ;;
    *) die "Unknown: queue ${2:-}" ;;
  esac
  ;;

# ===== CALENDAR =====
calendar)
  DAYS="${2:-30}"
  FROM=$(date -u +%Y-%m-%dT00:00:00Z)
  TO=$(date -u -d "+${DAYS} days" +%Y-%m-%dT00:00:00Z 2>/dev/null || date -u -v+${DAYS}d +%Y-%m-%dT00:00:00Z 2>/dev/null)
  [ -z "$TO" ] && die "Cannot calculate date"
  _api "$API/calendar?start=$FROM&end=$TO" | jq -r '.[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)\t\(.airDate)"'
  ;;

# ===== WANTED =====
wanted)
  case "${2:-missing}" in
    missing)
      P="${3:-1}" S="${4:-50}"
      _api "$API/wanted/missing?page=$P&pageSize=$S&sortKey=airDateUtc&sortDir=desc" | jq -r '.records[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)\t\(.airDate // "TBA")"'
      ;;
    cutoff)
      P="${3:-1}" S="${4:-50}"
      _api "$API/wanted/cutoff?page=$P&pageSize=$S&sortKey=airDateUtc&sortDir=desc" | jq -r '.records[] | "\(.series.title)\tS\(.seasonNumber)E\(.episodeNumber)\t\(.title)"'
      ;;
    *) die "Unknown: wanted ${2:-}" ;;
  esac
  ;;

# ===== HISTORY =====
history)
  case "${2:-list}" in
    list|"")
      P="${3:-1}" S="${4:-20}"
      _api "$API/history?page=$P&pageSize=$S" | jq -r '.records[] | "\(.date)\t\(.eventType)\t\(.series?.title // "?")\t\(.episode?.title // "?")\t\(.data?.sourceTitle // "?")"'
      ;;
    since)
      [ -z "${3:-}" ] && die "Usage: history since <date>"
      _api "$API/history/since?date=$3" | jq -r '.records[] | "\(.date)\t\(.eventType)\t\(.series?.title // "?")\t\(.episode?.title // "?")"'
      ;;
    series)
      [ -z "${3:-}" ] && die "Usage: history series <seriesId>"
      _api "$API/history/series?seriesId=$3" | jq -r '.records[] | "\(.date)\t\(.eventType)\t\(.episode?.title // "?")"'
      ;;
    *) die "Unknown: history ${2:-}" ;;
  esac
  ;;

# ===== SYSTEM =====
status) _api "$API/system/status" | jq . ;;
health) _api "$API/health" | jq -r '.[] | "\(.type)\t\(.message)"' ;;
logs)
  P="${2:-1}" S="${3:-20}"
  _api "$API/log?page=$P&pageSize=$S" | jq -r '.records[] | "\(.time)\t\(.level)\t\(.message)"'
  ;;

# ===== CONFIG =====
rootfolder)       _api "$API/rootfolder" | jq -r '.[] | "\(.id)\t\(.path)\t\(.freeSpace / 1073741824 | round)GB free"' ;;
qualityprofile)   _api "$API/qualityprofile" | jq -r '.[] | "\(.id)\t\(.name)\t\(.cutoff.name)"' ;;
qualitydefinition) _api "$API/qualitydefinition" | jq -r '.[] | "\(.id)\t\(.quality.name)\t\(.title)"' ;;
languageprofile)  _api "$API/languageprofile" | jq -r '.[] | "\(.id)\t\(.name)"' 2>/dev/null || echo "N/A (v4 uses custom formats)" ;;
customformat)     _api "$API/customformat" | jq -r '.[] | "\(.id)\t\(.name)"' ;;
indexer)          _api "$API/indexer" | jq -r '.[] | "\(.id)\t\(.name)\t\(.protocol)\t\(.enableRss)"' ;;
downloadclient)   _api "$API/downloadclient" | jq -r '.[] | "\(.id)\t\(.name)\t\(.implementation)"' ;;
notification)     _api "$API/notification" | jq -r '.[] | "\(.id)\t\(.name)\t\(.implementation)"' ;;
importlist)       _api "$API/importlist" | jq -r '.[] | "\(.id)\t\(.name)\t\(.implementation)"' ;;
tag)              _api "$API/tag" | jq -r '.[] | "\(.id)\t\(.label)"' ;;

# ===== COMMANDS =====
command)
  case "${2:-help}" in
    refresh)  [ -z "${3:-}" ] && die "Usage: command refresh <seriesId>"
              _api_post -d "{\"name\":\"RefreshSeries\",\"seriesId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    rescan)   [ -z "${3:-}" ] && die "Usage: command rescan <seriesId>"
              _api_post -d "{\"name\":\"RescanSeries\",\"seriesId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    rss)      _api_post -d '{"name":"RssSync"}' -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    rename)   [ -z "${3:-}" ] && die "Usage: command rename <seriesId> [fileIds]"
              FILES="${4:-[]}"
              _api_post -d "{\"name\":\"RenameFiles\",\"seriesId\":$3,\"files\":$FILES}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    backup)   TYPE="${3:-manual}"
              _api_post -d "{\"name\":\"Backup\",\"type\":\"$TYPE\"}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    import)   [ -z "${3:-}" ] && die "Usage: command import <path>"
              _api_post -d "{\"name\":\"DownloadedEpisodesScan\",\"path\":\"$3\"}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    *) echo "Commands: refresh|rescan|rss|rename|backup|import" ;;
  esac
  ;;

# ===== PARSE =====
parse)
  [ -z "${2:-}" ] && die "Usage: parse <title>"
  Q=$(_urlencode "$2")
  _api "$API/parse?title=$Q" | jq .
  ;;

*) die "Unknown command: $1. Run with 'help' for usage." ;;
esac
