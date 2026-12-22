import Foundation

/// Turns an error response from the server into an error to throw.
struct ServerFailure {
    static let unknownMessage = "Something went wrong. Please try again."

    let error: any Error

    init(data: Data) {
        let details = try? JSONDecoder().decode(Body.self, from: data).error
        error = switch details?.code {
        case "invalid_token": UnknownTokenError()
        case "invalid_email": SignupCardsError.invalidEmail
        case "list_not_found": SignupCardsError.listNotFound
        case "rate_limited": SignupCardsError.tooManySignUps
        default: SignupCardsError.server(message: details?.message ?? Self.unknownMessage)
        }
    }

    private struct Body: Decodable {
        struct Details: Decodable {
            let code: String
            let message: String
        }

        let error: Details
    }
}
