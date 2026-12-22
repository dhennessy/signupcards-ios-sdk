import Foundation

/// Why something could not be done. `localizedDescription` is suitable for showing to people.
public enum SignupCardsError: LocalizedError, Equatable, Sendable {
    case invalidEmail
    /// There is no list with this key.
    case listNotFound
    case tooManySignUps
    /// The server could not be reached.
    case offline
    case server(message: String)

    public var errorDescription: String? {
        switch self {
        case .invalidEmail: "Enter a valid email address."
        case .listNotFound: "This list does not exist."
        case .tooManySignUps: "Too many sign-ups. Please try again in a minute."
        case .offline: "Could not connect. Check your connection and try again."
        case .server(let message): message
        }
    }
}
