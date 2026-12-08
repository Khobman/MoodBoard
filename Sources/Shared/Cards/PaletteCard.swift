import SwiftUI

/// "Color story": a curated five-colour palette, a new one each day.
struct PaletteCard: View {
    let theme: MoodTheme
    let size: CardSize
    let palette: Palette

    var body: some View {
        switch size {
        case .small: small
        default: medium
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "color story", theme: theme)
            Text(palette.title.lowercased())
                .font(MoodFont.serifItalic(16))
                .foregroundStyle(theme.ink)
                .lineLimit(1)
            HStack(spacing: 0) {
                ForEach(palette.swatches, id: \.self) { s in
                    Rectangle().fill(s.color)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.black.opacity(0.05), lineWidth: 0.5))
            Text(palette.swatches.map(\.name).prefix(3).joined(separator: " · "))
                .font(MoodFont.hand(10.5))
                .foregroundStyle(theme.inkSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    private var medium: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Eyebrow(text: "color story", theme: theme)
                Spacer()
                Text(palette.title.lowercased())
                    .font(MoodFont.serifItalic(15))
                    .foregroundStyle(theme.ink)
            }
            HStack(spacing: 8) {
                ForEach(palette.swatches, id: \.self) { s in
                    VStack(spacing: 0) {
                        Rectangle().fill(s.color)
                        Text(s.name)
                            .font(MoodFont.hand(10))
                            .foregroundStyle(Color(hex: 0x5A4A42))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.vertical, 5)
                    }
                    .background(Color(hex: 0xFFFDF8))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
                }
            }
        }
    }
}
