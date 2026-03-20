#!/usr/bin/env bash
# Radarr API v3/v4 wrapper — full endpoint coverage
set -uo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }
need_jq() { command -v jq &>/dev/null || die "jq required"; }

check_env() {
  [ -z "${RADARR_URL:-}" ] && die "Set RADARR_URL (e.g. http://nas:7878)"
  [ -z "${RADARR_API_KEY:-}" ] && die "Set RADARR_API_KEY"
  need_jq
}

_api() { curl -sfH "X-Api-Key: ${RADARR_API_KEY}" "$@"; }
_api_post() { curl -sfH "X-Api-Key: ${RADARR_API_KEY}" -H "Content-Type: application/json" "$@"; }
_urlencode() { python3 -c "import urllib.parse; print(urllib.parse.quote('$1'))"; }

case "${1:-help}" in
  help|--help|-h) cat <<'EOF'
Usage: radarr.sh <command> [args...]

MOVIES
  movie list                                List all movies
  movie lookup <name>                       Search TMDB
  movie get <id>                            Movie details
  movie add <tmdbId> <rootPath> [qp]        Add movie
  movie update <id> <json>                  Update movie
  movie delete <id> [deleteFiles]           Delete movie
  movie search <id>                         Search one movie
  movie search-multiple <id,id,...>         Search multiple

MOVIE FILES
  moviefile list <movieId>                  Files for movie
  moviefile get <id>                        File details
  moviefile delete <id>                     Delete file
  moviefile update <id> <json>              Update file

SEARCH
  search movie <id>                         Search one
  search movies <id,id,...>                 Search multiple
  search wanted                             Search all wanted

QUEUE
  queue                                     List queue
  queue get <id>                            Queue item
  queue delete <id> [rmClient]              Remove
  queue grab <id>                           Grab

CALENDAR & WANTED
  calendar [days=30]                        Upcoming
  wanted missing [page] [size]              Missing
  wanted cutoff [page] [size]               Below cutoff

HISTORY
  history [page] [size]                     Recent
  history since <date>                      Since date
  history movie <id>                        For movie

COLLECTIONS
  collection list                           Collections
  collection get <id>                       Collection details

SYSTEM
  status | health | logs [page] [size]

CONFIG
  rootfolder | qualityprofile | qualitydefinition | customformat
  indexer | downloadclient | notification | importlist | tag

COMMANDS
  command refresh <id> | command rescan <id> | command rss
  command rename <id> [files] | command backup [type]
  command import <path>

PARSE
  parse "<title>"
EOF
    exit 0 ;;
esac

check_env
API="${RADARR_URL}/api/v3"

case "${1:-}" in

movie)
  case "${2:-list}" in
    list)
      _api "$API/movie" | jq -r '.[] | "\(.id)\t\(.title) (\(.year))\t\(.status)\tpath=\(.path)\ttmdb=\(.tmdbId)"'
      ;;
    lookup)
      [ -z "${3:-}" ] && die "Usage: movie lookup <name>"
      Q=$(_urlencode "$3")
      _api "$API/movie/lookup?term=$Q" | jq -r '.[] | "\(.tmdbId)\t\(.title) (\(.year))\t\(.status // "?")\trating=\(.ratings?.tmdb?.value // "?")"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: movie get <id>"
      _api "$API/movie/$3" | jq .
      ;;
    add)
      [ -z "${3:-}" ] && die "Usage: movie add <tmdbId> <rootPath> [qp]"
      [ -z "${4:-}" ] && die "Usage: movie add <tmdbId> <rootPath> [qp]"
      MJ=$(_api "$API/movie/lookup?term=tmdb:$3" | jq '.[0]')
      [ "$MJ" = "null" ] && die "Not found: tmdbId=$3"
      QP="${5:-1}"
      PAYLOAD=$(echo "$MJ" | jq --arg rp "$4" --argjson qp "$QP" \
        '{title:.title,tmdbId:.tmdbId,qualityProfileId:$qp,rootFolderPath:$rp,monitored:true,minimumAvailability:"released",addOptions:{searchForMovie:true}}')
      _api_post -d "$PAYLOAD" -X POST "$API/movie" | jq '{id:.id,title:.title,status:.status}'
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: movie update <id> <json>"
      EXISTING=$(_api "$API/movie/$3") || die "Movie $3 not found"
      echo "$EXISTING" | jq --argjson patch "$4" '. * $patch' | _api_post -d @- -X PUT "$API/movie/$3" | jq '{id:.id,title:.title}'
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: movie delete <id> [deleteFiles=false]"
      DF="${4:-false}"
      _api -X DELETE "$API/movie/$3?deleteFiles=$DF" && echo "Deleted movie $3"
      ;;
    search)
      [ -z "${3:-}" ] && die "Usage: movie search <id>"
      _api_post -d "{\"name\":\"MovieSearch\",\"movieId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    search-multiple)
      [ -z "${3:-}" ] && die "Usage: movie search-multiple <id,id,...>"
      _api_post -d "{\"name\":\"MoviesSearch\",\"movieIds\":[$3]}" -X POST "$API/command" | jq '{id:.id,status:.status}'
      ;;
    *) die "Unknown: movie ${2:-}" ;;
  esac
  ;;

