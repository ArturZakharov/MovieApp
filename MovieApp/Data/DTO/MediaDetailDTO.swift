import Foundation

struct GenreDTO: Codable {
    let id: Int
    let name: String
}

struct MovieDetailDTO: Codable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double
    let voteCount: Int
    let genres: [GenreDTO]
    let runtime: Int?
    let status: String?
    let tagline: String?
    let originalLanguage: String
}

struct TVShowDetailDTO: Codable {
    let id: Int
    let name: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let firstAirDate: String?
    let voteAverage: Double
    let voteCount: Int
    let genres: [GenreDTO]
    let numberOfSeasons: Int?
    let numberOfEpisodes: Int?
    let status: String?
    let tagline: String?
    let originalLanguage: String
}
