# Jellyfin API Reference (v10.8+)

Base: `{JELLYFIN_URL}`
Auth: Header `X-Emby-Authorization: MediaBrowser Token={API_KEY}, Client="OpenClaw", Device="CLI", DeviceId="openclaw-cli", Version="1.0.0"`

## Items (`/Items`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Items` | List/search items (universal) |
| GET | `/Items/{id}` | Get item details |
| POST | `/Items` | Create item |
| POST | `/Items/{id}` | Update item |
| DELETE | `/Items/{id}` | Delete item |
| GET | `/Items/{id}/Images` | List images for item |
| GET | `/Items/{id}/Images/{type}` | Get image |
| POST | `/Items/{id}/Images/{type}` | Upload image |
| DELETE | `/Items/{id}/Images/{type}` | Delete image |

### Query Params for /Items
```
ParentId          Library/folder ID
Recursive         Search subfolders (bool)
IncludeItemTypes  Filter: Movie,Series,Episode,Audio,Book,etc.
ExcludeItemTypes  Exclude types
SearchTerm        Full-text search
Limit             Page size (default 100)
StartIndex        Offset for pagination
SortBy            SortName,PremiereDate,DateCreated,Random,etc.
SortOrder         Ascending/Descending
Filters           IsUnplayed,IsPlayed,IsFavorite,IsResumable
Genres            Genre filter
Years             Year filter
Tags              Tag filter
Studios           Studio filter
PersonIds         Filter by person
IsPlayed          Played/unplayed filter
IsFavorite        Favorites only
HasOverview       Has description
```

### Item Types
`Movie`, `Series`, `Season`, `Episode`, `Audio`, `MusicAlbum`, `MusicArtist`, `BoxSet`, `Playlist`, `Photo`, `PhotoAlbum`, `Book`, `Video`, `Folder`

### Item Fields
```
Id, Name, ServerId, Type, CollectionType, LocationType,
Etag, DateCreated, DateLastMediaAdded, ExtraType,
AirsBeforeSeasonNumber, AirsAfterSeasonNumber, AbsoluteEpisodeNumber,
DisplayOrder, ParentId, ParentBackdropItemId, ParentBackdropImageTags[],
ParentLogoItemId, ParentLogoImageTag, ParentThumbItemId, ParentThumbImageTag,
Overview, Taglines[], Genres[], CommunityRating, CustomRating,
CriticRating, IndexNumber, ParentIndexNumber, SortName,
ForcedSortName, PremiereDate, DateLastRefreshed, DateLastSaved,
Status, AirTime, AirDays[], ProductionYear, Number,
RemoteTrailers[], ProviderIds, IsFolder, ParentId,
MediaType, Width, Height, CameraMake, CameraModel,
Software, Exposure, Aperture, ShutterSpeed, FocalLength,
ImageOrientation, Iso, SeriesName, SeriesId, SeasonId,
SpecialFeatureCount, DisplayPreferencesId, Tags[],
PrimaryImageAspectRatio, Artists[], ArtistItems[],
Album, CollectionType, LockData, LockedFields[],
LockData, ImageTags{}, BackdropImageTags[], ScreenshotImageTags[],
Chapters[], LocationType, IsoType, MediaType, EndDate,
Protocol, ChannelId, ProgramId, MediaType, IsLive,
IsMovie, IsSports, IsNews, IsKids, IsPremiere,
TimerId, SeriesTimerId
```

## Library (`/Library`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Library/VirtualFolders` | List libraries |
| POST | `/Library/VirtualFolders` | Add library |
| DELETE | `/Library/VirtualFolders?name={name}` | Remove library |
| POST | `/Library/Refresh` | Refresh all libraries |
| GET | `/Library/PhysicalPaths` | List physical paths |
| GET | `/Library/MediaUpdated` | Recently updated items |
| GET | `/Library/Media/Query` | Query media |

## Search (`/Search/Hints`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Search/Hints?searchTerm={q}` | Universal search |

## Playback & Sessions

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Sessions` | All sessions |
| GET | `/Sessions?ActiveWithinSeconds={n}` | Active sessions |
| POST | `/Sessions/{id}/Playing` | Send play command |
| POST | `/Sessions/{id}/Command` | Send command to session |
| POST | `/Sessions/Playing` | Report playback start |
| POST | `/Sessions/Playing/Stopped` | Report playback stop |
| POST | `/Sessions/Playing/Ping` | Keep-alive ping |

### Session Fields
```
Id, UserId, UserName, Client, DeviceId, DeviceName,
ApplicationVersion, IsActive, PlayState, ExtraUsers[],
SupportedCommands[], SupportsRemoteControl, NowPlayingItem,
NowPlayingQueue, NowPlayingQueueFull, HasCustomDeviceName,
PlaylistItemId, ServerId, UserPrimaryImageTag
```

## Users (`/Users`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Users` | List users |
| GET | `/Users/{id}` | Get user |
| GET | `/Users/Me` | Current user |
| POST | `/Users` | Create user |
| POST | `/Users/{id}` | Update user |
| DELETE | `/Users/{id}` | Delete user |
| GET | `/Users/{id}/Views` | User library views |
| GET | `/Users/{id}/Items` | User's items |

## System

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/System/Info` | Server info |
| GET | `/System/Info/Public` | Public server info |
| GET | `/System/Ping` | Health check |
| POST | `/System/Ping` | Health check |
| GET | `/System/Logs` | Log files |
| GET | `/System/Logs/Log?name={name}` | Download log |
| GET | `/System/ActivityLog` | Activity entries |

## Plugins

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Plugins` | Installed plugins |
| GET | `/Plugins/{id}` | Plugin details |
| POST | `/Plugins/{id}` | Update plugin |
| DELETE | `/Plugins/{id}` | Uninstall plugin |

## Scheduled Tasks

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/ScheduledTasks` | List tasks |
| GET | `/ScheduledTasks/{id}` | Task details |
| POST | `/ScheduledTasks/{id}/Start` | Run task |
| POST | `/ScheduledTasks/{id}/Triggers` | Update triggers |

## Configuration

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/System/Configuration` | Server config |
| POST | `/System/Configuration` | Update config |
| GET | `/System/Configuration/MetadataSavers` | Metadata savers |
| GET | `/System/Configuration/DefaultMetadataSavers` | Defaults |

## API Keys

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/Auth/Keys` | List API keys |
| POST | `/Auth/Keys` | Create API key |
| DELETE | `/Auth/Keys/{key}` | Delete API key |
