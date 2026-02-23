import Foundation

final class MovieRepository: MovieRepositoryProtocol {
    private let networkClient: any NetworkClientProtocol

    init(networkClient: any NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func getPopularMovies(page: Int) async throws -> PagedResult<Movie> {
        let dto: MoviePageDTO = try await networkClient.request(.popularMovies(page: page))
        return MovieMapper.toPagedResult(dto)
    }

    func getPopularTVShows(page: Int) async throws -> PagedResult<TVShow> {
        let dto: TVShowPageDTO = try await networkClient.request(.popularTVShows(page: page))
        return TVShowMapper.toPagedResult(dto)
    }

    func searchMulti(query: String, page: Int) async throws -> PagedResult<MediaItem> {
        let dto: MultiSearchPageDTO = try await networkClient.request(.multiSearch(query: query, page: page))
        return MediaItemMapper.toPagedResult(dto)
    }

    func getMovieDetail(id: Int) async throws -> MediaDetail {
        let dto: MovieDetailDTO = try await networkClient.request(.movieDetail(id: id))
        return MovieMapper.toMediaDetail(dto)
    }

    func getTVShowDetail(id: Int) async throws -> MediaDetail {
        let dto: TVShowDetailDTO = try await networkClient.request(.tvShowDetail(id: id))
        return TVShowMapper.toMediaDetail(dto)
    }

    func getMovieVideos(id: Int) async throws -> [VideoItem] {
        let dto: VideoResponseDTO = try await networkClient.request(.movieVideos(id: id))
        return dto.results.map(VideoMapper.toDomain)
    }

    func getTVShowVideos(id: Int) async throws -> [VideoItem] {
        let dto: VideoResponseDTO = try await networkClient.request(.tvShowVideos(id: id))
        return dto.results.map(VideoMapper.toDomain)
    }
}
