# Radarr API Reference (v3/v4)

Base: `{RADARR_URL}/api/v3`
Auth: Header `X-Api-Key: {RADARR_API_KEY}`

## Movies (`/api/v3/movie`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/movie` | List all movies |
| GET | `/movie/{id}` | Get movie by ID |
| POST | `/movie` | Add new movie |
| PUT | `/movie/{id}` | Update movie |
| PUT | `/movie/editor` | Bulk update movies |
| DELETE | `/movie/{id}?deleteFiles={bool}&addImportExclusion={bool}` | Delete movie |
| GET | `/movie/lookup?term={query}` | Search TMDB by name or `tmdb:{id}` |
| GET | `/movie/lookup/tmdb?tmdbId={id}` | Lookup by TMDB ID |
| GET | `/movie/lookup/imdb?imdbId={id}` | Lookup by IMDB ID |

### Movie Resource Fields
```
id, title, originalLanguage, alternateTitles[], secondaryYear,
secondaryYearSourceId, sortTitle, sizeOnDisk, status (released/tba/announced/inCinemas),
overview, inCinemas, digitalRelease, physicalRelease, releaseDate,
images[], website, remotePoster, year, hasFile, youTubeTrailerId,
studio, path, qualityProfileId, monitored, minimumAvailability,
isAvailable, folderName, runtime, cleanTitle, imdbId, tmdbId,
titleSlug, certification, genres[], tags[], added,
ratings, popularity, statistics, movieFile, collection
```

### Add Movie Payload
```json
{
  "title": "Inception",
  "tmdbId": 27205,
  "qualityProfileId": 1,
  "rootFolderPath": "/movies",
  "monitored": true,
  "minimumAvailability": "released",
  "addOptions": {
    "searchForMovie": true,
    "addMethod": "manual",
    "ignoreEpisodesWithFiles": false,
    "ignoreEpisodesWithoutFiles": false
  }
}
```

## Movie Files (`/api/v3/moviefile`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/moviefile?movieId={id}` | Files for a movie |
| GET | `/moviefile/{id}` | Get file details |
| DELETE | `/moviefile/{id}` | Delete file |
| PUT | `/moviefile/{id}` | Update file (quality, etc.) |
| PUT | `/moviefile/editor` | Bulk update files |

### MovieFile Fields
```
id, movieId, relativePath, path, size, dateAdded, quality,
qualityCutoffNotMet, mediaInfo, originalFilePath, indexerFlags,
releaseType
```

## Calendar (`/api/v3/calendar`)

| Endpoint | Description |
|----------|-------------|
| `/calendar?start={date}&end={date}` | Releases in date range |
| `/calendar?unmonitored=true` | Include unmonitored |

## Wanted (`/api/v3/wanted/missing`)

| Endpoint | Description |
|----------|-------------|
| `/wanted/missing` | Missing movie files |
| `/wanted/cutoff` | Below cutoff quality |

## Queue (`/api/v3/queue`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/queue` | List queue |
| GET | `/queue/{id}` | Get item |
| DELETE | `/queue/{id}?removeFromClient=true` | Remove item |
| POST | `/queue/grab/{id}` | Grab item |

## Commands (`/api/v3/command`)

| Command Name | Payload | Description |
|--------------|---------|-------------|
| `RefreshMovie` | `{"movieId": N}` | Refresh metadata |
| `RescanMovie` | `{"movieId": N}` | Rescan disk |
| `MoviesSearch` | `{"movieIds": [N]}` | Search for movies |
| `MovieSearch` | `{"movieId": N}` | Search single movie |
| `RssSync` | `{}` | Trigger RSS sync |
| `DownloadedMoviesScan` | `{"path": "/path"}` | Import from folder |
| `RenameFiles` | `{"movieId": N, "files": [N]}` | Rename files |
| `RenameMovie` | `{"movieIds": [N]}` | Rename movie folder |
| `Backup` | `{"type": "scheduled/manual"}` | Create backup |

## History

| Endpoint | Description |
|----------|-------------|
| `/history` | Download history |
| `/history/since` | History since date |
| `/history/movie` | History for movie |

## System

| Endpoint | Description |
|----------|-------------|
| `/system/status` | Version, build, OS |
| `/system/health` | Health checks |
| `/system/logs` | Logs |
| `/system/backup` | Backups |

## Config & Resources

| Endpoint | Description |
|----------|-------------|
| `/config/host` | Host config |
| `/config/naming` | File naming |
| `/config/ui` | UI settings |
| `/config/mediaManagement` | Media management settings |
| `/downloadclient` | Download clients |
| `/indexer` | Indexers |
| `/qualityprofile` | Quality profiles |
| `/qualitydefinition` | Quality definitions |
| `/customformat` | Custom formats |
| `/rootfolder` | Root folders |
| `/remotepathmapping` | Remote path mappings |
| `/tag` | Tags |
| `/notification` | Notifications |
| `/importlist` | Import lists |
| `/credit` | Credits for movie |
| `/collection` | Movie collections |
| `/parse` | Parse title |
| `/release` | Available releases |
