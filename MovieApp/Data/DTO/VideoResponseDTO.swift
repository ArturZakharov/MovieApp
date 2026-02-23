import Foundation

struct VideoResponseDTO: Codable {
    let id: Int
    let results: [VideoDTO]
}

struct VideoDTO: Codable {
    let id: String
    let name: String
    let key: String
    let site: String
    let type: String
}
