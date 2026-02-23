import Foundation

protocol GetPopularMoviesUseCaseProtocol {
    func execute(page: Int) async throws -> PagedResult<Movie>
}

struct GetPopularMoviesUseCase: GetPopularMoviesUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(page: Int = 1) async throws -> PagedResult<Movie> {
        try await repository.getPopularMovies(page: page)
    }
}
