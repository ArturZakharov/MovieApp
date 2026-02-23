import Foundation

struct MediaItemMapper {
    static func toDomain(_ dto: MultiSearchResultDTO) -> MediaItem? {
        guard let mediaType = MediaType(rawValue: dto.mediaType) else { return nil }
        let title = dto.title ?? dto.name ?? ""
        guard !title.isEmpty else { return nil }

        return MediaItem(
            id: dto.id,
            title: title,
            overview: dto.overview ?? "",
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            releaseDate: dto.releaseDate ?? dto.firstAirDate,
            voteAverage: dto.voteAverage ?? 0,
            mediaType: mediaType
        )
    }

    static func toPagedResult(_ dto: MultiSearchPageDTO) -> PagedResult<MediaItem> {
        let items = dto.results.compactMap(toDomain)
        return PagedResult(
            items: items,
            currentPage: dto.page,
            totalPages: dto.totalPages,
            totalResults: dto.totalResults
        )
    }
}
