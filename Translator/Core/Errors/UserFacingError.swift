import Foundation

/// Turns engine and network errors into short, actionable messages for the UI.
enum UserFacingError {
    static func message(for error: any Error) -> String {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return "You're offline. Check your connection and try again."
            case .timedOut:
                return "The request timed out. Try again."
            case .cannotConnectToHost, .cannotFindHost:
                return "Couldn't reach the API. Check the base URL in Settings."
            default:
                return urlError.localizedDescription
            }
        }
        if let localized = error as? any LocalizedError, let description = localized.errorDescription {
            return description
        }
        return error.localizedDescription
    }
}
