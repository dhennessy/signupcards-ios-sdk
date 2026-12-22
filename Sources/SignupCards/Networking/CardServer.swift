import Foundation

/// The public API used by cards.
struct CardServer: Sendable {
    let url: URL
    let session: URLSession

    #if os(macOS) || targetEnvironment(macCatalyst)
    static let platform = "mac"
    #else
    static let platform = "ios"
    #endif

    func settings(list: String) async throws -> CardSettings {
        let url = url.appending(path: "v1/cards/\(list)").appending(queryItems: [URLQueryItem(name: "platform", value: Self.platform)])
        return try await send(URLRequest(url: url))
    }

    func subscribe(list: String, email: String, name: String?) async throws -> SavedSubscription {
        var request = URLRequest(url: url.appending(path: "v1/cards/\(list)/subscriptions"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(SignUpRequest(email: email, name: name, surface: Self.platform))
        return try await send(request)
    }

    func status(token: String) async throws -> SubscriptionStatus {
        let response: StatusResponse = try await send(subscriptionRequest("GET", token: token))
        return response.status
    }

    func unsubscribe(token: String) async throws {
        let _: StatusResponse = try await send(subscriptionRequest("DELETE", token: token))
    }

    private func subscriptionRequest(_ method: String, token: String) -> URLRequest {
        var request = URLRequest(url: url.appending(path: "v1/subscription"), cachePolicy: .reloadIgnoringLocalCacheData)
        request.httpMethod = method
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }

    private func send<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        var request = request
        request.timeoutInterval = 15
        request.httpShouldHandleCookies = false

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw SignupCardsError.offline
        }

        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            throw ServerFailure(data: data).error
        }
        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw SignupCardsError.server(message: ServerFailure.unknownMessage)
        }
    }
}
