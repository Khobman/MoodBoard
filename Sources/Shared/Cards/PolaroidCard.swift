import SwiftUI

enum PolaroidPhoto: Hashable {
    case image(NSImage, caption: String)
    case scene(DreamScene)

    var caption: String {
        switch self {
        case .image(_, let caption): return caption
        case .scene(let s): return s.caption
        }
    }

    /// Person's own photos when present, otherwise the dreamy placeholder scenes.
    static func current(count: Int, offset: Int = 0) -> [PolaroidPhoto] {
        let urls = PhotoStore.photoURLs()
        if !urls.isEmpty {
            return (0..<count).compactMap { i in
                let url = urls[(i + offset) % urls.count]
                guard let img = PhotoStore.image(at: url) else { return nil }
                return .image(img, caption: captions[(i + offset) % captions.count])
            }
        }
        let scenes = DreamScene.allCases
        return (0..<count).map { .scene(scenes[(offset + $0) % scenes.count]) }
    }

    static let captions = ["little moments", "this one ♡", "remember this", "soft days", "us, lately", "keep"]
}

struct Polaroid: View {
    let photo: PolaroidPhoto
    let theme: MoodTheme
    var width: CGFloat
    var showCaption = true

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch photo {
                case .image(let img, _):
                    Image(nsImage: img).resizable().scaledToFill()
                case .scene(let scene):
                    DreamPhoto(scene: scene)
                }
            }
            .frame(width: width, height: width)
            .clipped()
            .overlay(Color.white.opacity(0.04))

            Text(showCaption ? photo.caption : " ")
                .font(MoodFont.hand(max(9, width * 0.1)))
                .foregroundStyle(Color(hex: 0x5A4A42))
                .lineLimit(1)
                .frame(height: width * 0.24)
        }
        .padding([.top, .horizontal], width * 0.06)
        .background(Color(hex: 0xFFFDF8))
        .shadow(color: .black.opacity(theme.isDark ? 0.35 : 0.14), radius: 5, x: 0, y: 3)
    }
}

/// "Memories": a polaroid (or a little scattered stack of them).
struct PolaroidCard: View {
    let theme: MoodTheme
    let size: CardSize
    let photos: [PolaroidPhoto]

    var body: some View {
        switch size {
        case .small: small
        case .medium: medium
        case .large: large
        }
    }

    private var small: some View {
        ZStack {
            if photos.count > 1 {
                Polaroid(photo: photos[1], theme: theme, width: 92, showCaption: false)
                    .rotationEffect(.degrees(7))
                    .offset(x: 10, y: 2)
            }
            if let first = photos.first {
                Polaroid(photo: first, theme: theme, width: 96)
                    .rotationEffect(.degrees(-4))
                    .overlay(alignment: .top) { WashiTape(color: theme.tape, width: 40, angle: -3).offset(y: -7) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var medium: some View {
        HStack(spacing: 0) {
            ZStack {
                ForEach(Array(photos.prefix(2).enumerated()), id: \.offset) { i, photo in
                    Polaroid(photo: photo, theme: theme, width: 88)
                        .rotationEffect(.degrees(i == 0 ? -6 : 5))
                        .offset(x: i == 0 ? -34 : 40, y: i == 0 ? -2 : 4)
                        .zIndex(Double(i))
                }
            }
            .frame(width: 210)
            .overlay(alignment: .top) { WashiTape(color: theme.tape, width: 44, angle: 4).offset(x: 40, y: -6) }

            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "memories", theme: theme)
                Text("the small, good things")
                    .font(MoodFont.serifItalic(17))
                    .foregroundStyle(theme.ink)
                Spacer(minLength: 0)
                Text(Date.now.formatted(.dateTime.month(.wide).year()).lowercased())
                    .font(MoodFont.hand(12))
                    .foregroundStyle(theme.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var large: some View {
        ZStack {
            let layout: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (-70, -78, -7, 132), (72, -64, 6, 124), (-58, 92, 4, 120), (76, 98, -5, 128)
            ]
            ForEach(Array(photos.prefix(4).enumerated()), id: \.offset) { i, photo in
                let l = layout[i]
                Polaroid(photo: photo, theme: theme, width: l.3)
                    .rotationEffect(.degrees(l.2))
                    .offset(x: l.0, y: l.1)
            }
            WashiTape(color: theme.tape, width: 50, angle: -12).offset(x: -70, y: -160)
            WashiTape(color: theme.accentSoft, width: 46, angle: 14).offset(x: 80, y: -144)
            Sparkle().fill(theme.accent).frame(width: 14, height: 14).offset(x: 6, y: 10)
            Sparkle().fill(theme.accent.opacity(0.6)).frame(width: 8, height: 8).offset(x: 22, y: -4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
