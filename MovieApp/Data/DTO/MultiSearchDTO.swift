import Foundation

struct MultiSearchPageDTO: Codable {
    let page: Int
    let results: [MultiSearchResultDTO]
    let totalPages: Int
    let totalResults: Int
}

struct MultiSearchResultDTO: Codable {
    let id: Int
    let mediaType: String
    let title: String?
    let name: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let firstAirDate: String?
    let voteAverage: Double?
}
