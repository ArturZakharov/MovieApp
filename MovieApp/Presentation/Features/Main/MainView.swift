import SwiftUI

struct MainView: View {

    @Environment(Coordinator<MainCoordinatorPages>.self) private var mainCoordinator
    @State private var viewModel: MainViewModel

    init(viewModel: MainViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        mainContent
            .task { await viewModel.loadInitialData() }
            .background {
                LinearGradient.appBackground
                    .ignoresSafeArea()
            }
            .navigationTitle("MovieApp")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 4) {
                        Button {
                            mainCoordinator.push(.search, type: .sheet)
                        } label: {
                            Image(systemName: "magnifyingglass").fontWeight(.semibold)
                        }
                        Button {
                            mainCoordinator.push(.favorite, type: .sheet)
                        } label: {
                            Image(systemName: "heart.fill")
                                .fontWeight(.semibold)
                                .foregroundStyle(.pink)
                        }
                    }
                }
            }
    }

    
    // MARK: - Main Content
    @ViewBuilder
    private var mainContent: some View {
        if viewModel.isScreenError, let error = viewModel.screenError {
            ErrorView(error: error) {
                await viewModel.retryAll()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    mediaSection(
                        title: "Popular TV Shows",
                        systemImage: "tv",
                        items: viewModel.popularTVShows,
                        isLoading: viewModel.isLoadingTVShows,
                        error: viewModel.tvShowsError,
                        emptyIcon: "tv.slash",
                        emptyTitle: "No Shows Found",
                        emptyMessage: "Could not load popular TV shows.",
                        onTap: { mainCoordinator.push(.mediaDetails(id: $0.id, mediaType: .tvShow)) },
                        onLoadMore: { await viewModel.loadMore(.tvShow) },
                        onRetry: { await viewModel.retryAll() }
                    )

                    mediaSection(
                        title: "Popular Movies",
                        systemImage: "film",
                        items: viewModel.popularMovies,
                        isLoading: viewModel.isLoadingMovies,
                        error: viewModel.moviesError,
                        emptyIcon: "tv.slash",
                        emptyTitle: "No Movies Found",
                        emptyMessage: "Could not load popular movies.",
                        onTap: { mainCoordinator.push(.mediaDetails(id: $0.id, mediaType: .movie)) },
                        onLoadMore: { await viewModel.loadMore(.movie) },
                        onRetry: { await viewModel.retryAll() }
                    )
                }
                .padding(.vertical)
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }

    // MARK: - Reusable Section Builder

    private func mediaSection<Item: MediaDisplayable>(
        title: String,
        systemImage: String,
        items: [Item],
        isLoading: Bool,
        error: Error?,
        emptyIcon: String,
        emptyTitle: String,
        emptyMessage: String,
        onTap: @escaping (Item) -> Void,
        onLoadMore: @escaping () async -> Void,
        onRetry: @escaping () async -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: title, systemImage: systemImage)

            if isLoading && items.isEmpty {
                skeletonRow
            } else if let error, items.isEmpty {
                InlineErrorView(message: error.localizedDescription, retryAction: onRetry)
                    .padding(.horizontal)
            } else if items.isEmpty {
                EmptyStateView(icon: emptyIcon, title: emptyTitle, message: emptyMessage)
                    .frame(height: 140)
            } else {
                MediaCarousel(
                    items: items,
                    isLoadingMore: isLoading,
                    onTap: onTap,
                    onLoadMore: onLoadMore
                )
            }
        }
    }

    // MARK: - Helpers

    private func sectionHeader(title: String, systemImage: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(Color.appPurpleColor)
            Text(title)
                .font(.title3.bold())
        }
        .padding(.horizontal)
    }

    private var skeletonRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(0..<6, id: \.self) { _ in MediaCardSkeletonView() }
            }
            .padding(.horizontal)
        }
        .allowsHitTesting(false)
    }
}
