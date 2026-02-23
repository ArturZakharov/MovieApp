import Foundation

enum MediaType: String, Codable, Hashable, CaseIterable {
    case movie
    case tvShow

    var displayName: String {
        switch self {
        case .movie: return "Movie"
        case .tvShow: return "TV Show"
        }
    }
}
