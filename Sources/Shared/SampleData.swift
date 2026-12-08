import Foundation
import SwiftUI

struct Swatch: Hashable {
    let name: String
    let color: Color
}

struct Palette: Hashable {
    let title: String
    let swatches: [Swatch]
}

enum SampleData {
    /// Original, gentle notes. One is chosen per day.
    static let notes: [String] = [
        "Slow mornings are still productive ones.",
        "You are allowed to take up soft space.",
        "Small rituals make an ordinary day feel held.",
        "Rest is part of the work, not a reward for it.",
        "Let today be gentle and unhurried.",
        "Light a candle. Open the window. Begin again.",
        "Not every season is for blooming.",
        "Make room for the little things that make you, you.",
        "Collect moments, not just milestones.",
        "Be where your feet are.",
        "The kettle, the quiet, the first page. Start there.",
        "Kindness to yourself counts too.",
        "Some days the win is simply showing up softly.",
        "Your pace is the right pace.",
    ]

    static func note(for date: Date) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return notes[day % notes.count]
    }

    static let palettes: [Palette] = [
        Palette(title: "Sunday bakery", swatches: [
            Swatch(name: "oat milk", color: Color(hex: 0xF3E9DC)),
            Swatch(name: "biscotti", color: Color(hex: 0xDDBF9B)),
            Swatch(name: "cinnamon", color: Color(hex: 0xB07A57)),
            Swatch(name: "espresso", color: Color(hex: 0x5C4033)),
            Swatch(name: "fig", color: Color(hex: 0x8B5E6B)),
        ]),
        Palette(title: "Greenhouse", swatches: [
            Swatch(name: "linen", color: Color(hex: 0xF1EEE4)),
            Swatch(name: "eucalyptus", color: Color(hex: 0xB9C8B0)),
            Swatch(name: "sage", color: Color(hex: 0x8CA287)),
            Swatch(name: "moss", color: Color(hex: 0x5E7253)),
            Swatch(name: "terracotta", color: Color(hex: 0xC98A6B)),
        ]),
        Palette(title: "Peony season", swatches: [
            Swatch(name: "petal", color: Color(hex: 0xFBE4E1)),
            Swatch(name: "blush", color: Color(hex: 0xF1C3C0)),
            Swatch(name: "dried rose", color: Color(hex: 0xC98B8E)),
            Swatch(name: "mauve", color: Color(hex: 0x9C6E7A)),
            Swatch(name: "butter", color: Color(hex: 0xF5E3B3)),
        ]),
        Palette(title: "Rainy reading", swatches: [
            Swatch(name: "fog", color: Color(hex: 0xDCDDE3)),
            Swatch(name: "lilac", color: Color(hex: 0xC3B6D9)),
            Swatch(name: "slate", color: Color(hex: 0x7D7F99)),
            Swatch(name: "ink", color: Color(hex: 0x3B3950)),
            Swatch(name: "candle", color: Color(hex: 0xF0D9A8)),
        ]),
    ]

    static func palette(for date: Date) -> Palette {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return palettes[day % palettes.count]
    }

    static let todos: [TodoItem] = [
        TodoItem(title: "water the pothos", done: true),
        TodoItem(title: "matcha + journal"),
        TodoItem(title: "finish chapter 7"),
        TodoItem(title: "call grandma"),
        TodoItem(title: "fresh flowers for the desk"),
        TodoItem(title: "10 min stretch", done: true),
        TodoItem(title: "write three good things"),
    ]

    static var countdown: Countdown {
        let cal = Calendar.current
        let year = cal.component(.year, from: .now)
        var comps = DateComponents(year: year, month: 12, day: 25)
        var date = cal.date(from: comps) ?? .now
        if date < cal.startOfDay(for: .now) {
            comps.year = year + 1
            date = cal.date(from: comps) ?? .now
        }
        return Countdown(title: "cozy holidays", date: date, emoji: "🕯️")
    }
}
