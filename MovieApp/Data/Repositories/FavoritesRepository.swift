import CoreData
import Foundation

final class FavoritesRepository: FavoritesRepositoryProtocol {
    private let coreDataStack: CoreDataStack

    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }

    func getFavorites() async throws -> [FavoriteItem] {
        let context = coreDataStack.viewContext
        return try await context.perform {
            let request = FavoriteEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
            let entities = try context.fetch(request)
            return entities.compactMap { self.toDomain($0) }
        }
    }

    func addFavorite(_ item: FavoriteItem) async throws {
        let context = coreDataStack.viewContext
        try await context.perform {
            let entity = FavoriteEntity(context: context)
            entity.id = Int64(item.id)
            entity.type = item.type.rawValue
            entity.title = item.title
            entity.posterPath = item.posterPath
            entity.rating = item.rating
            entity.imageURL = item.imageURL
            try self.coreDataStack.save(context: context)
        }
    }

    func removeFavorite(id: Int, type: MediaType) async throws {
        let context = coreDataStack.viewContext
        try await context.perform {
            let request = FavoriteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d AND type == %@", Int64(id), type.rawValue)
            let entities = try context.fetch(request)
            entities.forEach { context.delete($0) }
            try self.coreDataStack.save(context: context)
        }
    }

    func isFavorite(id: Int, type: MediaType) async throws -> Bool {
        let context = coreDataStack.viewContext
        return try await context.perform {
            let request = FavoriteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d AND type == %@", Int64(id), type.rawValue)
            let count = try context.count(for: request)
            return count > 0
        }
    }

    private func toDomain(_ entity: FavoriteEntity) -> FavoriteItem? {
        guard let typeStr = entity.type,
              let type = MediaType(rawValue: typeStr),
              let title = entity.title else { return nil }
        return FavoriteItem(
            id: Int(entity.id),
            type: type,
            title: title,
            posterPath: entity.posterPath,
            rating: entity.rating,
            imageURL: entity.imageURL
        )
    }
}
