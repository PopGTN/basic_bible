# Verse of the Day home-screen widget

Like YouVersion's widget: today's verse on the phone's home screen, new every
day at local midnight, opening the app's Verse of the Day screen when tapped.

## How it works

```
app (Dart)                          shared storage                 native widget
verseOfDayWidgetUpdaterProvider --> "verse_of_day_payload" JSON --> picks today's entry
  next 7 days of verses,            (Android SharedPreferences /    by the phone's date,
  reader's translation              iOS App Group UserDefaults)     redraws at midnight
```

- The app writes **a week of verses** at once, so the widget rolls over at
  midnight by itself even if the app is not opened. If the app is not opened
  for over a week, the widget says "Open Basic Bible to see today's verse".
- The app syncs 3 seconds after start-up (off the start-up path), and again
  when the date, the reader's translation or the downloaded verse list
  changes. It writes only when the payload changed.
- Payload format (`verse_of_day_widget_payload.dart`):

  ```json
  {"version": 1, "verses": [
    {"date": "2026-12-03", "text": "…", "reference": "John 3:16", "translation": "KJV"}
  ]}
  ```

  Bump `version` only for a change old widgets cannot read; they then show
  the "open the app" text instead of misreading it.
- Tapping opens `basicbible://app/verse-of-the-day`, which the router sends
  to `/home/verse-of-the-day` (`isVerseOfDayLink`).

Names shared between Dart and native code (`VerseOfDayWidgetIds`): the payload
key `verse_of_day_payload`, the Android class
`ca.joshuamc.basic_bible.VerseOfDayWidgetProvider`, the iOS kind
`VerseOfDayWidget` and the App Group `group.ca.joshuamc.basic_bible`.

## Android (wired up)

- `android/app/src/main/kotlin/.../VerseOfDayWidgetProvider.kt`: picks today's
  verse, sets a battery-friendly inexact alarm just after midnight, and redraws
  on time and time-zone changes.
- `res/layout/verse_of_day_widget.xml`, `res/xml/verse_of_day_widget_info.xml`:
  resizable 4x2 widget whose verse text shrinks to fit.
- Colours: the in-app card's amber gradient, dark-mode aware; on Android 12+
  it follows the wallpaper colours (Material You) instead.
- Strings in `values*/verse_of_day_widget.xml` (en, de, es, fr, zh).

## iOS (code ready, needs one-time Xcode setup)

`ios/VerseOfDayWidget/VerseOfDayWidget.swift` is the complete widget, but it
must be added to the Xcode project on a Mac:

1. Open `ios/Runner.xcworkspace` in Xcode.
2. File > New > Target > **Widget Extension**. Name it `VerseOfDayWidget`,
   untick "Include Live Activity" and "Include Configuration App Intent",
   and do **not** activate the new scheme if asked.
3. Replace the generated Swift file(s) in the new target with
   `ios/VerseOfDayWidget/VerseOfDayWidget.swift`.
4. Set the extension's deployment target to iOS 14.0 or later (the app can
   stay at 13).
5. For **both** the Runner and VerseOfDayWidget targets: Signing &
   Capabilities > + Capability > **App Groups**, and add
   `group.ca.joshuamc.basic_bible`.
6. In `lib/src/features/verse_of_day/application/verse_of_day_widget_sync.dart`,
   add iOS to `verseOfDayWidgetSupported`.
7. Run on a device, add the widget from the home screen, and check that it
   shows today's verse and opens the Verse of the Day screen.

Until then the app does not try to write the iOS widget data.
