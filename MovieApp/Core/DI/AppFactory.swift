import SwiftUI

final class AppFactory {

    private let container: DIContainer

    init(container: DIContainer = .shared) {
        self.container = container
    }

    @MainActor
    func makeMainView() -> some View {
        let vm = MainViewModel(
            getPopularMoviesUseCase: container.getPopularMoviesUseCase,
            getPopularTVShowsUseCase: container.getPopularTVShowsUseCase
        )
        return MainView(viewModel: vm)
    }
    

    @MainActor
    func makeDetailsView(id: Int, mediaType: MediaType) -> some View {
        let vm = DetailViewModel(
            mediaId: id,
            mediaType: mediaType,
            getMovieDetailUseCase: container.getMovieDetailUseCase,
            getTVShowDetailUseCase: container.getTVShowDetailUseCase,
            getMovieVideosUseCase: container.getMovieVideosUseCase,
            getTVShowVideosUseCase: container.getTVShowVideosUseCase,
            checkFavoriteUseCase: container.checkFavoriteUseCase,
            addFavoriteUseCase: container.addFavoriteUseCase,
            removeFavoriteUseCase: container.removeFavoriteUseCase
        )
        return DetailView(viewModel: vm)
    }

    @MainActor
    func makeSearchView() -> some View {
        let vm = SearchViewModel(
            searchMediaUseCase: container.searchMediaUseCase
        )
        return SearchView(viewModel: vm)
    }

    @MainActor
    func makeFavoritesView() -> some View {
        let vm = FavoritesViewModel(
            getFavoritesUseCase: container.getFavoritesUseCase,
            removeFavoriteUseCase: container.removeFavoriteUseCase
        )
        return FavoritesView(viewModel: vm)
    }
}

// MARK: - Environment

extension EnvironmentValues {
    @Entry var appFactory: AppFactory = AppFactory()
}
