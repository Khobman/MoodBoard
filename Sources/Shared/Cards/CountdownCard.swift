import SwiftUI

/// "Something to look forward to".
struct CountdownCard: View {
    let theme: MoodTheme
    let size: CardSize
    let countdown: Countdown

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Eyebrow(text: "looking forward to", theme: theme)
                Spacer()
                Text(countdown.emoji).font(.system(size: 15))
            }
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(countdown.daysLeft)")
                    .font(MoodFont.serif(size == .small ? 52 : 60, weight: .light))
                    .foregroundStyle(theme.ink)
                Text(countdown.daysLeft == 1 ? "sleep" : "sleeps")
                    .font(MoodFont.hand(16))
                    .foregroundStyle(theme.accent)
            }
            .padding(.bottom, -4)
            Text("until \(countdown.title)")
                .font(MoodFont.serifItalic(13.5))
                .foregroundStyle(theme.ink)
                .lineLimit(2)
            Text(countdown.date.formatted(.dateTime.month(.abbreviated).day()).lowercased())
                .font(MoodFont.label(9, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(theme.inkSoft)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
