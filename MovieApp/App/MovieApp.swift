import SwiftUI
import Kingfisher

@main
struct MovieApp: App {

    private let factory = AppFactory()

    init() {
        _ = CoreDataStack.shared
        configureKingfisher()
    }

    var body: some Scene {
        WindowGroup {
            CoordinatorStack(MainCoordinatorPages.root)
                .environment(\.appFactory, factory)
                .preferredColorScheme(.dark)
        }
    }

    private func configureKingfisher() {
        ImageCache.default.diskStorage.config.expiration = .days(1)
        ImageCache.default.memoryStorage.config.expiration = .seconds(300)
        ImageCache.default.memoryStorage.config.totalCostLimit = 50 * 1024 * 1024
    }
}
