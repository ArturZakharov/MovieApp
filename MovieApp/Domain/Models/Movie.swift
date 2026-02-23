import Foundation

struct Movie: Identifiable, Hashable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String
    let voteAverage: Double
    let voteCount: Int

    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: APIConstants.imageBaseURL + path)
    }

    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: APIConstants.backdropBaseURL + path)
    }

    var formattedRating: String {
        String(format: "%.1f", voteAverage)
    }

    var releaseYear: String {
        String(releaseDate.prefix(4))
    }
}

extension Movie: MediaDisplayable {
    var displayTitle: String { title }
    var mediaType: MediaType { .movie }
}
