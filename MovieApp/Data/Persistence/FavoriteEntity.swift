import CoreData
import Foundation

@objc(FavoriteEntity)
public class FavoriteEntity: NSManagedObject {
    @NSManaged public var id: Int64
    @NSManaged public var type: String?
    @NSManaged public var title: String?
    @NSManaged public var posterPath: String?
    @NSManaged public var rating: Double
    @NSManaged public var imageURL: String?

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FavoriteEntity> {
        NSFetchRequest<FavoriteEntity>(entityName: "FavoriteEntity")
    }
}
