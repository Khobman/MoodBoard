import SwiftUI

/// "Little rituals": tap to log water and tick off tiny daily habits.
struct RitualsCard: View {
    let theme: MoodTheme
    let size: CardSize
    let water: Int
    let done: Set<Ritual>

    var body: some View {
        switch size {
        case .small: small
        default: medium
        }
    }

    private var waterRow: some View {
        Button(intent: SipWaterIntent()) {
            HStack(spacing: size == .small ? 3 : 5) {
                ForEach(0..<MoodStore.waterGoal, id: \.self) { i in
                    Image(systemName: i < water ? "drop.fill" : "drop")
                        .font(.system(size: size == .small ? 11 : 13, weight: .light))
                        .foregroundStyle(i < water ? theme.accent : theme.inkSoft.opacity(0.45))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func chip(_ r: Ritual) -> some View {
        let on = done.contains(r)
        return Button(intent: ToggleRitualIntent(r)) {
            HStack(spacing: 4) {
                Image(systemName: r.symbol).font(.system(size: 9))
                Text(r.label).font(MoodFont.label(10))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity)
            .foregroundStyle(on ? theme.paper : theme.ink)
            .background(Capsule().fill(on ? theme.accent : theme.accentSoft.opacity(theme.isDark ? 0.8 : 0.55)))
        }
        .buttonStyle(.plain)
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "little rituals", theme: theme)
            Text("\(water) of \(MoodStore.waterGoal) glasses")
                .font(MoodFont.serifItalic(14))
                .foregroundStyle(theme.ink)
            waterRow
            Spacer(minLength: 0)
            Grid(horizontalSpacing: 5, verticalSpacing: 5) {
                GridRow { chip(.tea); chip(.journal) }
                GridRow { chip(.walk); chip(.stretch) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var medium: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "little rituals", theme: theme)
                Text("soft habits,\nkept gently")
                    .font(MoodFont.serifItalic(18))
                    .foregroundStyle(theme.ink)
                Spacer(minLength: 0)
                Text("\(done.count + (water >= MoodStore.waterGoal ? 1 : 0)) of 5 today ♡")
                    .font(MoodFont.hand(12))
                    .foregroundStyle(theme.accent)
            }
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("water · \(water)/\(MoodStore.waterGoal)")
                        .font(MoodFont.label(9.5))
                        .foregroundStyle(theme.inkSoft)
                    waterRow
                }
                Grid(horizontalSpacing: 6, verticalSpacing: 6) {
                    GridRow { chip(.tea); chip(.journal) }
                    GridRow { chip(.walk); chip(.stretch) }
                }
            }
            .frame(width: 170)
        }
    }
}
