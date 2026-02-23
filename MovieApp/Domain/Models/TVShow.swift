import Foundation

struct TVShow: Identifiable, Hashable {
    let id: Int
    let name: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let firstAirDate: String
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

    var firstAirYear: String {
        String(firstAirDate.prefix(4))
    }
}

extension TVShow: MediaDisplayable {
    var displayTitle: String { name }
    var mediaType: MediaType { .tvShow }
}
