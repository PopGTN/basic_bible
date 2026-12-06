// Verse of the Day home-screen widget (WidgetKit, iOS 14+).
//
// NOT YET IN THE XCODE PROJECT: see docs/verse_of_day_widget.md for the
// one-time Xcode steps (widget extension target + App Group).
//
// The app writes about a week of verses as JSON into the shared App Group
// (verse_of_day_widget_sync.dart). The timeline below has one entry per day at
// local midnight, so the widget changes by itself without the app running, as
// the Android widget does.

import SwiftUI
import WidgetKit

// Must match VerseOfDayWidgetIds in Dart.
private let appGroup = "group.ca.joshuamc.basic_bible"
private let payloadKey = "verse_of_day_payload"
private let widgetKind = "VerseOfDayWidget"
// Must match kWidgetPayloadVersion in Dart.
private let supportedPayloadVersion = 1
// Handled by the app router (isVerseOfDayLink).
private let openLink = URL(string: "basicbible://app/verse-of-the-day")!

struct WidgetVerse: Decodable {
    let date: String
    let text: String
    let reference: String
    let translation: String
}

private struct Payload: Decodable {
    let version: Int
    let verses: [WidgetVerse]
}

enum VerseStore {
    /// The verses the app saved, or none if missing or from a newer app.
    static func load() -> [String: WidgetVerse] {
        guard
            let json = UserDefaults(suiteName: appGroup)?.string(forKey: payloadKey),
            let data = json.data(using: .utf8),
            let payload = try? JSONDecoder().decode(Payload.self, from: data),
            payload.version == supportedPayloadVersion
        else { return [:] }
        return Dictionary(payload.verses.map { ($0.date, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// `yyyy-MM-dd` in the phone's time zone, as WidgetVerse.dateKey in Dart.
    static func key(for date: Date) -> String { formatter.string(from: date) }

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: WidgetVerse?
}

struct VerseProvider: TimelineProvider {
    static let sample = WidgetVerse(
        date: "",
        text: "For God so loved the world, that he gave his only begotten Son, that whosoever believeth in him should not perish, but have everlasting life.",
        reference: "John 3:16",
        translation: "KJV"
    )

    func placeholder(in context: Context) -> VerseEntry {
        VerseEntry(date: Date(), verse: Self.sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        let today = VerseStore.load()[VerseStore.key(for: Date())]
        // The widget gallery shows the sample until the app has written data.
        completion(VerseEntry(date: Date(), verse: today ?? (context.isPreview ? Self.sample : nil)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<VerseEntry>) -> Void) {
        let verses = VerseStore.load()
        let calendar = Calendar.current
        let now = Date()
        var entries = [VerseEntry(date: now, verse: verses[VerseStore.key(for: now)])]
        var day = calendar.startOfDay(for: now)
        for _ in 0..<7 {
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
            entries.append(VerseEntry(date: day, verse: verses[VerseStore.key(for: day)]))
        }
        // Ask again after the last day; the app also reloads the timeline
        // whenever it writes new verses.
        completion(Timeline(entries: entries, policy: .after(day)))
    }
}

struct VerseOfDayWidgetView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetFamily) private var family
    let entry: VerseEntry

    // The in-app card's colours for the default (amber) theme.
    private var textColor: Color {
        colorScheme == .dark ? Color(red: 1.0, green: 0.867, blue: 0.698) : Color(red: 0.384, green: 0.251, blue: 0.0)
    }

    private var background: LinearGradient {
        let colors = colorScheme == .dark
            ? [Color(red: 0.384, green: 0.251, blue: 0.0), Color(red: 0.275, green: 0.282, blue: 0.114)]
            : [Color(red: 1.0, green: 0.867, blue: 0.698), Color(red: 0.878, green: 0.902, blue: 0.725)]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Verse of the Day")
                .font(.caption.weight(.bold))
                .lineLimit(1)
            if let verse = entry.verse {
                Text(verse.text)
                    .font(.system(family == .systemSmall ? .footnote : .body, design: .serif))
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                Text("\(verse.reference) · \(verse.translation)")
                    .font(.caption.weight(.bold))
                    .lineLimit(1)
            } else {
                Text("Open Basic Bible to see today's verse.")
                    .font(.callout)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
        .foregroundColor(textColor)
        .widgetBackground(background)
        .widgetURL(openLink)
    }
}

private extension View {
    /// iOS 17 needs the background declared with containerBackground (which
    /// also adds the system's margins); earlier versions pad and paint it.
    @ViewBuilder
    func widgetBackground<Background: View>(_ background: Background) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            containerBackground(for: .widget) { background }
        } else {
            padding().background(background)
        }
    }
}

@main
struct VerseOfDayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: widgetKind, provider: VerseProvider()) { entry in
            VerseOfDayWidgetView(entry: entry)
        }
        .configurationDisplayName("Verse of the Day")
        .description("Today's verse on your home screen, new every day.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
