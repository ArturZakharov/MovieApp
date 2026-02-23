import Foundation
import Observation

@MainActor
@Observable
final class SearchViewModel {

    // MARK: - State
    var searchText: String = ""
    var results: [MediaItem] = []
    var isLoading = false
    var error: Error?
    var hasSearched = false

    // MARK: - Pagination
    private var currentPage = 1
    private var totalPages = 1
    private var isLoadingMore = false
    var canLoadMore: Bool { currentPage <= totalPages && !results.isEmpty }
    private var resultsIDs = Set<Int>()

    // MARK: - Dependencies
    private let searchMediaUseCase: any SearchMediaUseCaseProtocol

    // MARK: - Debounce
    private var searchTask: Task<Void, Never>?

    // MARK: - Init
    init(searchMediaUseCase: any SearchMediaUseCaseProtocol) {
        self.searchMediaUseCase = searchMediaUseCase
    }

    // MARK: - Public
    func onSearchTextChanged() {
        searchTask?.cancel()
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !text.isEmpty else {
            results = []
            error = nil
            hasSearched = false
            isLoading = false
            return
        }

        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard let self, !Task.isCancelled else { return }
            await self.performSearch(query: text, reset: true)
        }
    }

    func loadMoreIfNeeded(currentItem item: MediaItem) async {
        guard let last = results.last, last.id == item.id, canLoadMore, !isLoadingMore else { return }
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        await performSearch(query: text, reset: false)
    }

    func retry() async {
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        await performSearch(query: text, reset: true)
    }

    func clearSearch() {
        searchTask?.cancel()
        searchText = ""
        results = []
        error = nil
        hasSearched = false
        isLoading = false
    }

    // MARK: - Private
    private func performSearch(query: String, reset: Bool) async {
        if reset {
            currentPage = 1
            isLoading = true
            error = nil
            results = []
            resultsIDs = []
        }

        guard !isLoadingMore else { return }
        isLoadingMore = true

        do {
            let result = try await searchMediaUseCase.execute(query: query, page: currentPage)
            if reset {
                results = result.items.filter { resultsIDs.insert($0.id).inserted }
            } else {
                let newItems = result.items.filter { resultsIDs.insert($0.id).inserted }
                results.append(contentsOf: newItems)
            }
            totalPages = result.totalPages
            currentPage = result.currentPage + 1
            hasSearched = true
        } catch {
            self.error = error
        }

        isLoading = false
        isLoadingMore = false
    }
}
