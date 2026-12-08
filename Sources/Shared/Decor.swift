import SwiftUI

// MARK: - Paper

/// Warm paper with a subtle, deterministic grain so it never looks flat.
struct PaperBackground: View {
    let theme: MoodTheme
    var body: some View {
        ZStack {
            LinearGradient(colors: [theme.paper, theme.paperShade],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Grain(dark: theme.isDark)
        }
    }
}

struct Grain: View {
    var dark: Bool
    var body: some View {
        Canvas { ctx, size in
            var rng = SeededRandom(seed: 7)
            let count = Int(size.width * size.height / 55)
            for _ in 0..<count {
                let x = rng.next() * size.width
                let y = rng.next() * size.height
                let r = 0.4 + rng.next() * 0.6
                let o = 0.025 + rng.next() * 0.05
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                         with: .color((dark ? Color.white : Color.brown).opacity(o)))
            }
        }
        .allowsHitTesting(false)
    }
}

struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed &* 0x9E3779B97F4A7C15 | 1 }
    mutating func next() -> Double {
        state ^= state << 13; state ^= state >> 7; state ^= state << 17
        return Double(state % 10_000) / 10_000
    }
}

// MARK: - Washi tape

struct TapeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let teeth = 5
        let step = rect.height / CGFloat(teeth)
        let depth: CGFloat = 2.5
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        for i in 0..<teeth {
            let y = rect.minY + CGFloat(i) * step
            p.addLine(to: CGPoint(x: rect.maxX - depth, y: y + step / 2))
            p.addLine(to: CGPoint(x: rect.maxX, y: y + step))
        }
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        for i in (0..<teeth).reversed() {
            let y = rect.minY + CGFloat(i) * step
            p.addLine(to: CGPoint(x: rect.minX + depth, y: y + step / 2))
            p.addLine(to: CGPoint(x: rect.minX, y: y))
        }
        p.closeSubpath()
        return p
    }
}

struct WashiTape: View {
    var color: Color
    var width: CGFloat = 54
    var angle: Double = -6
    var body: some View {
        TapeShape()
            .fill(color.opacity(0.78))
            .overlay(
                Canvas { ctx, size in
                    var x: CGFloat = -size.height
                    while x < size.width {
                        var p = Path()
                        p.move(to: CGPoint(x: x, y: size.height))
                        p.addLine(to: CGPoint(x: x + size.height, y: 0))
                        ctx.stroke(p, with: .color(.white.opacity(0.22)), lineWidth: 2)
                        x += 7
                    }
                }
                .clipShape(TapeShape())
            )
            .frame(width: width, height: 15)
            .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
            .rotationEffect(.degrees(angle))
    }
}

// MARK: - Pressed flower sprig

struct PressedSprig: View {
    var stem: Color
    var petal: Color
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            var stemPath = Path()
            stemPath.move(to: CGPoint(x: w * 0.15, y: h))
            stemPath.addQuadCurve(to: CGPoint(x: w * 0.7, y: h * 0.12),
                                  control: CGPoint(x: w * 0.25, y: h * 0.35))
            ctx.stroke(stemPath, with: .color(stem), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))

            // leaves along the stem
            let leaves: [(CGFloat, CGFloat, Double)] = [
                (0.22, 0.78, -40), (0.30, 0.60, 35), (0.36, 0.45, -50), (0.48, 0.30, 30)
            ]
            for (lx, ly, rot) in leaves {
                var leaf = Path(ellipseIn: CGRect(x: -w * 0.09, y: -h * 0.035, width: w * 0.18, height: h * 0.07))
                leaf = leaf.applying(CGAffineTransform(rotationAngle: rot * .pi / 180))
                leaf = leaf.applying(CGAffineTransform(translationX: w * lx, y: h * ly))
                ctx.fill(leaf, with: .color(stem.opacity(0.6)))
            }

            // five-petal blooms: one open flower at the tip, a smaller one on a side shoot
            func bloom(_ c: CGPoint, _ r: CGFloat) {
                for i in 0..<5 {
                    let a = Double(i) / 5 * 2 * .pi
                    var petalPath = Path(ellipseIn: CGRect(x: -r * 0.42, y: -r, width: r * 0.84, height: r))
                    petalPath = petalPath.applying(CGAffineTransform(rotationAngle: a))
                    petalPath = petalPath.applying(CGAffineTransform(translationX: c.x, y: c.y))
                    ctx.fill(petalPath, with: .color(petal))
                    ctx.stroke(petalPath, with: .color(stem.opacity(0.25)), lineWidth: 0.4)
                }
                ctx.fill(Path(ellipseIn: CGRect(x: c.x - r * 0.22, y: c.y - r * 0.22, width: r * 0.44, height: r * 0.44)),
                         with: .color(stem))
            }
            var shoot = Path()
            shoot.move(to: CGPoint(x: w * 0.30, y: h * 0.56))
            shoot.addQuadCurve(to: CGPoint(x: w * 0.12, y: h * 0.34), control: CGPoint(x: w * 0.16, y: h * 0.5))
            ctx.stroke(shoot, with: .color(stem), style: StrokeStyle(lineWidth: 0.9, lineCap: .round))
            bloom(CGPoint(x: w * 0.12, y: h * 0.34), w * 0.16)
            bloom(CGPoint(x: w * 0.7, y: h * 0.12), w * 0.24)
        }
    }
}

