import SwiftUI

struct RootView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            YouTubeBrowserView()
                .tabItem { Label("YouTube", systemImage: "play.rectangle") }
                .tag(0)
            DownloadsView()
                .tabItem { Label("Downloads", systemImage: "arrow.down.circle") }
                .tag(1)
        }
        .tint(.red)
    }
}
