import Foundation

enum TMDBEndpoint {
    case popularMovies(page: Int)
    case popularTVShows(page: Int)
    case multiSearch(query: String, page: Int)
    case movieDetail(id: Int)
    case tvShowDetail(id: Int)
    case movieVideos(id: Int)
    case tvShowVideos(id: Int)

    var path: String {
        switch self {
        case .popularMovies:              
            return "/movie/popular"
        case .popularTVShows:              
            return "/tv/popular"
        case .multiSearch:
            return "/search/multi"
        case .movieDetail(let id):         
            return "/movie/\(id)"
        case .tvShowDetail(let id):        
            return "/tv/\(id)"
        case .movieVideos(let id):         
            return "/movie/\(id)/videos"
        case .tvShowVideos(let id):        
            return "/tv/\(id)/videos"
        }
    }

    var method: String { "GET" }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .popularMovies(let page):
            return [URLQueryItem(name: "page", value: "\(page)")]
        case .popularTVShows(let page):
            return [URLQueryItem(name: "page", value: "\(page)")]
        case .multiSearch(let query, let page):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        case .movieDetail, .tvShowDetail, .movieVideos, .tvShowVideos:
            return nil
        }
    }
}
