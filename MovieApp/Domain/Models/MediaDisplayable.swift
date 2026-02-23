import Foundation

protocol MediaDisplayable: Identifiable where ID == Int {
    var displayTitle: String { get }
    var posterPath: String? { get }
    var voteAverage: Double { get }
    var mediaType: MediaType { get }
    var posterURL: URL? { get }
}
