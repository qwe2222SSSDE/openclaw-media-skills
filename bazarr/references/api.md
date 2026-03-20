# Bazarr API Reference (v1.x)

Base: `{BAZARR_URL}/api`
Auth: Query param `apikey={BAZARR_API_KEY}`

## System

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/system/info` | Bazarr version, health |
| GET | `/system/logs` | System logs |
| GET | `/system/settings` | Current settings |
| PATCH | `/system/settings` | Update settings |
| POST | `/system/restart` | Restart Bazarr |
| POST | `/system/shutdown` | Shutdown Bazarr |
| GET | `/system/backup` | List backups |
| POST | `/system/backup` | Create backup |
| GET | `/system/status` | Scheduler status |

## Series

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/series` | List all series |
| GET | `/series/{id}` | Get series details |
| PATCH | `/series/{id}` | Update series settings |

### Series Resource Fields
```
sonarrId, title, overview, year, alternateTitles[],
path, tvdbId, genres[], tags[], audioLanguages[],
subtitleLanguages[], profileId, dontMonitored,
monitored, seriesType, release_year, poster,
fanart, network, rating, runtime, defaultaudiolanguage,
missing_subtitles[], sortTitle
```

## Episodes

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/episodes?seriesid={id}` | List episodes for series |
| GET | `/episodes/{id}` | Get episode details |
| PATCH | `/episodes/{id}` | Update episode |

### Episode Resource Fields
```
sonarrSeriesId, sonarrEpisodeId, title, path,
sceneName, season, episode, overview, monitored,
missing_subtitles[]
```

## Movies

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/movies` | List all movies |
| GET | `/movies/{id}` | Get movie details |
| PATCH | `/movies/{id}` | Update movie settings |

### Movie Resource Fields
```
radarrId, title, overview, year, alternativeTitles[],
path, tmdbId, imdbId, audio_language[],
subtitle_language[], profileId, dontMonitored,
monitored, sortTitle, poster, fanart, studio,
rating, missing_subtitles[], tags[], genres[]
```

## Subtitles

### Search & Download

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/episodes/subtitles` | Search/download episode subtitles |
| POST | `/movies/subtitles` | Search/download movie subtitles |

**Episode subtitles payload:**
```json
{
  "sonarrSeriesId": 1,
  "sonarrEpisodeId": 42,
  "language": "zh"
}
```

**Movie subtitles payload:**
```json
{
  "radarrId": 5,
  "language": "zh"
}
```

### Manual Upload

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/episodes/subtitles/{id}` | Upload subtitle for episode |
| POST | `/movies/subtitles/{id}` | Upload subtitle for movie |

### Delete Subtitles

| Method | Endpoint | Description |
|--------|----------|-------------|
| DELETE | `/episodes/subtitles/{id}?language={lang}` | Delete episode subtitle |
| DELETE | `/movies/subtitles/{id}?language={lang}` | Delete movie subtitle |

## History

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/history` | Download history (paginated) |
| GET | `/history?seriesid={id}` | History for series |
| GET | `/history?radarrid={id}` | History for movie |

## Providers

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/providers` | List configured providers |
| POST | `/providers` | Add provider |
| PUT | `/providers/{id}` | Update provider |
| DELETE | `/providers/{id}` | Delete provider |

## Languages

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/languages` | List all available languages |

## Profiles

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/profiles` | List language profiles |
| POST | `/profiles` | Create profile |
| PUT | `/profiles/{id}` | Update profile |
| DELETE | `/profiles/{id}` | Delete profile |

## Commands / Actions

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/series/search` | Search all series missing subs |
| POST | `/movies/search` | Search all movies missing subs |
| GET | `/badges` | Activity badges |

## Wanted

Bazarr "wanted" is implicit — use `GET /series` or `GET /movies` and filter by `missing_subtitles | length > 0`.

## Common Language Codes

| Code | Language |
|------|----------|
| `en` | English |
| `zh` | Chinese (Simplified) |
| `zht` | Chinese (Traditional) |
| `ja` | Japanese |
| `ko` | Korean |
| `fr` | French |
| `de` | German |
| `es` | Spanish |
| `pt` | Portuguese |
| `ru` | Russian |