moviefile)
  case "${2:-list}" in
    list)
      [ -z "${3:-}" ] && die "Usage: moviefile list <movieId>"
      _api "$API/moviefile?movieId=$3" | jq -r '.[] | "\(.id)\t\(.relativePath)\t\(.quality.quality.name)\t\(.size / 1048576 | round)MB"'
      ;;
    get)
      [ -z "${3:-}" ] && die "Usage: moviefile get <id>"
      _api "$API/moviefile/$3" | jq .
      ;;
    delete)
      [ -z "${3:-}" ] && die "Usage: moviefile delete <id>"
      _api -X DELETE "$API/moviefile/$3" && echo "Deleted movie file $3"
      ;;
    update)
      [ -z "${3:-}" ] && die "Usage: moviefile update <id> <json>"
      EXISTING=$(_api "$API/moviefile/$3") || die "Not found"
      echo "$EXISTING" | jq --argjson patch "$4" '. * $patch' | _api_post -d @- -X PUT "$API/moviefile/$3" | jq '{id:.id}'
      ;;
    *) die "Unknown: moviefile ${2:-}" ;;
  esac
  ;;

search)
  case "${2:-movie}" in
    movie) [ -z "${3:-}" ] && die "Usage: search movie <id>"
           _api_post -d "{\"name\":\"MovieSearch\",\"movieId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    movies) [ -z "${3:-}" ] && die "Usage: search movies <id,id,...>"
            _api_post -d "{\"name\":\"MoviesSearch\",\"movieIds\":[$3]}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    wanted) _api_post -d '{"name":"MissingMovieSearch"}' -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    *) die "Unknown: search ${2:-}" ;;
  esac
  ;;

queue)
  case "${2:-list}" in
    list|"") _api "$API/queue" | jq -r '.records[] | "\(.id)\t\(.movie?.title // "?")\t\(.status)\t\(.progress // 0)%"' ;;
    get) [ -z "${3:-}" ] && die "Usage: queue get <id>"
         _api "$API/queue/$3" | jq . ;;
    delete) [ -z "${3:-}" ] && die "Usage: queue delete <id> [rmClient=false]"
            _api -X DELETE "$API/queue/$3?removeFromClient=${4:-false}" && echo "Removed $3" ;;
    grab) [ -z "${3:-}" ] && die "Usage: queue grab <id>"
          _api_post -X POST "$API/queue/grab/$3" && echo "Grabbed $3" ;;
    *) die "Unknown: queue ${2:-}" ;;
  esac
  ;;

calendar)
  DAYS="${2:-30}"
  FROM=$(date -u +%Y-%m-%dT00:00:00Z)
  TO=$(date -u -d "+${DAYS} days" +%Y-%m-%dT00:00:00Z 2>/dev/null || date -u -v+${DAYS}d +%Y-%m-%dT00:00:00Z 2>/dev/null)
  [ -z "$TO" ] && die "Cannot calculate date"
  _api "$API/calendar?start=$FROM&end=$TO" | jq -r '.[] | "\(.title) (\(.year))\t\(.digitalRelease // .physicalRelease // .inCinemas // "TBA")"'
  ;;

wanted)
  case "${2:-missing}" in
    missing) P="${3:-1}" S="${4:-50}"
             _api "$API/wanted/missing?page=$P&pageSize=$S&sortKey=releaseDate&sortDir=desc" | jq -r '.records[] | "\(.title) (\(.year))\t\(.releaseDate // "TBA")"' ;;
    cutoff) P="${3:-1}" S="${4:-50}"
            _api "$API/wanted/cutoff?page=$P&pageSize=$S&sortKey=releaseDate&sortDir=desc" | jq -r '.records[] | "\(.title) (\(.year))"' ;;
    *) die "Unknown: wanted ${2:-}" ;;
  esac
  ;;

