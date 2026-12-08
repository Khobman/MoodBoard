import AppKit
import SwiftUI

/// `Moodboard --render-previews <dir>` writes PNGs of every widget with real SwiftUI
/// (used by CI so previews always match the code).
@MainActor
enum PreviewRenderer {
    static func run(into dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let data = BoardData.demo

        for theme in MoodTheme.all {
            let board = BoardLayout(theme: theme, data: data)
                .padding(56)
                .background(Wallpaper(theme: theme))
                .environment(\.colorScheme, theme.isDark ? .dark : .light)
            write(board, to: dir.appendingPathComponent("board-\(theme.id).png"))
        }

        let theme = MoodTheme.latte
        let singles: [(String, AnyView)] = [
            ("note-medium", AnyView(WidgetChrome(theme: theme, size: .medium) { NoteCard(theme: theme, size: .medium, note: SampleData.note(for: data.date), date: data.date) })),
            ("polaroid-large", AnyView(WidgetChrome(theme: theme, size: .large) { PolaroidCard(theme: theme, size: .large, photos: data.photos) })),
            ("todo-large", AnyView(WidgetChrome(theme: theme, size: .large) { TodoCard(theme: theme, size: .large, items: data.todos) })),
            ("weather-medium", AnyView(WidgetChrome(theme: theme, size: .medium) { WeatherCard(theme: theme, size: .medium, weather: data.weather) })),
            ("rituals-medium", AnyView(WidgetChrome(theme: theme, size: .medium) { RitualsCard(theme: theme, size: .medium, water: data.water, done: data.rituals) })),
            ("palette-medium", AnyView(WidgetChrome(theme: theme, size: .medium) { PaletteCard(theme: theme, size: .medium, palette: SampleData.palette(for: data.date)) })),
            ("calendar-medium", AnyView(WidgetChrome(theme: theme, size: .medium) { CalendarCard(theme: theme, size: .medium, date: data.date) })),
            ("countdown-small", AnyView(WidgetChrome(theme: theme, size: .small) { CountdownCard(theme: theme, size: .small, countdown: data.countdown) })),
        ]
        for (name, view) in singles {
            write(view.padding(30).background(Wallpaper(theme: theme)), to: dir.appendingPathComponent("\(name).png"))
        }
    }

    private static func write<V: View>(_ view: V, to url: URL) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        guard let cg = renderer.cgImage,
              let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
            print("✗ failed \(url.lastPathComponent)")
            return
        }
        try? png.write(to: url)
        print("✓ \(url.lastPathComponent) \(cg.width)x\(cg.height)")
    }
}
