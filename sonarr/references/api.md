# Sonarr API Reference (v3/v4)

Base: `{SONARR_URL}/api/v3`
Auth: Header `X-Api-Key: {SONARR_API_KEY}`

## Series (`/api/v3/series`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/series` | List all series |
| GET | `/series/{id}` | Get series by ID |
| POST | `/series` | Add new series |
| PUT | `/series/{id}` | Update series |
| DELETE | `/series/{id}` | Delete series (files kept by default) |
| GET | `/series/lookup?term={query}` | Search TVDB by name or `tvdb:{id}` |

### Series Resource Fields
```
id, title, alternateTitles[], sortTitle, status (continuing/ended),
ended, overview, network, airTime, images[], seasons[], year,
path, qualityProfileId, languageProfileId, seasonFolder,
monitored, useSceneNumbering, runtime, tvdbId, tvRageId, tvMazeId,
firstAired, lastAired, seriesType (standard/anime/daily),
cleanTitle, imdbId, certification, genres[], tags[],
added, ratings, statistics, episodes, episodesChanged
```

### Add Series Payload
```json
{
  "title": "Breaking Bad",
  "tvdbId": 81189,
  "qualityProfileId": 1,
  "languageProfileId": 1,
  "rootFolderPath": "/tv",
  "monitored": true,
  "seasonFolder": true,
  "seasons": [{"seasonNumber": 1, "monitored": true}],
  "addOptions": {
    "ignoreEpisodesWithFiles": false,
    "ignoreEpisodesWithoutFiles": false,
    "searchForMissingEpisodes": true,
    "searchForCutoffUnmetEpisodes": false
  }
}
```

## Episodes (`/api/v3/episode`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/episode?seriesId={id}` | List episodes for series |
| GET | `/episode/{id}` | Get episode by ID |
| PUT | `/episode/{id}` | Update episode (monitoring) |
| PUT | `/episode` | Bulk update episodes |
| GET | `/episodefile?seriesId={id}` | List episode files |
| GET | `/episodefile/{id}` | Get episode file details |
| DELETE | `/episodefile/{id}` | Delete episode file |

### Episode Fields
```
id, seriesId, tvdbId, seasonNumber, episodeNumber, title,
airDate, airDateUtc, overview, hasFile, monitored,
unverifiedSceneNumbering, grabDate, series, episodeFile
```

## Calendar (`/api/v3/calendar`)

| Endpoint | Description |
|----------|-------------|
| `/calendar?start={date}&end={date}` | Episodes airing in range |
| `/calendar?unmonitored=true` | Include unmonitored |

## Wanted (`/api/v3/wanted/missing`)

| Endpoint | Params | Description |
|----------|--------|-------------|
| `/wanted/missing` | `page`, `pageSize`, `sortKey`, `sortDir` | Missing episodes |
| `/wanted/cutoff` | same | Episodes below cutoff quality |

## Queue (`/api/v3/queue`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/queue` | List queue items |
| GET | `/queue/{id}` | Get queue item |
| DELETE | `/queue/{id}?removeFromClient=true` | Remove from queue |
| POST | `/queue/grab/{id}` | Grab item from queue |

## Commands (`/api/v3/command`)

| Command Name | Payload | Description |
|--------------|---------|-------------|
| `RefreshSeries` | `{"seriesId": N}` | Refresh series metadata |
| `RescanSeries` | `{"seriesId": N}` | Rescan disk for files |
| `SeriesSearch` | `{"seriesId": N}` | Search all missing episodes |
| `EpisodeSearch` | `{"episodeIds": [N]}` | Search specific episodes |
| `SeasonSearch` | `{"seriesId": N, "seasonNumber": N}` | Search a season |
| `RssSync` | `{}` | Trigger RSS sync |
| `DownloadedEpisodesScan` | `{"path": "/path"}` | Import from folder |
| `RenameFiles` | `{"seriesId": N, "files": [N]}` | Rename files |
| `RenameSeries` | `{"seriesIds": [N]}` | Rename series folder |
| `Backup` | `{"type": "scheduled/manual"}` | Create backup |

## History (`/api/v3/history`)

| Endpoint | Params | Description |
|----------|--------|-------------|
| `/history` | `page`, `pageSize`, `sortKey`, `eventType` | Download history |
| `/history/since` | `date`, `eventType` | History since date |
| `/history/series` | `seriesId` | History for series |

## System

| Endpoint | Description |
|----------|-------------|
| `/system/status` | Version, build, runtime info |
| `/system/health` | Health checks |
| `/system/logs` | Recent logs |
| `/system/backup` | List backups |

## Config

| Endpoint | Description |
|----------|-------------|
| `/config/host` | Host configuration |
| `/config/naming` | Naming conventions |
| `/config/ui` | UI settings |
| `/downloadclient` | Download clients |
| `/indexer` | Indexers |
| `/qualityprofile` | Quality profiles |
| `/qualitydefinition` | Quality definitions |
| `/languageprofile` | Language profiles (v3) |
| `/customformat` | Custom formats |
| `/rootfolder` | Root folders |
| `/remotepathmapping` | Remote path mappings |
| `/tag` | Tags |
| `/notification` | Connect/notification agents |
| `/importlist` | Import lists |
| `/release` | Releases for episode |
| `/parse` | Parse title to components |