// MARK: - Sparkle

struct Sparkle: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        let k = r * 0.22
        var p = Path()
        p.move(to: CGPoint(x: c.x, y: c.y - r))
        p.addQuadCurve(to: CGPoint(x: c.x + r, y: c.y), control: CGPoint(x: c.x + k, y: c.y - k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y + r), control: CGPoint(x: c.x + k, y: c.y + k))
        p.addQuadCurve(to: CGPoint(x: c.x - r, y: c.y), control: CGPoint(x: c.x - k, y: c.y + k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - r), control: CGPoint(x: c.x - k, y: c.y - k))
        return p
    }
}

// MARK: - Dreamy procedural "film photos" used before the person adds their own

enum DreamScene: Int, CaseIterable {
    case goldenHour, seaGlass, lavenderField, snowMorning, cherryBlossom

    var caption: String {
        switch self {
        case .goldenHour: return "golden hour"
        case .seaGlass: return "sea glass days"
        case .lavenderField: return "lavender fields"
        case .snowMorning: return "first snow"
        case .cherryBlossom: return "blossom walk"
        }
    }

    var sky: [Color] {
        switch self {
        case .goldenHour: return [Color(hex: 0xF6C9A0), Color(hex: 0xEFA68A), Color(hex: 0xD98E8A)]
        case .seaGlass: return [Color(hex: 0xCFE3E2), Color(hex: 0xA9CBCB), Color(hex: 0x86AFB4)]
        case .lavenderField: return [Color(hex: 0xE9DDF0), Color(hex: 0xCDB9E0), Color(hex: 0xF2C9C4)]
        case .snowMorning: return [Color(hex: 0xEEF1F4), Color(hex: 0xD9E0E8), Color(hex: 0xC8D2DD)]
        case .cherryBlossom: return [Color(hex: 0xFBE3E4), Color(hex: 0xF5CBD0), Color(hex: 0xE9B5BE)]
        }
    }

    var hill: Color {
        switch self {
        case .goldenHour: return Color(hex: 0x9B6B5A)
        case .seaGlass: return Color(hex: 0x5E8E95)
        case .lavenderField: return Color(hex: 0x8E77B0)
        case .snowMorning: return Color(hex: 0xF7F9FB)
        case .cherryBlossom: return Color(hex: 0x9FB394)
        }
    }

    var sun: Color {
        switch self {
        case .snowMorning: return Color.white.opacity(0.9)
        case .seaGlass: return Color(hex: 0xF4F1E6)
        default: return Color(hex: 0xFFF1DC)
        }
    }
}

struct DreamPhoto: View {
    let scene: DreamScene
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(Gradient(colors: scene.sky),
                                           startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            // soft sun with halo
            let sun = CGPoint(x: w * 0.66, y: h * 0.42)
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - w * 0.3, y: sun.y - w * 0.3, width: w * 0.6, height: w * 0.6)),
                     with: .radialGradient(Gradient(colors: [scene.sun.opacity(0.55), .clear]),
                                           center: sun, startRadius: 0, endRadius: w * 0.3))
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - w * 0.09, y: sun.y - w * 0.09, width: w * 0.18, height: w * 0.18)),
                     with: .color(scene.sun))
            // two layered hills
            for (i, depth) in [0.62, 0.74].enumerated() {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: h * depth))
                p.addCurve(to: CGPoint(x: w, y: h * (depth - 0.04)),
                           control1: CGPoint(x: w * 0.3, y: h * (depth - 0.14)),
                           control2: CGPoint(x: w * 0.65, y: h * (depth + 0.08)))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: 0, y: h))
                p.closeSubpath()
                ctx.fill(p, with: .color(scene.hill.opacity(i == 0 ? 0.45 : 0.85)))
            }
            // film haze
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white.opacity(0.08)))
        }
    }
}

// MARK: - Widget chrome used by the in-app gallery and preview renderer

enum CardSize {
    case small, medium, large
    var size: CGSize {
        switch self {
        case .small: return CGSize(width: 170, height: 170)
        case .medium: return CGSize(width: 364, height: 170)
        case .large: return CGSize(width: 364, height: 382)
        }
    }
}

/// Recreates what WidgetKit draws around a widget so the gallery looks like the desktop.
struct WidgetChrome<Content: View>: View {
    let theme: MoodTheme
    let size: CardSize
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(16)
            .frame(width: size.size.width, height: size.size.height)
            .background(PaperBackground(theme: theme))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(theme.isDark ? 0.06 : 0.5), lineWidth: 0.5))
            .shadow(color: Color.black.opacity(0.10), radius: 14, y: 8)
    }
}
