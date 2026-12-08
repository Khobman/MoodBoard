import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

struct TodoItem: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var done: Bool = false
}

struct Countdown: Codable, Hashable {
    var title: String
    var date: Date
    var emoji: String

    var daysLeft: Int {
        let cal = Calendar.current
        let from = cal.startOfDay(for: .now)
        let to = cal.startOfDay(for: date)
        return max(0, cal.dateComponents([.day], from: from, to: to).day ?? 0)
    }
}

struct Place: Codable, Hashable {
    var name: String
    var latitude: Double
    var longitude: Double
    static let toronto = Place(name: "Toronto", latitude: 43.6532, longitude: -79.3832)
}

enum Ritual: String, CaseIterable, Codable {
    case tea, journal, walk, stretch
    var label: String {
        switch self {
        case .tea: return "tea"
        case .journal: return "journal"
        case .walk: return "walk"
        case .stretch: return "stretch"
        }
    }
    var symbol: String {
        switch self {
        case .tea: return "cup.and.saucer.fill"
        case .journal: return "book.closed.fill"
        case .walk: return "leaf.fill"
        case .stretch: return "figure.mind.and.body"
        }
    }
}

/// Everything the app and the widgets share, kept in the app-group defaults.
enum MoodStore {
    static let groupID = "group.com.khobman.moodboard"
    static let waterGoal = 8

    static var defaults: UserDefaults {
        UserDefaults(suiteName: groupID) ?? .standard
    }

    static var sharedContainer: URL {
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            return url
        }
        let fallback = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Moodboard", isDirectory: true)
        try? FileManager.default.createDirectory(at: fallback, withIntermediateDirectories: true)
        return fallback
    }

    // MARK: Theme

    static var themeID: String {
        get { defaults.string(forKey: "themeID") ?? MoodTheme.latte.id }
        set { defaults.set(newValue, forKey: "themeID") }
    }

    // MARK: Todos

    static var todos: [TodoItem] {
        get { decode([TodoItem].self, key: "todos") ?? SampleData.todos }
        set { encode(newValue, key: "todos") }
    }

    static func toggleTodo(_ id: UUID) {
        var items = todos
        if let i = items.firstIndex(where: { $0.id == id }) {
            items[i].done.toggle()
            todos = items
        }
    }

    // MARK: Countdown

    static var countdown: Countdown {
        get { decode(Countdown.self, key: "countdown") ?? SampleData.countdown }
        set { encode(newValue, key: "countdown") }
    }

    // MARK: Weather place

    static var place: Place {
        get { decode(Place.self, key: "place") ?? .toronto }
        set { encode(newValue, key: "place") }
    }

    // MARK: Daily rituals (reset each day)

    private static var todayKey: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: .now)
    }

    static var waterGlasses: Int {
        get { defaults.string(forKey: "ritualDay") == todayKey ? defaults.integer(forKey: "water") : 0 }
        set { stampToday(); defaults.set(min(max(newValue, 0), waterGoal), forKey: "water") }
    }

    static func ritualDone(_ r: Ritual) -> Bool {
        defaults.string(forKey: "ritualDay") == todayKey && defaults.bool(forKey: "ritual.\(r.rawValue)")
    }

    static func toggleRitual(_ r: Ritual) {
        let now = !ritualDone(r)
        stampToday()
        defaults.set(now, forKey: "ritual.\(r.rawValue)")
    }

    private static func stampToday() {
        guard defaults.string(forKey: "ritualDay") != todayKey else { return }
        defaults.set(todayKey, forKey: "ritualDay")
        defaults.set(0, forKey: "water")
        for r in Ritual.allCases { defaults.set(false, forKey: "ritual.\(r.rawValue)") }
    }

    // MARK: Helpers

    static func reloadWidgets() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    private static func decode<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func encode<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }
}
