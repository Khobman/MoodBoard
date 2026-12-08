import SwiftUI

/// "Daily note": a gentle line on cream paper, held up by washi tape.
struct NoteCard: View {
    let theme: MoodTheme
    let size: CardSize
    let note: String
    let date: Date

    var body: some View {
        switch size {
        case .small: small
        default: medium
        }
    }

    private var small: some View {
        ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 8) {
                Eyebrow(text: date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()), theme: theme)
                Spacer(minLength: 0)
                Text(note)
                    .font(MoodFont.serifItalic(15.5))
                    .lineSpacing(2)
                    .foregroundStyle(theme.ink)
                    .minimumScaleFactor(0.75)
                    .padding(.trailing, 18)
                Text("— note to self")
                    .font(MoodFont.hand(11))
                    .foregroundStyle(theme.accent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

            PressedSprig(stem: theme.accent, petal: theme.isDark ? theme.accent.opacity(0.55) : theme.tape)
                .frame(width: 44, height: 60)
                .rotationEffect(.degrees(18))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: 6, y: 4)

            WashiTape(color: theme.tape, width: 46, angle: 8)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .offset(x: 4, y: -10)
        }
    }

    private var medium: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 0) {
                Text(date.formatted(.dateTime.weekday(.wide)).lowercased())
                    .font(MoodFont.hand(15))
                    .foregroundStyle(theme.accent)
                Text(date.formatted(.dateTime.day()))
                    .font(MoodFont.serif(54, weight: .light))
                    .foregroundStyle(theme.ink)
                Text(date.formatted(.dateTime.month(.wide)).uppercased())
                    .font(MoodFont.label(9, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(theme.inkSoft)
                Spacer(minLength: 0)
                PressedSprig(stem: theme.accent, petal: theme.isDark ? theme.accent.opacity(0.55) : theme.tape)
                    .frame(width: 40, height: 54)
                    .rotationEffect(.degrees(-12))
            }
            .frame(width: 88, alignment: .leading)

            Rectangle()
                .fill(theme.inkSoft.opacity(0.25))
                .frame(width: 0.5)
                .padding(.vertical, 6)

            VStack(alignment: .leading, spacing: 10) {
                Eyebrow(text: "today's note", theme: theme)
                Text(note)
                    .font(MoodFont.serifItalic(19))
                    .lineSpacing(3)
                    .foregroundStyle(theme.ink)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                HStack(spacing: 5) {
                    Sparkle().fill(theme.accent).frame(width: 9, height: 9)
                    Text("breathe in, breathe out")
                        .font(MoodFont.hand(12))
                        .foregroundStyle(theme.inkSoft)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .overlay(alignment: .topTrailing) {
            WashiTape(color: theme.tape, width: 50, angle: 10).offset(x: 10, y: -12)
        }
    }
}
