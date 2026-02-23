import SwiftUI

enum MainCoordinatorPages: Coordinatable {

    var id: UUID { .init() }

    case root
    case mediaDetails(id: Int, mediaType: MediaType)
    case favorite
    case search

    var body: some View {
        CoordinatorPageView(page: self)
    }
}

private struct CoordinatorPageView: View {

    let page: MainCoordinatorPages
    @Environment(\.appFactory) private var factory

    var body: some View {
        switch page {
        case .root:
            factory.makeMainView()
        case let .mediaDetails(id, mediaType):
            factory.makeDetailsView(id: id, mediaType: mediaType)
        case .favorite:
            factory.makeFavoritesView()
        case .search:
            factory.makeSearchView()
        }
    }
}