history)
  case "${2:-list}" in
    list|"") P="${3:-1}" S="${4:-20}"
             _api "$API/history?page=$P&pageSize=$S" | jq -r '.records[] | "\(.date)\t\(.eventType)\t\(.movie?.title // "?")\t\(.data?.sourceTitle // "?")"' ;;
    since) [ -z "${3:-}" ] && die "Usage: history since <date>"
           _api "$API/history/since?date=$3" | jq -r '.records[] | "\(.date)\t\(.eventType)\t\(.movie?.title // "?")"' ;;
    movie) [ -z "${3:-}" ] && die "Usage: history movie <id>"
           _api "$API/history/movie?movieId=$3" | jq -r '.records[] | "\(.date)\t\(.eventType)\t\(.data?.sourceTitle // "?")"' ;;
    *) die "Unknown: history ${2:-}" ;;
  esac
  ;;

collection)
  case "${2:-list}" in
    list) _api "$API/collection" | jq -r '.[] | "\(.id)\t\(.title)\t\(.movies | length) movies"' ;;
    get) [ -z "${3:-}" ] && die "Usage: collection get <id>"
         _api "$API/collection/$3" | jq . ;;
    *) die "Unknown: collection ${2:-}" ;;
  esac
  ;;

status)          _api "$API/system/status" | jq . ;;
health)          _api "$API/health" | jq -r '.[] | "\(.type)\t\(.message)"' ;;
logs)            P="${2:-1}" S="${3:-20}"; _api "$API/log?page=$P&pageSize=$S" | jq -r '.records[] | "\(.time)\t\(.level)\t\(.message)"' ;;
rootfolder)      _api "$API/rootfolder" | jq -r '.[] | "\(.id)\t\(.path)\t\(.freeSpace / 1073741824 | round)GB free"' ;;
qualityprofile)  _api "$API/qualityprofile" | jq -r '.[] | "\(.id)\t\(.name)\t\(.cutoff.name)"' ;;
qualitydefinition) _api "$API/qualitydefinition" | jq -r '.[] | "\(.id)\t\(.quality.name)\t\(.title)"' ;;
customformat)    _api "$API/customformat" | jq -r '.[] | "\(.id)\t\(.name)"' ;;
indexer)         _api "$API/indexer" | jq -r '.[] | "\(.id)\t\(.name)\t\(.protocol)"' ;;
downloadclient)  _api "$API/downloadclient" | jq -r '.[] | "\(.id)\t\(.name)\t\(.implementation)"' ;;
notification)    _api "$API/notification" | jq -r '.[] | "\(.id)\t\(.name)\t\(.implementation)"' ;;
importlist)      _api "$API/importlist" | jq -r '.[] | "\(.id)\t\(.name)\t\(.implementation)"' ;;
tag)             _api "$API/tag" | jq -r '.[] | "\(.id)\t\(.label)"' ;;

command)
  case "${2:-help}" in
    refresh) [ -z "${3:-}" ] && die "Usage: command refresh <id>"
             _api_post -d "{\"name\":\"RefreshMovie\",\"movieId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    rescan) [ -z "${3:-}" ] && die "Usage: command rescan <id>"
            _api_post -d "{\"name\":\"RescanMovie\",\"movieId\":$3}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    rss)    _api_post -d '{"name":"RssSync"}' -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    rename) [ -z "${3:-}" ] && die "Usage: command rename <id> [files]"
            FILES="${4:-[]}"
            _api_post -d "{\"name\":\"RenameFiles\",\"movieId\":$3,\"files\":$FILES}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    backup) TYPE="${3:-manual}"
            _api_post -d "{\"name\":\"Backup\",\"type\":\"$TYPE\"}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    import) [ -z "${3:-}" ] && die "Usage: command import <path>"
            _api_post -d "{\"name\":\"DownloadedMoviesScan\",\"path\":\"$3\"}" -X POST "$API/command" | jq '{id:.id,status:.status}' ;;
    *) echo "Commands: refresh|rescan|rss|rename|backup|import" ;;
  esac
  ;;

parse)
  [ -z "${2:-}" ] && die "Usage: parse <title>"
  Q=$(_urlencode "$2")
  _api "$API/parse?title=$Q" | jq .
  ;;

*) die "Unknown command: $1. Run with 'help' for usage." ;;
esac
