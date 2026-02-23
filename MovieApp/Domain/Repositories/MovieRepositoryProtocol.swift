import Foundation

protocol MovieRepositoryProtocol {
    func getPopularMovies(page: Int) async throws -> PagedResult<Movie>
    func getPopularTVShows(page: Int) async throws -> PagedResult<TVShow>
    func searchMulti(query: String, page: Int) async throws -> PagedResult<MediaItem>
    func getMovieDetail(id: Int) async throws -> MediaDetail
    func getTVShowDetail(id: Int) async throws -> MediaDetail
    func getMovieVideos(id: Int) async throws -> [VideoItem]
    func getTVShowVideos(id: Int) async throws -> [VideoItem]
}
