import Foundation

protocol GetMediaVideosUseCaseProtocol {
    func execute(id: Int) async throws -> [VideoItem]
}

struct GetMovieVideosUseCase: GetMediaVideosUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int) async throws -> [VideoItem] {
        try await repository.getMovieVideos(id: id)
    }
}

struct GetTVShowVideosUseCase: GetMediaVideosUseCaseProtocol {
    private let repository: any MovieRepositoryProtocol

    init(repository: any MovieRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int) async throws -> [VideoItem] {
        try await repository.getTVShowVideos(id: id)
    }
}
