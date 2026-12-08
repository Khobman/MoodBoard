import SwiftUI

/// "Today's little things": a tickable list right on the desktop.
struct TodoCard: View {
    let theme: MoodTheme
    let size: CardSize
    let items: [TodoItem]

    private var visible: [TodoItem] { Array(items.prefix(size == .large ? 9 : 4)) }
    private var doneCount: Int { items.filter(\.done).count }

    var body: some View {
        VStack(alignment: .leading, spacing: size == .large ? 10 : 6) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 1) {
                    Eyebrow(text: "today's little things", theme: theme)
                    if size == .large {
                        Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).lowercased())
                            .font(MoodFont.serifItalic(20))
                            .foregroundStyle(theme.ink)
                    }
                }
                Spacer()
                Text("\(doneCount)/\(items.count) ✿")
                    .font(MoodFont.hand(13))
                    .foregroundStyle(theme.accent)
            }

            ForEach(visible) { item in
                Button(intent: ToggleTodoIntent(id: item.id)) {
                    HStack(spacing: 9) {
                        ZStack {
                            Circle()
                                .strokeBorder(item.done ? theme.accent : theme.inkSoft.opacity(0.6), lineWidth: 1)
                                .background(Circle().fill(item.done ? theme.accent : .clear))
                            if item.done {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 7, weight: .bold))
                                    .foregroundStyle(theme.paper)
                            }
                        }
                        .frame(width: 14, height: 14)
                        Text(item.title)
                            .font(MoodFont.serif(size == .large ? 14 : 13))
                            .strikethrough(item.done, color: theme.inkSoft)
                            .foregroundStyle(item.done ? theme.inkSoft : theme.ink)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if size == .large && item.id != visible.last?.id {
                    Rectangle().fill(theme.inkSoft.opacity(0.15)).frame(height: 0.5)
                }
            }
            Spacer(minLength: 0)
            if size == .large {
                HStack {
                    PressedSprig(stem: theme.accent, petal: theme.isDark ? theme.accent.opacity(0.55) : theme.tape)
                        .frame(width: 36, height: 48)
                    Text("one thing at a time")
                        .font(MoodFont.hand(13))
                        .foregroundStyle(theme.inkSoft)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
