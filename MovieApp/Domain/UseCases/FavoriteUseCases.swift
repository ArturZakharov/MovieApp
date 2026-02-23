import Foundation

protocol GetFavoritesUseCaseProtocol {
    func execute() async throws -> [FavoriteItem]
}

protocol AddFavoriteUseCaseProtocol {
    func execute(_ item: FavoriteItem) async throws
}

protocol RemoveFavoriteUseCaseProtocol {
    func execute(id: Int, type: MediaType) async throws
}

protocol CheckFavoriteUseCaseProtocol {
    func execute(id: Int, type: MediaType) async throws -> Bool
}

struct GetFavoritesUseCase: GetFavoritesUseCaseProtocol {
    private let repository: any FavoritesRepositoryProtocol

    init(repository: any FavoritesRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [FavoriteItem] {
        try await repository.getFavorites()
    }
}

struct AddFavoriteUseCase: AddFavoriteUseCaseProtocol {
    private let repository: any FavoritesRepositoryProtocol

    init(repository: any FavoritesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(_ item: FavoriteItem) async throws {
        try await repository.addFavorite(item)
    }
}

struct RemoveFavoriteUseCase: RemoveFavoriteUseCaseProtocol {
    private let repository: any FavoritesRepositoryProtocol

    init(repository: any FavoritesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int, type: MediaType) async throws {
        try await repository.removeFavorite(id: id, type: type)
    }
}

struct CheckFavoriteUseCase: CheckFavoriteUseCaseProtocol {
    private let repository: any FavoritesRepositoryProtocol

    init(repository: any FavoritesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int, type: MediaType) async throws -> Bool {
        try await repository.isFavorite(id: id, type: type)
    }
}
