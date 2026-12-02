# Google Drive sync: two-device test plan

The automated tests run against a fake Drive. This plan checks the real thing
before a release. It takes about 30 minutes.

## Setup

- Two devices (A and B; a phone and a tablet, or a phone and the desktop app),
  both on a release-signed build, signed in to the **same** Google account.
- On both: Settings → Sync → **Automatic**, and Choose what to sync →
  **Sync everything** on.
- "Sync" below means: switch away from the app and back, or tap **Sync now**.
  An edit syncs by itself about 5 seconds after you stop.
- Tip: Google Drive → Settings → Manage apps → Basic Bible shows how much
  hidden app data the app stores, which is useful for the delete tests.

## 1. Each kind of data reaches the other device

| # | On A | Then on B (after a sync) |
|---|------|--------------------------|
| 1.1 | Add a note and a highlight | Both appear |
| 1.2 | Edit the note, delete the highlight | The edit shows, the highlight is gone |
| 1.3 | Add two prayer list entries, remove one | Only the remaining one shows |
| 1.4 | Change the theme and text size | B switches theme and size |
| 1.5 | Open John 3 and read for a bit, then leave the app | B offers "Continue reading John 3…"; **Open** goes there; B never moves by itself |
| 1.6 | Star two hymns, unstar one | Only the starred one is a favourite on B |
| 1.7 | Download a hymn book from a repository | B lists it under Hymns → Hymn books → **From your other devices**; Download installs it |
| 1.8 | Rename that book | B shows the new name |
| 1.9 | Remove that book | B **keeps** its copy; the book leaves the "other devices" list |

## 2. Conflicts: the newest change wins

| # | Steps | Expected |
|---|-------|----------|
| 2.1 | Turn on flight mode on A and B. Edit the same note on A, then on B. Turn flight mode off on A, sync; then on B, sync | Both end with B's text (the later edit) |
| 2.2 | Offline on both: remove a prayer entry on A, then edit the theme on B. Go online, sync both | The entry is gone and the theme is B's, on both |
| 2.3 | Unstar a hymn on A while B is offline. B goes online and syncs | Still unstarred on both; the star does not come back |

## 3. Wrong device clock

| # | Steps | Expected |
|---|-------|----------|
| 3.1 | On B, turn off automatic time and set the date a month ahead. Sync once (this lets the app learn the real time) | Nothing visible |
| 3.2 | Edit a note on B, then edit the same note on A a minute later. Sync both | A's later edit wins on both. Without the clock guard, B's would win for a month |
| 3.3 | Put B's clock back to automatic | Nothing changes |

## 4. Choose what to sync

| # | Steps | Expected |
|---|-------|----------|
| 4.1 | On B: Sync everything off, Prayer list off. Add a prayer entry on A | It does not appear on B; everything else still syncs |
| 4.2 | Add a prayer entry on B while it is off, then turn Prayer list back on | Within a few seconds both devices have both entries |
| 4.3 | On A, import a hymn book from a file. Leave **Imported hymn book files** off | B does not offer it |
| 4.4 | Turn **Imported hymn book files** on on A | B offers it under From your other devices; Download installs it with the same name |
| 4.5 | Set A to **Manual** sync | Edits on A reach B only after A taps Sync now |

## 5. Delete your data

Settings → Delete your data. Before each test, make sure both devices have
notes and a prayer list.

| # | Steps on A | Expected |
|---|------------|----------|
| 5.1 | Prayer list, **This device** | A's list is empty; B and Drive keep theirs; Choose what to sync on A shows Prayer list off |
| 5.2 | Notes, **Google Drive** | A keeps its notes; Drive's app data shrinks; notes sync is off on A |
| 5.3 | Hymn favourites, **Both** | Gone on A and from Drive. B still syncs favourites, so its copy comes back to Drive and then to A: this is the expected, warned-about behaviour |
| 5.4 | Settings, **This device** | A's theme and text size go back to defaults |
| 5.5 | Sign out, open Delete your data | Only **This device** can be chosen |

## 6. Offline and battery

| # | Steps | Expected |
|---|-------|----------|
| 6.1 | Flight mode on A; add notes and prayers; close the app; flight mode off; open the app | Everything syncs shortly after opening; nothing is lost |
| 6.2 | Flight mode on, tap Sync now | An error shows; the app keeps working; automatic retries wait longer each time |
| 6.3 | Note the "Last synced" time in Settings → Sync, then turn pages for a few minutes in the Bible tab and check again | Unchanged: page turns never sync by themselves |

## When something fails

Note the device, the step, and the time, and whether Sync now shows an error
message. The Drive file names are listed in `CONTEXT.md` (sync section).
