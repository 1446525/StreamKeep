import Foundation
import SwiftUI
import AVKit

struct SavedVideo: Identifiable, Codable {
    var id: UUID
    var filename: String
    var title: String
    var dateAdded: Date
    var fileURL: URL { DownloadStore.folder.appendingPathComponent(filename) }
}

@MainActor
final class DownloadStore: ObservableObject {
    static let folder: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Videos", isDirectory: true)
    @Published private(set) var videos: [SavedVideo] = []
    @Published var status = ""

    private var indexURL: URL { Self.folder.appendingPathComponent("index.json") }

    init() {
        try? FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        if let data = try? Data(contentsOf: indexURL), let saved = try? JSONDecoder().decode([SavedVideo].self, from: data) { videos = saved }
        videos.removeAll { !FileManager.default.fileExists(atPath: $0.fileURL.path) }
        persist()
    }

    func download(_ raw: String) {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: value), ["https", "http"].contains(url.scheme?.lowercased() ?? "") else { status = "Enter a valid direct video file URL."; return }
        guard let ext = url.pathExtension.nilIfEmpty else { status = "This link needs a video file extension, such as .mp4 or .mov."; return }
        status = "Downloading…"
        URLSession.shared.downloadTask(with: url) { [weak self] temporaryURL, response, error in
            Task { @MainActor in
                guard let self else { return }
                guard let temporaryURL, error == nil else { self.status = error?.localizedDescription ?? "Download failed."; return }
                let safeExt = ext.lowercased().filter { $0.isASCII && $0.isLetter || $0.isNumber }.prefix(8)
                let filename = "\(UUID().uuidString).\(safeExt)"
                let destination = Self.folder.appendingPathComponent(filename)
                do {
                    try FileManager.default.moveItem(at: temporaryURL, to: destination)
                    let title = response?.suggestedFilename?.replacingOccurrences(of: ".\(ext)", with: "") ?? "Downloaded video"
                    self.videos.insert(SavedVideo(id: UUID(), filename: filename, title: title, dateAdded: Date()), at: 0)
                    self.persist()
                    self.status = "Saved to Downloads."
                } catch { self.status = error.localizedDescription }
            }
        }.resume()
    }

    func delete(_ video: SavedVideo) {
        try? FileManager.default.removeItem(at: video.fileURL)
        videos.removeAll { $0.id == video.id }
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(videos) else { return }
        try? data.write(to: indexURL, options: .atomic)
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
