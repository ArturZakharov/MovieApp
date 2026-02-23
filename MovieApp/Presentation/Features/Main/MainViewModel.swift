import Foundation
import Observation

@MainActor
@Observable
final class MainViewModel {

    // MARK: - State
    var popularMovies: [Movie] = []
    var popularTVShows: [TVShow] = []
    var isLoadingMovies = false
    var isLoadingTVShows = false
    var moviesError: Error?
    var tvShowsError: Error?

    var isScreenError: Bool {
        popularMovies.isEmpty && popularTVShows.isEmpty
            && (moviesError != nil || tvShowsError != nil)
    }

    var screenError: Error? {
        moviesError ?? tvShowsError
    }

    // MARK: - Pagination
    private var moviesPage = 1
    private var tvShowsPage = 1
    private var canLoadMoreMovies = true
    private var canLoadMoreTVShows = true
    private var isLoadingMoreMovies = false
    private var isLoadingMoreTVShows = false
    private var movieIDs = Set<Int>()
    private var tvShowIDs = Set<Int>()

    // MARK: - Dependencies
    private let getPopularMoviesUseCase: any GetPopularMoviesUseCaseProtocol
    private let getPopularTVShowsUseCase: any GetPopularTVShowsUseCaseProtocol

    // MARK: - Init
    init(
        getPopularMoviesUseCase: any GetPopularMoviesUseCaseProtocol,
        getPopularTVShowsUseCase: any GetPopularTVShowsUseCaseProtocol
    ) {
        self.getPopularMoviesUseCase = getPopularMoviesUseCase
        self.getPopularTVShowsUseCase = getPopularTVShowsUseCase
    }

    // MARK: - Data Loading

    func loadInitialData() async {
        await performLoad()
    }

    func refresh() async {
        await performLoad()
    }

    func retryAll() async {
        await performLoad()
    }

    func loadMore(_ mediaType: MediaType) async {
        switch mediaType {
        case .movie:
            await loadMovies(reset: false)
        case .tvShow:
            await loadTVShows(reset: false)
        }
    }

    // MARK: - Private

    private func performLoad() async {
        async let moviesLoad: Void = loadMovies(reset: true)
        async let tvLoad: Void = loadTVShows(reset: true)
        _ = await (moviesLoad, tvLoad)
    }

    private func loadMovies(reset: Bool) async {
        if reset {
            moviesPage = 1
            canLoadMoreMovies = true
            isLoadingMovies = true
            moviesError = nil
            movieIDs = []
        }
        guard canLoadMoreMovies, !isLoadingMoreMovies else { return }
        isLoadingMoreMovies = true

        do {
            let result = try await getPopularMoviesUseCase.execute(page: moviesPage)
            if reset {
                popularMovies = result.items.filter { movieIDs.insert($0.id).inserted }
            } else {
                let newItems = result.items.filter { movieIDs.insert($0.id).inserted }
                popularMovies.append(contentsOf: newItems)
            }
            moviesPage = result.currentPage + 1
            canLoadMoreMovies = result.hasNextPage
        } catch {
            moviesError = error
        }

        isLoadingMovies = false
        isLoadingMoreMovies = false
    }

    private func loadTVShows(reset: Bool) async {
        if reset {
            tvShowsPage = 1
            canLoadMoreTVShows = true
            isLoadingTVShows = true
            tvShowsError = nil
            tvShowIDs = []
        }
        guard canLoadMoreTVShows, !isLoadingMoreTVShows else { return }
        isLoadingMoreTVShows = true

        do {
            let result = try await getPopularTVShowsUseCase.execute(page: tvShowsPage)
            if reset {
                popularTVShows = result.items.filter { tvShowIDs.insert($0.id).inserted }
            } else {
                let newItems = result.items.filter { tvShowIDs.insert($0.id).inserted }
                popularTVShows.append(contentsOf: newItems)
            }
            tvShowsPage = result.currentPage + 1
            canLoadMoreTVShows = result.hasNextPage
        } catch {
            tvShowsError = error
        }

        isLoadingTVShows = false
        isLoadingMoreTVShows = false
    }
}
