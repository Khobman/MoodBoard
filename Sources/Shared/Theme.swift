import SwiftUI

/// A soft, curated colour story. Every widget is drawn from one of these.
struct MoodTheme: Identifiable, Hashable {
    let id: String
    let name: String
    let blurb: String
    let paper: Color
    let paperShade: Color
    let ink: Color
    let inkSoft: Color
    let accent: Color
    let accentSoft: Color
    let tape: Color
    let isDark: Bool

    static let latte = MoodTheme(
        id: "latte", name: "Oat Latte", blurb: "cream, cinnamon & slow mornings",
        paper: Color(hex: 0xF7F0E6), paperShade: Color(hex: 0xEFE3D2),
        ink: Color(hex: 0x4A3A2E), inkSoft: Color(hex: 0x8C7764),
        accent: Color(hex: 0xB9805A), accentSoft: Color(hex: 0xE6CDB4),
        tape: Color(hex: 0xD9B99B), isDark: false)

    static let sage = MoodTheme(
        id: "sage", name: "Sage Garden", blurb: "linen, eucalyptus & open windows",
        paper: Color(hex: 0xF1F2EA), paperShade: Color(hex: 0xE2E6D6),
        ink: Color(hex: 0x37443A), inkSoft: Color(hex: 0x76836F),
        accent: Color(hex: 0x7F9673), accentSoft: Color(hex: 0xCAD5BE),
        tape: Color(hex: 0xB7C4A6), isDark: false)

    static let blush = MoodTheme(
        id: "blush", name: "Dried Rose", blurb: "peonies, ribbon & handwritten notes",
        paper: Color(hex: 0xFBF1EE), paperShade: Color(hex: 0xF3DFDA),
        ink: Color(hex: 0x5B3A3F), inkSoft: Color(hex: 0x9E7A7E),
        accent: Color(hex: 0xC98B8E), accentSoft: Color(hex: 0xEFC9C6),
        tape: Color(hex: 0xE8B4B0), isDark: false)

    static let dusk = MoodTheme(
        id: "dusk", name: "Lavender Dusk", blurb: "candlelight, rain & late-night pages",
        paper: Color(hex: 0x2E2A3B), paperShade: Color(hex: 0x221F2D),
        ink: Color(hex: 0xEDE6F2), inkSoft: Color(hex: 0xA79FB8),
        accent: Color(hex: 0xC3A9E0), accentSoft: Color(hex: 0x4A4360),
        tape: Color(hex: 0x8F7BAE), isDark: true)

    static let all: [MoodTheme] = [.latte, .sage, .blush, .dusk]

    static func named(_ id: String?) -> MoodTheme {
        all.first { $0.id == id } ?? .latte
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

/// Typography: New York serif for headings, Bradley Hand for "handwritten" notes,
/// rounded SF for tiny labels.
enum MoodFont {
    static func serif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
    static func serifItalic(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .serif).italic()
    }
    static func hand(_ size: CGFloat) -> Font {
        .custom("Bradley Hand", size: size)
    }
    static func label(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

/// Little uppercase, letter-spaced caption used across cards ("TODAY", "COLOR STORY"...).
struct Eyebrow: View {
    let text: String
    let theme: MoodTheme
    var body: some View {
        Text(text.uppercased())
            .font(MoodFont.label(8.5, weight: .semibold))
            .tracking(1.6)
            .foregroundStyle(theme.inkSoft)
    }
}
