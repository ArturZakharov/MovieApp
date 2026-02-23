import SwiftUI

struct FavoritesView: View {

    @State private var viewModel: FavoritesViewModel
    @Environment(Coordinator<MainCoordinatorPages>.self) private var coordinator
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    @MainActor
    init(viewModel: FavoritesViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    MediaGridSkeletonView()
                        .padding(.top)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                } else if let error = viewModel.error {
                    ErrorView(error: error) { await viewModel.retry() }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.favorites.isEmpty {
                    EmptyStateView(
                        icon: "heart.slash",
                        title: "No Favorites Yet",
                        message: "Tap the heart icon on any movie or TV show to save it here."
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    favoritesGrid
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .task {
            await viewModel.loadFavorites()
        }
    }

    private var favoritesGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.favorites) { item in
                    MediaCardView(item: item, width: 160)
                        .onTapGesture {
                            coordinator.pop(type: .sheet)
                            coordinator.push(.mediaDetails(id: item.id, mediaType: item.type))
                        }
                        .padding(4)
                        .contextMenu {
                            Button(role: .destructive) {
                                Task { await viewModel.removeFavorite(item) }
                            } label: {
                                Label("Remove from Favorites", systemImage: "heart.slash")
                            }
                        }
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}
