import AppIntents
import Foundation

struct ToggleTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "Tick off a little thing"
    static var isDiscoverable = false

    @Parameter(title: "Item ID") var itemID: String

    init() {}
    init(id: UUID) { itemID = id.uuidString }

    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: itemID) { MoodStore.toggleTodo(id) }
        return .result()
    }
}

struct SipWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Log a glass of water"

    func perform() async throws -> some IntentResult {
        let now = MoodStore.waterGlasses
        MoodStore.waterGlasses = now >= MoodStore.waterGoal ? 0 : now + 1
        return .result()
    }
}

struct ToggleRitualIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle a ritual"
    static var isDiscoverable = false

    @Parameter(title: "Ritual") var ritual: String

    init() {}
    init(_ r: Ritual) { ritual = r.rawValue }

    func perform() async throws -> some IntentResult {
        if let r = Ritual(rawValue: ritual) { MoodStore.toggleRitual(r) }
        return .result()
    }
}
