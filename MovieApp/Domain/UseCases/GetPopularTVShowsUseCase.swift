import Foundation

protocol GetPopularTVShowsUseCaseProtocol {
    func execute(page: Int) async throws -> PagedResult<TVShow>
}

struct GetPopularTVShowsUseCase: GetPopularTVShowsUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(page: Int = 1) async throws -> PagedResult<TVShow> {
        try await repository.getPopularTVShows(page: page)
    }
}
