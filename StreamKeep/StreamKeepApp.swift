import SwiftUI

@main
struct StreamKeepApp: App {
    @StateObject private var downloads = DownloadStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(downloads)
                .preferredColorScheme(.dark)
        }
    }
}
