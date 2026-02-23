import Foundation

struct VideoItem: Identifiable, Hashable {
    let id: String
    let name: String
    let key: String
    let site: String
    let type: String

    var isYouTubeTrailer: Bool {
        site.lowercased() == "youtube" && type.lowercased() == "trailer"
    }

    var isYouTube: Bool {
        site.lowercased() == "youtube"
    }

    /// Opens the YouTube app if installed, otherwise falls back to the web URL.
    var youtubeAppURL: URL? {
        guard isYouTube else { return nil }
        return URL(string: "youtube://\(key)")
    }

    var youtubeWebURL: URL? {
        guard isYouTube else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }

    var youtubeThumbnailURL: URL? {
        guard isYouTube else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(key)/hqdefault.jpg")
    }
}
