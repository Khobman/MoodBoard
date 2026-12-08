import SwiftUI

/// "Soft calendar": handwritten month, today circled in the accent colour.
struct CalendarCard: View {
    let theme: MoodTheme
    let size: CardSize
    let date: Date

    private let cal = Calendar.current

    var body: some View {
        switch size {
        case .small: small
        default: medium
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(date.formatted(.dateTime.month(.wide)).lowercased())
                .font(MoodFont.hand(20))
                .foregroundStyle(theme.accent)
            Spacer(minLength: 0)
            Text(date.formatted(.dateTime.day()))
                .font(MoodFont.serif(64, weight: .light))
                .foregroundStyle(theme.ink)
                .padding(.bottom, -6)
            Text(date.formatted(.dateTime.weekday(.wide)).uppercased())
                .font(MoodFont.label(9, weight: .semibold))
                .tracking(2)
                .foregroundStyle(theme.inkSoft)
            weekDots.padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) {
            Sparkle().fill(theme.accent.opacity(0.7)).frame(width: 12, height: 12)
        }
    }

    private var weekDots: some View {
        let today = cal.component(.weekday, from: date)
        return HStack(spacing: 6) {
            ForEach(1...7, id: \.self) { d in
                Circle()
                    .fill(d == today ? theme.accent : theme.inkSoft.opacity(d < today ? 0.45 : 0.18))
                    .frame(width: d == today ? 7 : 5, height: d == today ? 7 : 5)
            }
        }
    }

    private var medium: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Text(date.formatted(.dateTime.month(.wide)).lowercased())
                    .font(MoodFont.hand(24))
                    .foregroundStyle(theme.accent)
                Text(date.formatted(.dateTime.year()))
                    .font(MoodFont.label(9, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(theme.inkSoft)
                Spacer(minLength: 0)
                Text(date.formatted(.dateTime.day()))
                    .font(MoodFont.serif(46, weight: .light))
                    .foregroundStyle(theme.ink)
                    .padding(.bottom, -4)
                Text(date.formatted(.dateTime.weekday(.wide)).lowercased())
                    .font(MoodFont.serifItalic(13))
                    .foregroundStyle(theme.inkSoft)
            }
            .frame(width: 96, alignment: .leading)

            monthGrid
        }
    }

    private var monthGrid: some View {
        let cells = monthCells
        let weeks = stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<min($0 + 7, cells.count)]) }
        let today = cal.component(.day, from: date)
        let symbols = cal.veryShortStandaloneWeekdaySymbols
        let first = cal.firstWeekday - 1
        let ordered = Array(symbols[first...] + symbols[..<first])
        return Grid(horizontalSpacing: 0, verticalSpacing: 2) {
            GridRow {
                ForEach(0..<7, id: \.self) { i in
                    Text(ordered[i].lowercased())
                        .font(MoodFont.label(8, weight: .semibold))
                        .foregroundStyle(theme.inkSoft.opacity(0.8))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 2)
            ForEach(0..<weeks.count, id: \.self) { w in
                GridRow {
                    ForEach(0..<7, id: \.self) { d in
                        let day: Int? = d < weeks[w].count ? weeks[w][d] : nil
                        dayCell(day, today: today)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func dayCell(_ day: Int?, today: Int) -> some View {
        let isToday = day == today
        let isPast = (day ?? 0) < today
        return ZStack {
            if isToday {
                Circle().fill(theme.accent).frame(width: 17, height: 17)
            }
            Text(day.map(String.init) ?? "")
                .font(MoodFont.serif(10, weight: isToday ? .semibold : .regular))
                .foregroundStyle(isToday ? theme.paper : (isPast ? theme.inkSoft.opacity(0.6) : theme.ink))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 16)
    }

    /// nil for leading blanks, then 1...n
    private var monthCells: [Int?] {
        guard let interval = cal.dateInterval(of: .month, for: date),
              let range = cal.range(of: .day, in: .month, for: date) else { return [] }
        let weekday = cal.component(.weekday, from: interval.start)
        let lead = (weekday - cal.firstWeekday + 7) % 7
        return Array(repeating: nil, count: lead) + range.map { Optional($0) }
    }
}
