import Foundation

struct TVShowPageDTO: Codable {
    let page: Int
    let results: [TVShowDTO]
    let totalPages: Int
    let totalResults: Int
}

struct TVShowDTO: Codable {
    let id: Int
    let name: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let firstAirDate: String?
    let voteAverage: Double
    let voteCount: Int
    let popularity: Double
}
