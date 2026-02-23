import Foundation

struct PagedResult<T> {
    let items: [T]
    let currentPage: Int
    let totalPages: Int
    let totalResults: Int

    var hasNextPage: Bool {
        currentPage < totalPages
    }
}
