# Google Drive notes sync — one-time setup

Notes sync stores each note as a small JSON file in the **hidden app-data
area of the user's own Google Drive** (`drive.appdata` scope). The app can
only see files it created — never the user's real Drive contents — and the
data never touches a server you operate.

Before sync can work, you (the app owner) must create OAuth credentials in
Google Cloud Console. This is a one-time task; users just tap "Sign in with
Google".

## 1. Create the project and enable the Drive API

1. Go to <https://console.cloud.google.com/> and create a project
   (e.g. `basic-bible-sync`).
2. **APIs & Services → Library** → search **Google Drive API** → **Enable**.

## 2. Configure the OAuth consent screen

**APIs & Services → OAuth consent screen** (Google is migrating this to
"Google Auth Platform" — same settings):

1. User type: **External**.
2. App name, support email, developer contact — fill in.
3. **Scopes** → *Add or remove scopes* → add
   `https://www.googleapis.com/auth/drive.appdata`.
4. **Test users** → add your own Google account(s) (and any testers).

The app starts in **Testing** mode: up to 100 test users, refresh tokens for
desktop expire after 7 days, and users see an "unverified app" notice.
That's fine for development. Before a public release you must submit the app
for Google's verification review (standard for any app using a sensitive
scope like `drive.appdata`).

## 3. Create OAuth client IDs (APIs & Services → Credentials)

Create one **OAuth client ID** per platform you ship:

### Desktop (Linux / Windows / macOS loopback flow)
- Type: **Desktop app**.
- Copy the **Client ID** and **Client secret**. (A desktop client secret is
  not confidential — shipping it in the binary is Google's intended usage
  for installed apps.)

### Android
- Type: **Android**.
- Package name: `ca.fromgravelhill.bible` (this is the app ID, not the Kotlin
  package name)
- SHA-1: from the repo's `android/` folder run `./gradlew signingReport`
  and copy the debug (and later, release) SHA-1.
- Also create a **Web application** OAuth client. Copy its **Client ID** and
  use it as the `serverClientId` in the Google Sign-In initialization. This is
  required for the mobile Google Sign-In flow and is the missing step behind
  the "serverClientId must be provided" error.
- **Verify ownership** of the Android client (Google Auth Platform →
  Clients → your Android client → *Verify ownership*). It needs the app
  published in Play Console (any track) under the same package name and the
  same Google account. Until this is done, Project Checkup shows
  *App security → Use secure flows* as a warning.

### iOS (only if you ship iOS)
- Type: **iOS**, bundle ID from `ios/Runner.xcodeproj`
  (currently a placeholder ID — change it to a real one first, e.g. `ca.fromgravelhill.bible`).
- Add the **reversed client ID** as a URL scheme in `ios/Runner/Info.plist`
  (`CFBundleURLTypes`), per the google_sign_in package README.

### Web (the browser app)
- Uses the same **Web application** client as Android.
- Under **Authorized JavaScript origins** add every address the app is
  served from: `https://atrion.github.io` (GitHub Pages) and, for local testing,
  `http://localhost:5000` (the port `make run-web` uses).

## Project Checkup: "Use secure flows"

