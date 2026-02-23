import Foundation

struct MovieMapper {
    static func toDomain(_ dto: MovieDTO) -> Movie {
        Movie(
            id: dto.id,
            title: dto.title,
            overview: dto.overview,
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            releaseDate: dto.releaseDate ?? "",
            voteAverage: dto.voteAverage,
            voteCount: dto.voteCount
        )
    }

    static func toPagedResult(_ dto: MoviePageDTO) -> PagedResult<Movie> {
        PagedResult(
            items: dto.results.map(toDomain),
            currentPage: dto.page,
            totalPages: dto.totalPages,
            totalResults: dto.totalResults
        )
    }

    static func toMediaDetail(_ dto: MovieDetailDTO) -> MediaDetail {
        MediaDetail(
            id: dto.id,
            title: dto.title,
            overview: dto.overview,
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            releaseDate: dto.releaseDate,
            voteAverage: dto.voteAverage,
            voteCount: dto.voteCount,
            genres: dto.genres.map { Genre(id: $0.id, name: $0.name) },
            runtime: dto.runtime,
            numberOfSeasons: nil,
            numberOfEpisodes: nil,
            status: dto.status,
            tagline: dto.tagline,
            originalLanguage: dto.originalLanguage,
            mediaType: .movie
        )
    }
}
