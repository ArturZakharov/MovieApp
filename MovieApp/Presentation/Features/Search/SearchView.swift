import SwiftUI

struct SearchView: View {

    @State private var viewModel: SearchViewModel
    @Environment(Coordinator<MainCoordinatorPages>.self) private var coordinator
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                    .padding()

                ZStack {
                    if viewModel.isLoading && viewModel.results.isEmpty {
                        ScrollView(showsIndicators: false) {
                            MediaGridSkeletonView()
                                .padding(.top, 8)
                        }
                        .allowsHitTesting(false)
                    } else if let error = viewModel.error, viewModel.results.isEmpty {
                        ErrorView(error: error) {
                            await viewModel.retry()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if viewModel.results.isEmpty && viewModel.hasSearched {
                        EmptyStateView(
                            icon: "magnifyingglass",
                            title: "No Results",
                            message: "No movies or TV shows found for \"\(viewModel.searchText)\"."
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if viewModel.results.isEmpty {
                        searchPrompt
                    } else {
                        resultsGrid
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onChange(of: viewModel.searchText) { _, _ in
            viewModel.onSearchTextChanged()
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        @Bindable var vm = viewModel
        return HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Movies, TV shows…", text: $vm.searchText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.clearSearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color.appSecondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Results Grid

    private var resultsGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.results) { item in
                    MediaCardView(item: item, width: 160)
                        .onTapGesture {
                            coordinator.pop(type: .sheet)
                            coordinator.push(.mediaDetails(id: item.id, mediaType: item.mediaType))
                        }
                        .task {
                            guard item.id == viewModel.results.last?.id else { return }
                            await viewModel.loadMoreIfNeeded(currentItem: item)
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            if viewModel.isLoading && !viewModel.results.isEmpty {
                ProgressView().padding()
            }
        }
    }

    // MARK: - Search Prompt

    private var searchPrompt: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkle.magnifyingglass")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)
                .symbolRenderingMode(.hierarchical)
            Text("Search for Movies & TV Shows")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
