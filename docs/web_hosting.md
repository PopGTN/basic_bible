# Web app hosting: bible.fromgravelhill.ca

The web app is built and published to GitHub Pages by
`.github/workflows/deploy_web.yml` (on every push to `Stable`, or by hand from
the Actions tab). It is built and maintained by
[From Gravel Hill Enterprises](https://fromgravelhill.ca/).

## One-time setup

1. **DNS** (where fromgravelhill.ca is managed): add a `CNAME` record, name
   `bible`, value `atrion.github.io`.
2. **GitHub**: repository Settings, Pages. Set Source to **GitHub Actions**,
   enter the custom domain `bible.fromgravelhill.ca`, and tick **Enforce
   HTTPS** once the certificate is ready (can take up to an hour).
3. **Google sign-in on the web** (optional, notes sync): in Google Cloud
   Console, Credentials, the web OAuth client, add
   `https://bible.fromgravelhill.ca` under Authorized JavaScript origins.
4. Run **Deploy Web** from the Actions tab (branch Stable) for the first deploy.

## Shared links and the Android app

The Share button in the reader adds a link such as
`https://bible.fromgravelhill.ca/bible/MRK/13/11-12?t=kjv`. In a browser it
opens those verses on the web app, with an offer to open them in the app on a
phone.

On Android, the app claims these links itself (App Links). That works once the
site serves `/.well-known/assetlinks.json` with the signing key's fingerprint.
The workflow writes that file from the same `ANDROID_KEYSTORE_*` secrets that
sign the APK. If the app is ever published on Google Play, add Play's
app-signing fingerprint as a comma-separated repository variable
`ANDROID_CERT_SHA256` (Settings, Secrets and variables, Actions, Variables).

Check it: `https://bible.fromgravelhill.ca/.well-known/assetlinks.json` should
show the package `ca.fromgravelhill.bible`. After installing the new app,
links open in it directly (Android verifies on install).
