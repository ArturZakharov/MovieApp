import Foundation

protocol SearchMediaUseCaseProtocol {
    func execute(query: String, page: Int) async throws -> PagedResult<MediaItem>
}

struct SearchMediaUseCase: SearchMediaUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String, page: Int = 1) async throws -> PagedResult<MediaItem> {
        try await repository.searchMulti(query: query, page: page)
    }
}
