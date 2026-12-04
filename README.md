# API Pocket – Mobile API Tester

An open-source, Postman-like mobile API tester built with Flutter using **MVVM + Repository** architecture, **Material 3**, **Hive CE**, **Flutter Secure Storage**, and **`package:http`**.

## Implemented Features (Phases 1–5)

### Home Dashboard
- **App Bar & Navigation**: Branded API Pocket header with Settings shortcut and Material 3 bottom navigation (`Home`, `History`, `Settings`)
- **Quick Actions & HTTP Method Overview**: One-tap launch cards for **New Request** and **Request History**, plus `GET`, `POST`, `PUT`, and `DELETE` method cards that open Request Builder with that verb preselected
- **Recent Requests**: Loads up to 5 recent calls from `HistoryRepository` with skeleton loading placeholders, empty state CTA, error retry, and tap-to-reopen in Request Builder

### Request Builder
- **HTTP Methods**: `GET`, `POST`, `PUT`, and `DELETE` with color-coded method badges (`MethodChip`)
- **Custom Headers**: Add, edit, enable/disable, and delete header rows, plus quick-add header chips (`Content-Type`, `Accept`, `User-Agent`, `Cache-Control`)
- **JSON Request Body Editor**: Monospace editor for `POST` and `PUT` requests with JSON validation, pretty-print formatting, and clear actions
- **Optional Bearer Auth**: Opt-in toggle to attach a saved access token from `flutter_secure_storage` as `Authorization: Bearer <token>` at send time (without storing tokens in Hive or logs)

### HTTP Execution (`AppHttpClient`)
- Centralized `package:http` client (`AppHttpClient`) with configurable request timeouts from `AppSettings`
- Accurate response timing via `Stopwatch` and payload sizing from `response.bodyBytes.length`
- Sends only enabled user-defined headers and raw UTF-8 body bytes without injecting implicit `Content-Type` headers
- Accepts all HTTP status codes (`2xx`, `3xx`, `4xx`, `5xx`) as inspectable `ResponseModel`s
- Safe UTF-8 / charset text decoding, empty-body handling (`204 No Content`), and binary payload detection (`image/*`, `application/pdf`, `application/octet-stream`, NUL-byte streams)
- Clean request cancellation via `http.AbortableRequest` + `Completer`
- Sanitized terminal HTTP and navigation logging via `AppLogger` and `AppRouteObserver` (redacts `Authorization`, `Cookie`, `Set-Cookie`, `X-API-Key`)

### Response Viewer
- **Status Card**: Color-coded status code badge (`2xx` green, `3xx` blue, `4xx` orange, `5xx` red), status message, category, response time, and formatted size
- **Body Tab**: Pretty-printed JSON / Raw text toggle, scrollable selectable monospace viewer, binary payload notice, empty-body notice, and one-tap copy
- **Headers Tab**: Header count badge, per-header copy button, and copy-all headers action
- **Cookies Tab**: Parsed `Set-Cookie` entries with masked values by default, show/hide toggle, copy action, and `Domain`, `Path`, `Expires`, `Secure`, `HttpOnly` metadata
- **Info Tab**: Request method, URL, status category, duration, byte size, `Content-Type`, and formatted `receivedAt` timestamp
- **Loading, Cancellation, Retry & Error Handling**: Dedicated loading state with **Cancel Request**, **Retry** action in AppBar and error view, and friendly mapped messages for no-internet/DNS, timeout, invalid URL, SSL/TLS, and cancelled requests

### Request History
- **Automatic Persistence**: Executed requests and responses are saved locally in Hive via `HistoryRepository`, respecting `maskTokenInHistory` and `maxHistoryItems`
- **Search & HTTP Method Filtering**: Live search across URL, HTTP method, request name, and status code combined with `All`, `GET`, `POST`, `PUT`, and `DELETE` filter chips
- **Date Grouping & Reuse**: Groups entries under `Today`, `Yesterday`, and formatted dates; tap a tile or choose **Reuse Request** to reopen it in Request Builder with method, URL, headers, and body restored
- **Safe Deletion & Synchronization**: Per-item delete and **Clear All** history actions guarded by confirmation dialogs, with skeleton loading, empty states, and automatic Home dashboard refresh

## Architecture

```text
View (Widgets / Pages)
  -> ViewModel (Cubit / Bloc)
    -> Repository (ApiRepository, HistoryRepository, SettingsRepository)
      -> DataSource (HttpDataSource, LocalHistoryDataSource)
        -> Core Services (AppHttpClient, HiveService, SecureStorageService)
```

## Tech Stack
- **State Management**: `flutter_bloc` (`Cubit`)
- **Networking**: `http` (`AppHttpClient`, `AbortableRequest`)
- **Local Storage**: `hive_ce`, `hive_ce_flutter`, `hive_ce_generator`
- **Secure Storage**: `flutter_secure_storage` (access tokens only)
- **Navigation & DI**: `go_router`, `get_it`
- **UI & Typography**: Material 3 (`useMaterial3: true`), `google_fonts` (**Sen**), `eva_icons_flutter`
- **Logging & Utilities**: `logger`, `equatable`, `uuid`, `intl`, `path_provider`

## Verification

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

## Screenshots

_Screenshots for light and dark themes will be added once the remaining UI phases (History and Settings) are complete._
