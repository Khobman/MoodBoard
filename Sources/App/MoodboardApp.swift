import AppKit
import SwiftUI

@main
struct MoodboardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup("Moodboard") {
            GalleryView()
                .frame(minWidth: 980, minHeight: 640)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1500, height: 940)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let args = CommandLine.arguments
        if let i = args.firstIndex(of: "--render-previews") {
            let path = i + 1 < args.count ? args[i + 1] : FileManager.default.currentDirectoryPath + "/previews"
            PreviewRenderer.run(into: URL(fileURLWithPath: path, isDirectory: true))
            exit(0)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
