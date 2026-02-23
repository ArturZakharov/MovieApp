import Foundation

struct FavoriteItem: Identifiable, Hashable {
    let id: Int
    let type: MediaType
    let title: String
    let posterPath: String?
    let rating: Double
    let imageURL: String?

    var posterURL: URL? {
        if let imageURL, let url = URL(string: imageURL) {
            return url
        }
        if let path = posterPath {
            return URL(string: APIConstants.imageBaseURL + path)
        }
        return nil
    }

    var formattedRating: String {
        String(format: "%.1f", rating)
    }
}

extension FavoriteItem: MediaDisplayable {
    var displayTitle: String { title }
    var voteAverage: Double { rating }
    var mediaType: MediaType { type }
}
