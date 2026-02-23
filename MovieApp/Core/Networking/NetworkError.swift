import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case noData
    case networkUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let code):
            return "Server returned an error (code \(code))."
        case .decodingError:
            return "Failed to decode the server response."
        case .noData:
            return "No data was received."
        case .networkUnavailable:
            return "Network is unavailable. Please check your connection."
        }
    }
}
