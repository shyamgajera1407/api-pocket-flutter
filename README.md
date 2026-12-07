# API Pocket – Mobile API Tester

An open-source, privacy-first mobile API testing client built with Flutter and Material 3. Compose HTTP requests, inspect responses, manage encrypted Bearer tokens, and reuse local request history right from your phone.

## Features

- **HTTP Methods**: `GET`, `POST`, `PUT`, and `DELETE`
- **Request Builder**: Custom headers (quick-add, enable/disable per row, duplicate validation), JSON body editor with formatting/validation, and opt-in Bearer token injection
- **Response Viewer**: Status code, response duration & byte size, **Pretty / Raw** body view, **Headers**, **Cookies**, **Info**, copy actions, and request cancellation
- **Request History**: Local Hive storage capped at 100 items, grouped by date, searchable by URL/method/name/status, filterable by method, and one-tap reuse
- **Encrypted Token Management**: Store multiple titled API tokens in platform Keystore/Keychain (`flutter_secure_storage`) and switch the active Bearer token anytime
- **Swipeable Navigation & Themes**: Swipe horizontally across screens or the floating bottom bar between **Home**, **History**, and **Settings**, with **Light** and **Dark** theme support

---

## 1. How to Clone

```bash
git clone https://github.com/shyamgajera1407/api-pocket-flutter.git
cd api-pocket-flutter
```

---

## 2. How to Run

### Prerequisites

- Flutter SDK (stable channel, Dart `^3.13.3`)
- Android SDK / connected Android device or emulator (or iOS toolchain on macOS)

### Steps

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Generate Hive CE type adapters:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Run the app on a connected device or emulator:
   ```bash
   flutter run
   ```

---

## 3. How to Build a Release APK (Android)

> **Note:** `android/app/build.gradle.kts` currently uses the debug signing config for `release` builds so anyone can build and install a release APK immediately. Before publishing to Google Play, configure your own release keystore (`signingConfigs`) and `applicationId`.

1. Make sure dependencies and generated files are up to date:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
2. Build a universal release APK:
   ```bash
   flutter build apk --release
   ```
   Output path:
   ```text
   build/app/outputs/flutter-apk/app-release.apk
   ```
3. *(Optional)* Build smaller split-per-ABI release APKs:
   ```bash
   flutter build apk --release --split-per-abi
   ```
   Output files:
   - `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
   - `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
   - `build/app/outputs/flutter-apk/app-x86_64-release.apk`
4. *(Optional)* Install the release APK directly onto a connected Android device:
   ```bash
   flutter install --release
   ```

---

## 4. How the Application Works

1. **Save Your Bearer Token (Optional)**
   - Open **Settings → API Authentication** and tap **Add Token**.
   - Enter a token title (e.g. `Production API`) and paste your Bearer token. Tokens are stored only in encrypted platform secure storage.
   - Tap **View All Tokens** to add multiple tokens, reveal/copy values, or switch the active token.
2. **Navigate & Start a Request**
   - On **Home**, tap **New Request** or choose an HTTP method card (`GET`, `POST`, `PUT`, `DELETE`) to launch the Request Builder with that method preselected.
   - Tap the floating bottom bar or **swipe left/right across the screen or bottom bar** to switch between **Home**, **History**, and **Settings**.
3. **Enter Endpoint URL & Headers**
   - Enter a full URL starting with `http://` or `https://`.
   - Open the **Headers** tab to add custom key-value pairs, insert quick headers, or toggle individual header rows on/off.
4. **Add JSON Body & Attach Auth**
   - For `POST` or `PUT` requests, open the **Body** tab to write JSON and tap **Format** to validate and indent it (`GET` and `DELETE` lock the body editor automatically).
   - Open the **Auth** tab and enable **Attach saved access token as Bearer** to inject `Authorization: Bearer <token>` from your active saved token.
5. **Send & Inspect the Response**
   - Tap **Send** to execute the request (you can cancel in-flight requests anytime).
   - Inspect **Body** (**Pretty** / **Raw**), **Headers**, **Cookies**, and **Info** (status, duration, and response size), or copy values directly to the clipboard.
6. **Reuse History, Theme & Privacy Controls**
   - Open **History** to search by URL, method, name, or status code, filter by HTTP method, and tap any item to reload it into the Request Builder.
   - In **Settings**, switch between **Light** and **Dark** mode, keep **Mask auth headers in history** enabled (default), clear history or reset preferences without deleting saved tokens, or open **Setup & Usage Guide** for the built-in walkthrough.

---

## 5. Development Checks

```bash
dart format .
flutter analyze
flutter test
```
