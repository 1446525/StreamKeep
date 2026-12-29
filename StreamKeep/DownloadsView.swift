import SwiftUI
import AVKit

struct DownloadsView: View {
    @EnvironmentObject private var store: DownloadStore
    @State private var urlText = ""
    @State private var playing: SavedVideo?

    var body: some View {
        NavigationStack {
            List {
                Section("Save a video file") {
                    TextField("Direct .mp4 or .mov URL", text: $urlText)
                        .textInputAutocapitalization(.never).keyboardType(.URL).submitLabel(.done)
                    Button {
                        store.download(urlText)
                        urlText = ""
                    } label: { Label("Download", systemImage: "arrow.down.circle.fill") }
                    Text("Use a direct video file link you own or are allowed to save. YouTube pages do not provide downloadable video file URLs.")
                        .font(.footnote).foregroundStyle(.secondary)
                    if !store.status.isEmpty { Text(store.status).font(.footnote).foregroundStyle(.secondary) }
                }
                Section("Downloaded videos") {
                    if store.videos.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "film").font(.largeTitle).foregroundStyle(.secondary)
                            Text("No downloads yet").font(.headline)
                            Text("Videos you save will appear here.").font(.footnote).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 28)
                    } else {
                        ForEach(store.videos) { video in
                            Button { playing = video } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "play.rectangle.fill").font(.title2).foregroundStyle(.red)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(video.title).foregroundStyle(.primary).lineLimit(1)
                                        Text(video.dateAdded, style: .date).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "play.fill").foregroundStyle(.secondary)
                                }
                            }
                            .swipeActions { Button(role: .destructive) { store.delete(video) } label: { Label("Delete", systemImage: "trash") } }
                        }
                    }
                }
            }
            .navigationTitle("Downloads")
            .fullScreenCover(item: $playing) { video in
                VideoPlayer(player: AVPlayer(url: video.fileURL))
                    .ignoresSafeArea()
                    .overlay(alignment: .topTrailing) {
                        Button { playing = nil } label: { Image(systemName: "xmark.circle.fill").font(.largeTitle).foregroundStyle(.white) }
                            .padding()
                    }
            }
        }
    }
}
