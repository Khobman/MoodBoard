import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Per-widget mood picker ("Edit Widget…")

enum ThemeChoice: String, AppEnum {
    case app, latte, sage, blush, dusk

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Mood"
    static var caseDisplayRepresentations: [ThemeChoice: DisplayRepresentation] = [
        .app: "Same as the app",
        .latte: "Oat Latte",
        .sage: "Sage Garden",
        .blush: "Dried Rose",
        .dusk: "Lavender Dusk",
    ]

    var theme: MoodTheme {
        self == .app ? MoodTheme.named(MoodStore.themeID) : MoodTheme.named(rawValue)
    }
}

struct MoodConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Choose a mood"
    static var description = IntentDescription("Pick the colour story for this widget.")

    @Parameter(title: "Mood", default: .app)
    var mood: ThemeChoice

    init() {}
}

// MARK: - Timeline

struct MoodEntry: TimelineEntry {
    var date: Date
    var theme: MoodTheme
    var weather: WeatherSnapshot = .sample
    var todos: [TodoItem] = []
    var water: Int = 0
    var rituals: Set<Ritual> = []
    var countdown: Countdown = SampleData.countdown
    var photos: [PolaroidPhoto] = []

    static func make(date: Date, theme: MoodTheme, weather: WeatherSnapshot = .sample, photoOffset: Int = 0) -> MoodEntry {
        MoodEntry(date: date,
                  theme: theme,
                  weather: weather,
                  todos: MoodStore.todos,
                  water: MoodStore.waterGlasses,
                  rituals: Set(Ritual.allCases.filter(MoodStore.ritualDone)),
                  countdown: MoodStore.countdown,
                  photos: PolaroidPhoto.current(count: 4, offset: photoOffset))
    }
}

enum Refresh { case midnight, hourly, weather }

struct MoodProvider: AppIntentTimelineProvider {
    var refresh: Refresh = .midnight

    func placeholder(in context: Context) -> MoodEntry {
        MoodEntry.make(date: .now, theme: .latte)
    }

    func snapshot(for configuration: MoodConfigIntent, in context: Context) async -> MoodEntry {
        let weather = (refresh == .weather && !context.isPreview) ? await WeatherService.fetch(MoodStore.place) : .sample
        return MoodEntry.make(date: .now, theme: configuration.mood.theme, weather: weather)
    }

    func timeline(for configuration: MoodConfigIntent, in context: Context) async -> Timeline<MoodEntry> {
        let now = Date.now
        let cal = Calendar.current
        let midnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now)
        switch refresh {
        case .weather:
            let weather = await WeatherService.fetch(MoodStore.place)
            let entry = MoodEntry.make(date: now, theme: configuration.mood.theme, weather: weather)
            return Timeline(entries: [entry], policy: .after(now.addingTimeInterval(45 * 60)))
        case .hourly:
            // A new polaroid on top every hour.
            let entries = (0..<6).map { h in
                MoodEntry.make(date: now.addingTimeInterval(Double(h) * 3600),
                               theme: configuration.mood.theme, photoOffset: h)
            }
            return Timeline(entries: entries, policy: .atEnd)
        case .midnight:
            let entry = MoodEntry.make(date: now, theme: configuration.mood.theme)
            return Timeline(entries: [entry], policy: .after(midnight))
        }
    }
}

// MARK: - Widgets

private extension WidgetFamily {
    var card: CardSize {
        switch self {
        case .systemSmall: return .small
        case .systemLarge, .systemExtraLarge: return .large
        default: return .medium
        }
    }
}

private struct Paper: ViewModifier {
    let theme: MoodTheme
    func body(content: Content) -> some View {
        content.containerBackground(for: .widget) { PaperBackground(theme: theme) }
    }
}

private extension View {
    func paper(_ theme: MoodTheme) -> some View { modifier(Paper(theme: theme)) }
}

struct NoteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.note", intent: MoodConfigIntent.self, provider: MoodProvider()) { e in
            FamilyReader { NoteCard(theme: e.theme, size: $0, note: SampleData.note(for: e.date), date: e.date) }
                .paper(e.theme)
        }
        .configurationDisplayName("Daily note")
        .description("A gentle line for the day, on cream paper.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct PolaroidWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.polaroid", intent: MoodConfigIntent.self, provider: MoodProvider(refresh: .hourly)) { e in
            FamilyReader { PolaroidCard(theme: e.theme, size: $0, photos: e.photos) }
                .paper(e.theme)
        }
        .configurationDisplayName("Memories")
        .description("Your photos as taped-up polaroids. Add photos in the Moodboard app.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct CalendarWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.calendar", intent: MoodConfigIntent.self, provider: MoodProvider()) { e in
            FamilyReader { CalendarCard(theme: e.theme, size: $0, date: e.date) }
                .paper(e.theme)
        }
        .configurationDisplayName("Soft calendar")
        .description("A handwritten month with today circled.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct WeatherWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.weather", intent: MoodConfigIntent.self, provider: MoodProvider(refresh: .weather)) { e in
            FamilyReader { WeatherCard(theme: e.theme, size: $0, weather: e.weather) }
                .paper(e.theme)
        }
        .configurationDisplayName("Cloud diary")
        .description("Today's weather, told softly, with a cozy suggestion.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct RitualsWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.rituals", intent: MoodConfigIntent.self, provider: MoodProvider()) { e in
            FamilyReader { RitualsCard(theme: e.theme, size: $0, water: e.water, done: e.rituals) }
                .paper(e.theme)
        }
        .configurationDisplayName("Little rituals")
        .description("Tap to log water, tea, journaling and walks.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct TodoWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.todo", intent: MoodConfigIntent.self, provider: MoodProvider()) { e in
            FamilyReader { TodoCard(theme: e.theme, size: $0, items: e.todos) }
                .paper(e.theme)
        }
        .configurationDisplayName("Today's little things")
        .description("A short list you can tick off right on your desktop.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct PaletteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.palette", intent: MoodConfigIntent.self, provider: MoodProvider()) { e in
            FamilyReader { PaletteCard(theme: e.theme, size: $0, palette: SampleData.palette(for: e.date)) }
                .paper(e.theme)
        }
        .configurationDisplayName("Color story")
        .description("A curated five-colour palette, new each day.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "Moodboard.countdown", intent: MoodConfigIntent.self, provider: MoodProvider()) { e in
            FamilyReader { CountdownCard(theme: e.theme, size: $0, countdown: e.countdown) }
                .paper(e.theme)
        }
        .configurationDisplayName("Looking forward to")
        .description("Count the sleeps until something lovely.")
        .supportedFamilies([.systemSmall])
    }
}

/// Hands the current widget family to a card as a `CardSize`.
struct FamilyReader<Content: View>: View {
    @Environment(\.widgetFamily) private var family
    @ViewBuilder var content: (CardSize) -> Content
    var body: some View { content(family.card) }
}

@main
struct MoodboardWidgetBundle: WidgetBundle {
    var body: some Widget {
        NoteWidget()
        PolaroidWidget()
        CalendarWidget()
        WeatherWidget()
        RitualsWidget()
        TodoWidget()
        PaletteWidget()
        CountdownWidget()
    }
}
