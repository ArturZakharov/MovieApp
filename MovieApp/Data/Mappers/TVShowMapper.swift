import Foundation

struct TVShowMapper {
    static func toDomain(_ dto: TVShowDTO) -> TVShow {
        TVShow(
            id: dto.id,
            name: dto.name,
            overview: dto.overview,
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            firstAirDate: dto.firstAirDate ?? "",
            voteAverage: dto.voteAverage,
            voteCount: dto.voteCount
        )
    }

    static func toPagedResult(_ dto: TVShowPageDTO) -> PagedResult<TVShow> {
        PagedResult(
            items: dto.results.map(toDomain),
            currentPage: dto.page,
            totalPages: dto.totalPages,
            totalResults: dto.totalResults
        )
    }

    static func toMediaDetail(_ dto: TVShowDetailDTO) -> MediaDetail {
        MediaDetail(
            id: dto.id,
            title: dto.name,
            overview: dto.overview,
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            releaseDate: dto.firstAirDate,
            voteAverage: dto.voteAverage,
            voteCount: dto.voteCount,
            genres: dto.genres.map { Genre(id: $0.id, name: $0.name) },
            runtime: nil,
            numberOfSeasons: dto.numberOfSeasons,
            numberOfEpisodes: dto.numberOfEpisodes,
            status: dto.status,
            tagline: dto.tagline,
            originalLanguage: dto.originalLanguage,
            mediaType: .tvShow
        )
    }
}
