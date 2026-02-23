import Foundation
import Observation

@MainActor
@Observable
final class DetailViewModel {

    // MARK: - State
    var detail: MediaDetail?
    var videos: [VideoItem] = []
    var isLoading = true
    var error: Error?
    var isFavorite = false
    var isTogglingFavorite = false

    // MARK: - Props
    let mediaId: Int
    let mediaType: MediaType

    var trailerVideo: VideoItem? {
        videos.first(where: { $0.isYouTubeTrailer }) ?? videos.first(where: { $0.isYouTube })
    }

    // MARK: - Dependencies
    private let getMovieDetailUseCase: any GetMovieDetailUseCaseProtocol
    private let getTVShowDetailUseCase: any GetTVShowDetailUseCaseProtocol
    private let getMovieVideosUseCase: any GetMediaVideosUseCaseProtocol
    private let getTVShowVideosUseCase: any GetMediaVideosUseCaseProtocol
    private let checkFavoriteUseCase: any CheckFavoriteUseCaseProtocol
    private let addFavoriteUseCase: any AddFavoriteUseCaseProtocol
    private let removeFavoriteUseCase: any RemoveFavoriteUseCaseProtocol

    // MARK: - Init
    init(
        mediaId: Int,
        mediaType: MediaType,
        getMovieDetailUseCase: any GetMovieDetailUseCaseProtocol,
        getTVShowDetailUseCase: any GetTVShowDetailUseCaseProtocol,
        getMovieVideosUseCase: any GetMediaVideosUseCaseProtocol,
        getTVShowVideosUseCase: any GetMediaVideosUseCaseProtocol,
        checkFavoriteUseCase: any CheckFavoriteUseCaseProtocol,
        addFavoriteUseCase: any AddFavoriteUseCaseProtocol,
        removeFavoriteUseCase: any RemoveFavoriteUseCaseProtocol
    ) {
        self.mediaId = mediaId
        self.mediaType = mediaType
        self.getMovieDetailUseCase = getMovieDetailUseCase
        self.getTVShowDetailUseCase = getTVShowDetailUseCase
        self.getMovieVideosUseCase = getMovieVideosUseCase
        self.getTVShowVideosUseCase = getTVShowVideosUseCase
        self.checkFavoriteUseCase = checkFavoriteUseCase
        self.addFavoriteUseCase = addFavoriteUseCase
        self.removeFavoriteUseCase = removeFavoriteUseCase
    }

    // MARK: - Public
    func load() async {
        isLoading = true
        error = nil

        do {
            async let detailTask = fetchDetail()
            async let videosTask = fetchVideos()
            async let favoriteTask = checkFavoriteUseCase.execute(id: mediaId, type: mediaType)

            detail = try await detailTask
            videos = (try? await videosTask) ?? []
            isFavorite = (try? await favoriteTask) ?? false
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func retry() async {
        await load()
    }

    func toggleFavorite() async {
        guard let detail, !isTogglingFavorite else { return }
        isTogglingFavorite = true

        do {
            if isFavorite {
                try await removeFavoriteUseCase.execute(id: mediaId, type: mediaType)
            } else {
                let item = FavoriteItem(
                    id: detail.id,
                    type: mediaType,
                    title: detail.title,
                    posterPath: detail.posterPath,
                    rating: detail.voteAverage,
                    imageURL: detail.posterPath.map { APIConstants.imageBaseURL + $0 }
                )
                try await addFavoriteUseCase.execute(item)
            }
            isFavorite.toggle()
        } catch {
            // Error silently ignored; could show a toast in a future iteration
        }

        isTogglingFavorite = false
    }

    // MARK: - Private
    private func fetchDetail() async throws -> MediaDetail {
        switch mediaType {
        case .movie: return try await getMovieDetailUseCase.execute(id: mediaId)
        case .tvShow: return try await getTVShowDetailUseCase.execute(id: mediaId)
        }
    }

    private func fetchVideos() async throws -> [VideoItem] {
        switch mediaType {
        case .movie: return try await getMovieVideosUseCase.execute(id: mediaId)
        case .tvShow: return try await getTVShowVideosUseCase.execute(id: mediaId)
        }
    }
}
