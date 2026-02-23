import Foundation

protocol GetMovieDetailUseCaseProtocol {
    func execute(id: Int) async throws -> MediaDetail
}

protocol GetTVShowDetailUseCaseProtocol {
    func execute(id: Int) async throws -> MediaDetail
}

struct GetMovieDetailUseCase: GetMovieDetailUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int) async throws -> MediaDetail {
        try await repository.getMovieDetail(id: id)
    }
}

struct GetTVShowDetailUseCase: GetTVShowDetailUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int) async throws -> MediaDetail {
        try await repository.getTVShowDetail(id: id)
    }
}
