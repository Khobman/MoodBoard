import SwiftUI

/// "Cloud diary": today's weather, told softly, with a cozy suggestion.
struct WeatherCard: View {
    let theme: MoodTheme
    let size: CardSize
    let weather: WeatherSnapshot

    var body: some View {
        switch size {
        case .small: small
        default: medium
        }
    }

    private var icon: some View {
        ZStack {
            Circle().fill(theme.accentSoft.opacity(theme.isDark ? 0.9 : 0.7))
            Image(systemName: weather.mood.symbol)
                .symbolRenderingMode(.hierarchical)
                .font(.system(size: 19, weight: .light))
                .foregroundStyle(theme.accent)
        }
        .frame(width: 40, height: 40)
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Eyebrow(text: weather.place, theme: theme)
                Spacer()
                icon
            }
            Spacer(minLength: 0)
            Text("\(weather.temperature)°")
                .font(MoodFont.serif(40, weight: .light))
                .foregroundStyle(theme.ink)
            Text(weather.mood.phrase)
                .font(MoodFont.serifItalic(13))
                .foregroundStyle(theme.ink)
            Text(weather.mood.suggestion)
                .font(MoodFont.hand(11))
                .foregroundStyle(theme.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var medium: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 0) {
                Eyebrow(text: weather.place, theme: theme)
                Spacer(minLength: 0)
                Text("\(weather.temperature)°")
                    .font(MoodFont.serif(52, weight: .light))
                    .foregroundStyle(theme.ink)
                Text("high \(weather.high)°  ·  low \(weather.low)°")
                    .font(MoodFont.label(9.5))
                    .foregroundStyle(theme.inkSoft)
            }
            VStack(alignment: .leading, spacing: 8) {
                icon
                Text(weather.mood.phrase)
                    .font(MoodFont.serifItalic(18))
                    .foregroundStyle(theme.ink)
                Spacer(minLength: 0)
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Image(systemName: "cup.and.saucer")
                        .font(.system(size: 10))
                        .foregroundStyle(theme.accent)
                    Text(weather.mood.suggestion)
                        .font(MoodFont.hand(13))
                        .foregroundStyle(theme.inkSoft)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
