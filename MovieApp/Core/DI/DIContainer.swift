import Foundation

final class DIContainer {
    static let shared = DIContainer()

    // MARK: - Network
    lazy var networkClient: any NetworkClientProtocol = NetworkClient()

    // MARK: - Repositories
    lazy var movieRepository: any MovieRepositoryProtocol = MovieRepository(networkClient: networkClient)
    lazy var favoritesRepository: any FavoritesRepositoryProtocol = FavoritesRepository()

    // MARK: - Use Cases: Movies & TV
    lazy var getPopularMoviesUseCase: any GetPopularMoviesUseCaseProtocol =
        GetPopularMoviesUseCase(repository: movieRepository)

    lazy var getPopularTVShowsUseCase: any GetPopularTVShowsUseCaseProtocol =
        GetPopularTVShowsUseCase(repository: movieRepository)

    lazy var searchMediaUseCase: any SearchMediaUseCaseProtocol =
        SearchMediaUseCase(repository: movieRepository)

    lazy var getMovieDetailUseCase: any GetMovieDetailUseCaseProtocol =
        GetMovieDetailUseCase(repository: movieRepository)

    lazy var getTVShowDetailUseCase: any GetTVShowDetailUseCaseProtocol =
        GetTVShowDetailUseCase(repository: movieRepository)

    lazy var getMovieVideosUseCase: any GetMediaVideosUseCaseProtocol =
        GetMovieVideosUseCase(repository: movieRepository)

    lazy var getTVShowVideosUseCase: any GetMediaVideosUseCaseProtocol =
        GetTVShowVideosUseCase(repository: movieRepository)

    // MARK: - Use Cases: Favorites
    lazy var getFavoritesUseCase: any GetFavoritesUseCaseProtocol =
        GetFavoritesUseCase(repository: favoritesRepository)

    lazy var addFavoriteUseCase: any AddFavoriteUseCaseProtocol =
        AddFavoriteUseCase(repository: favoritesRepository)

    lazy var removeFavoriteUseCase: any RemoveFavoriteUseCaseProtocol =
        RemoveFavoriteUseCase(repository: favoritesRepository)

    lazy var checkFavoriteUseCase: any CheckFavoriteUseCaseProtocol =
        CheckFavoriteUseCase(repository: favoritesRepository)

    private init() {}
}