Google's checkup passes when all of these hold
(<https://support.google.com/cloud/answer/15548748>):

| Check | Status in this repo |
|---|---|
| PKCE for installed apps | Done in code: desktop sends `code_challenge` (S256) |
| `state` parameter against CSRF | Done in code: desktop generates and checks `state`; the plugins handle it on mobile and web |
| No embedded webviews | Done: system browser / Google's own sign-in UI only |
| Android app ownership verified | **Console step**: see *Android* above |
| App Check enforced on iOS | **Only if an iOS client exists**: set up Firebase App Check, or delete the unused iOS client |
| App / brand verification | **Console step**: Google Auth Platform → Branding → verify `joshuamc.ca` and submit for verification |

None of the remaining items can be fixed in code.

## 4. Run / build with the credentials

Client IDs are injected at build time from a **gitignored** file (see
`lib/src/features/sync/data/google_oauth_config.dart`). Never commit real
values: this repository is public.

```bash
cp dart_defines.example.json dart_defines.json
# fill in GOOGLE_DESKTOP_CLIENT_ID / _SECRET, GOOGLE_WEB_CLIENT_ID,
# GOOGLE_IOS_CLIENT_ID in dart_defines.json, then:
flutter run -d linux   --dart-define-from-file=dart_defines.json
flutter run -d android --dart-define-from-file=dart_defines.json
flutter build apk      --dart-define-from-file=dart_defines.json
```

- Desktop needs `GOOGLE_DESKTOP_CLIENT_ID` and `GOOGLE_DESKTOP_CLIENT_SECRET`.
- Android needs `GOOGLE_WEB_CLIENT_ID` (used as the server client id).
- iOS needs `GOOGLE_IOS_CLIENT_ID`.
- Web needs `GOOGLE_WEB_CLIENT_ID` only. **Never** build the web app with
  `--dart-define-from-file`: that would put the desktop client secret in the
  public JavaScript. `make run-web` and `make deploy` pass just the web client
  id (public by design), and `make deploy` runs `tool/check_web_build.dart`,
  which stops the deploy if any other value from `dart_defines.json` is in
  the build.

On the web, Google gives no refresh token: Drive access lasts about an hour
and is lost on page reload, and renewing it opens a popup, which browsers
allow only from a click. The account stays signed in; Settings → Sync shows
"Tap Sync now to reconnect" and automatic syncs wait until then.

The VS Code launch configurations already pass this flag.

Until the desktop values are provided, the Settings → Sync section shows
"Google sync is not configured for this build" and everything else in the
app works normally.

## How the sync stays safe

- Every note has a permanent UUID; each note is its own Drive file
  (`<uuid>.json`), so changing one note physically cannot touch another.
- Merging is per-note last-write-wins with deterministic tie-breaking;
  deletes are tombstones, so a device that syncs late sees the deletion
  instead of resurrecting the note.
- The prayer list, settings and reading position are each one file
  (`prayer_list.sync`, `settings.sync`, `reading_position.sync`) in the same
  folder; the memory game uses three (`memory_verses.sync`,
  `memory_progress.sync`, `memory_activity.sync`). They do not end in `.json`, so notes sync never reads them. Each
  carries a content digest in `appProperties`, so an unchanged file costs one
  lookup.
- An unchanged library syncs with a single HTTP call (each file's
  `updatedAt` is stamped into Drive `appProperties`, so planning happens on
  the listing alone).


## What syncs

Everything below goes to the signed-in user's own hidden Google Drive
app-data folder. The app can see only that folder.

| Data | How it merges |
|---|---|
| Notes and highlights | One file per note (`<uuid>.json`); the newest edit wins; deletions sync |
| Prayer list | One file per name (`prayer-<id>.sync`); the newest change wins; a removal beats an edit made at the same instant; removal markers are kept for 60 days |
| Settings | One file (`settings.sync`); merged setting by setting, the newest change wins. The synced settings are listed in `kSyncedSettingKeys` in `lib/src/features/sync/data/extras_merge.dart`. Device-only state (sync mode, split-view state, history, the catalog URL override) is never synced |
| Reading position | One file (`position.sync`); another device's newer position is *offered* ("Continue reading...") and never applied without asking |

The extras use the `.sync` extension on purpose: the note sync treats every
`.json` file in the folder as a note, so older installs must never see them.

When you add a new synced setting, add its key to `kSyncedSettingKeys` and its
provider to `reloadSyncedSettings` (`sync/application/settings_refresh.dart`).


## Also: the privacy policy link

Google's OAuth consent screen asks for a privacy policy URL. Use
https://fromgravelhill.ca/from-gravel-hill-bible/privacy/ (the same page the
app links to) and list `https://fromgravelhill.ca` as an authorized domain.
