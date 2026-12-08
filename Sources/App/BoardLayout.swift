import SwiftUI

/// Snapshot of everything the cards show, read from the shared store.
struct BoardData {
    var date: Date = .now
    var weather: WeatherSnapshot = .sample
    var todos: [TodoItem] = MoodStore.todos
    var water: Int = MoodStore.waterGlasses
    var rituals: Set<Ritual> = Set(Ritual.allCases.filter(MoodStore.ritualDone))
    var countdown: Countdown = MoodStore.countdown
    var photos: [PolaroidPhoto] = PolaroidPhoto.current(count: 4)

    /// Fixed, pretty data for marketing-style previews.
    static var demo: BoardData {
        var d = BoardData()
        d.todos = SampleData.todos
        d.water = 5
        d.rituals = [.tea, .journal]
        d.countdown = SampleData.countdown
        d.photos = PolaroidPhoto.current(count: 4)
        return d
    }
}

/// The whole collection arranged like a curated desktop.
struct BoardLayout: View {
    let theme: MoodTheme
    let data: BoardData
    var spacing: CGFloat = 22

    var body: some View {
        HStack(alignment: .top, spacing: spacing) {
            leftColumn
            middleColumn
            rightColumn
        }
    }

    private var leftColumn: some View {
        VStack(spacing: spacing) {
            WidgetChrome(theme: theme, size: .medium) {
                NoteCard(theme: theme, size: .medium, note: SampleData.note(for: data.date), date: data.date)
            }
            HStack(spacing: spacing) {
                WidgetChrome(theme: theme, size: .small) { CalendarCard(theme: theme, size: .small, date: data.date) }
                WidgetChrome(theme: theme, size: .small) { CountdownCard(theme: theme, size: .small, countdown: data.countdown) }
            }
            WidgetChrome(theme: theme, size: .large) { TodoCard(theme: theme, size: .large, items: data.todos) }
        }
    }

    private var middleColumn: some View {
        VStack(spacing: spacing) {
            WidgetChrome(theme: theme, size: .large) { PolaroidCard(theme: theme, size: .large, photos: data.photos) }
            WidgetChrome(theme: theme, size: .medium) { WeatherCard(theme: theme, size: .medium, weather: data.weather) }
            WidgetChrome(theme: theme, size: .medium) { CalendarCard(theme: theme, size: .medium, date: data.date) }
        }
    }

    /// Four rows of small/medium cards, spaced so the column ends level with the others.
    private var rightSpacing: CGFloat {
        let tall: CGFloat = 170 + 170 + 382 + 2 * spacing
        return (tall - 4 * 170) / 3
    }

    private var tomorrowNote: String { SampleData.note(for: data.date.addingTimeInterval(86_400)) }
    private var rotatedPhotos: [PolaroidPhoto] { Array(data.photos.dropFirst(2)) + data.photos }

    private var rightColumn: some View {
        VStack(spacing: rightSpacing) {
            HStack(spacing: spacing) {
                WidgetChrome(theme: theme, size: .small) { NoteCard(theme: theme, size: .small, note: tomorrowNote, date: data.date) }
                WidgetChrome(theme: theme, size: .small) { PolaroidCard(theme: theme, size: .small, photos: rotatedPhotos) }
            }
            WidgetChrome(theme: theme, size: .medium) { PaletteCard(theme: theme, size: .medium, palette: SampleData.palette(for: data.date)) }
            WidgetChrome(theme: theme, size: .medium) { RitualsCard(theme: theme, size: .medium, water: data.water, done: data.rituals) }
            HStack(spacing: spacing) {
                WidgetChrome(theme: theme, size: .small) { WeatherCard(theme: theme, size: .small, weather: data.weather) }
                WidgetChrome(theme: theme, size: .small) { RitualsCard(theme: theme, size: .small, water: data.water, done: data.rituals) }
            }
        }
    }
}

/// Dreamy blurred wallpaper behind the board.
struct Wallpaper: View {
    let theme: MoodTheme
    var body: some View {
        ZStack {
            LinearGradient(colors: theme.isDark
                           ? [Color(hex: 0x1B1824), Color(hex: 0x2B2338)]
                           : [theme.paperShade, theme.accentSoft.opacity(0.9)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                Circle().fill(theme.accent.opacity(0.35)).frame(width: w * 0.5).blur(radius: 90).position(x: w * 0.15, y: h * 0.2)
                Circle().fill(theme.tape.opacity(0.45)).frame(width: w * 0.45).blur(radius: 100).position(x: w * 0.85, y: h * 0.8)
                Circle().fill(Color.white.opacity(theme.isDark ? 0.05 : 0.35)).frame(width: w * 0.35).blur(radius: 80).position(x: w * 0.6, y: h * 0.15)
            }
            Grain(dark: theme.isDark).opacity(0.6)
        }
    }
}
