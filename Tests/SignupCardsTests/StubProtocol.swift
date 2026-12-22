import Foundation
import os

final class StubProtocol: URLProtocol, @unchecked Sendable {
    struct State {
        var answers: [String: (status: Int, data: Data)] = [:]
        var calls: [String: [StubServer.Call]] = [:]
    }

    static let state = OSAllocatedUnfairLock(initialState: State())

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        let name = "\(request.httpMethod!) \(url.path())" + (url.query().map { "?\($0)" } ?? "")
        let call = StubServer.Call(
            request: name,
            token: request.value(forHTTPHeaderField: "Authorization"),
            body: readBody().flatMap { try? JSONDecoder().decode([String: String].self, from: $0) }
        )
        let answer = Self.state.withLock { state in
            state.calls[url.host()!, default: []].append(call)
            return state.answers[url.host()! + name]
        }
        guard let answer else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        let response = HTTPURLResponse(url: url, statusCode: answer.status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: answer.data)
        client?.urlProtocolDidFinishLoading(self)
    }

    /// URLSession turns the body into a stream before it gets here.
    private func readBody() -> Data? {
        guard let stream = request.httpBodyStream else { return request.httpBody }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 1024)
        while case let count = stream.read(&buffer, maxLength: buffer.count), count > 0 { data.append(contentsOf: buffer[..<count]) }
        return data
    }
}
