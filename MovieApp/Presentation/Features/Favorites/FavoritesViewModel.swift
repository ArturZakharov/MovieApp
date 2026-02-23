import Foundation
import Observation

@MainActor
@Observable
final class FavoritesViewModel {

    // MARK: - State
    var favorites: [FavoriteItem] = []
    var isLoading = false
    var error: Error?

    // MARK: - Dependencies
    private let getFavoritesUseCase: any GetFavoritesUseCaseProtocol
    private let removeFavoriteUseCase: any RemoveFavoriteUseCaseProtocol

    // MARK: - Init
    init(
        getFavoritesUseCase: any GetFavoritesUseCaseProtocol,
        removeFavoriteUseCase: any RemoveFavoriteUseCaseProtocol
    ) {
        self.getFavoritesUseCase = getFavoritesUseCase
        self.removeFavoriteUseCase = removeFavoriteUseCase
    }

    // MARK: - Public
    func loadFavorites() async {
        isLoading = true
        error = nil
        do {
            favorites = try await getFavoritesUseCase.execute()
        } catch {
            self.error = error
        }
        isLoading = false
    }

    func removeFavorite(_ item: FavoriteItem) async {
        do {
            try await removeFavoriteUseCase.execute(id: item.id, type: item.type)
            favorites.removeAll { $0.id == item.id && $0.type == item.type }
        } catch {
            self.error = error
        }
    }

    func retry() async {
        await loadFavorites()
    }
}
