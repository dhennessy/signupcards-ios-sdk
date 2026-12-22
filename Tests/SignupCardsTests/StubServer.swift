import Foundation
@testable import SignupCards

/// Answers requests without a network. Each one has its own address, so tests can run at the same time.
final class StubServer: Sendable {
    struct Call: Equatable {
        var request: String
        var token: String?
        var body: [String: String]?
    }

    let url = URL(string: "https://\(UUID().uuidString.lowercased()).test")!

    /// Sets the answer to a request such as "GET /v1/subscription". Anything without one fails as if offline.
    func answer(_ request: String, status: Int = 200, _ json: String) {
        StubProtocol.state.withLock { $0.answers[url.host()! + request] = (status, Data(json.utf8)) }
    }

    func goOffline() {
        StubProtocol.state.withLock { state in
            state.answers = state.answers.filter { !$0.key.hasPrefix(url.host()!) }
        }
    }

    var calls: [Call] {
        StubProtocol.state.withLock { $0.calls[url.host()!] ?? [] }
    }

    var cardServer: CardServer {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubProtocol.self]
        return CardServer(url: url, session: URLSession(configuration: configuration))
    }
}
