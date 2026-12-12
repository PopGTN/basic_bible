# Releases and builds

From Gravel Hill Bible is built and maintained by
[From Gravel Hill Enterprises](https://fromgravelhill.ca/). Every build below
runs from the **Actions** tab of the repository.

| Workflow | When it runs | What it makes |
| --- | --- | --- |
| Build Android APK Release | Every push to `Stable` (not for docs-only changes), or by hand | Analyzes and tests, then publishes release `v0.0.N` with the signed APK and a changelog. The Google Play bundle (`.aab`) goes in a private draft release. |
| Build Android Test Build | Every push to `test` or a `dev/**` branch, or by hand | A pre-release "Test build: branch" with a signed APK for trying a change on a phone. Replaced on each push; a `dev/**` one is removed when the branch is deleted. |
| Build Windows / Linux / macOS Release (Manual) | By hand, or started by the APK workflow (see below) | A zip (Windows, macOS) or tar.gz (Linux), added to the newest release together with an install note. |
| Deploy Web | Every push to `Stable`, or by hand | The web app at https://bible.fromgravelhill.ca (setup: `docs/web_hosting.md`). |

## Desktop builds with each release

Tick **desktop_builds** when running "Build Android APK Release" by hand, or set
the repository variable `AUTO_DESKTOP_BUILDS` to `true` (Settings, Secrets and
variables, Actions, Variables) to start the Windows, Linux and macOS builds
right after every release. Each adds its file and a note under *Also in this
release*.

## Secrets

`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and
`ANDROID_KEY_PASSWORD` sign the Android builds (without them the build is
debug-signed and cannot update an installed release).
`GOOGLE_WEB_CLIENT_ID` enables Google sign-in on Android and the web;
`GOOGLE_DESKTOP_CLIENT_ID` and `GOOGLE_DESKTOP_CLIENT_SECRET` enable it on
Windows, Linux and macOS.

## Toolchain

All workflows use Flutter 3.50.3 and JDK 21 (Gradle 9 / Android Gradle plugin
9). Change them together.
