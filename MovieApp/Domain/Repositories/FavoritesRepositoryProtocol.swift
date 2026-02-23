import Foundation

protocol FavoritesRepositoryProtocol {
    func getFavorites() async throws -> [FavoriteItem]
    func addFavorite(_ item: FavoriteItem) async throws
    func removeFavorite(id: Int, type: MediaType) async throws
    func isFavorite(id: Int, type: MediaType) async throws -> Bool
}
