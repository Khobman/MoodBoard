import AppKit
import SwiftUI

/// Photos the person adds in the app, downscaled into the shared container
/// so the widget extension can read them.
enum PhotoStore {
    static var folder: URL {
        let url = MoodStore.sharedContainer.appendingPathComponent("Polaroids", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func photoURLs() -> [URL] {
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []
        return urls.filter { $0.pathExtension.lowercased() == "jpg" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    static func image(at url: URL) -> NSImage? { NSImage(contentsOf: url) }

    /// Copies an image in, scaled so its long side is at most 700 px (widgets have a tight memory budget).
    @discardableResult
    static func add(from source: URL) -> Bool {
        guard let image = NSImage(contentsOf: source),
              let jpeg = downscaledJPEG(image, maxSide: 700) else { return false }
        let name = "\(Int(Date().timeIntervalSince1970 * 1000))-\(UUID().uuidString.prefix(6)).jpg"
        return (try? jpeg.write(to: folder.appendingPathComponent(name))) != nil
    }

    static func removeAll() {
        for url in photoURLs() { try? FileManager.default.removeItem(at: url) }
    }

    private static func downscaledJPEG(_ image: NSImage, maxSide: CGFloat) -> Data? {
        guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        let scale = min(1, maxSide / max(w, h))
        let size = CGSize(width: (w * scale).rounded(), height: (h * scale).rounded())
        guard let ctx = CGContext(data: nil, width: Int(size.width), height: Int(size.height),
                                  bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        ctx.interpolationQuality = .high
        ctx.draw(cg, in: CGRect(origin: .zero, size: size))
        guard let scaled = ctx.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: scaled).representation(using: .jpeg, properties: [.compressionFactor: 0.82])
    }
}
