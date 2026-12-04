# API Pocket – Mobile API Tester

## How to Clone

```bash
git clone https://github.com/shyamgajera1407/api-pocket-flutter.git
cd api-pocket-flutter
```

## How to Run

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Generate Hive adapters:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Run the app on a connected device or emulator:
   ```bash
   flutter run
   ```

## How to Use the App

1. **Save Your Bearer Token (Optional)**
   - Open **Settings → API Authentication** and tap **Add Token**.
   - Enter a token title and paste your Bearer token. Open **View All Tokens** to manage multiple tokens or switch the active token.
2. **Start a Request**
   - On **Home**, tap **New Request** or choose an HTTP method card (`GET`, `POST`, `PUT`, `DELETE`).
   - Tap or swipe left/right on the bottom navigation bar to switch between **Home**, **History**, and **Settings**.
3. **Enter URL & Headers**
   - Enter a full URL starting with `http://` or `https://`.
   - Open the **Headers** tab to add key-value headers, insert quick headers, or enable/disable rows.
4. **Add JSON Body & Attach Auth**
   - For `POST` or `PUT`, open the **Body** tab to edit JSON and tap **Format** to validate and indent it.
   - Open the **Auth** tab and enable **Attach saved access token as Bearer** if the endpoint requires authentication.
5. **Send & Inspect Response**
   - Tap **Send** to execute the request.
   - View **Body** (Pretty/Raw), **Headers**, **Cookies**, and **Info** (status code, duration, and size), or cancel an in-flight request.
6. **Reuse History & Manage Settings**
   - Open **History** to search by URL, method, name, or status code, filter by HTTP method, and tap any entry to reload it.
   - Open **Settings → Setup & Usage Guide** anytime for the built-in step-by-step guide, theme toggles, and privacy controls.
