import Foundation

enum APIError: LocalizedError {
    case invalidResponse
    case server(Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: "Некорректный ответ сервера"
        case .server(let code): "Сервер вернул ошибку \(code)"
        }
    }
}

struct APIClient {
    var baseURL: URL

    init(baseURL: URL? = nil) {
        let environmentURL = ProcessInfo.processInfo.environment["HOMIE_API_URL"].flatMap(URL.init(string:))
        self.baseURL = baseURL ?? environmentURL ?? URL(string: "http://127.0.0.1:8080/api")!
    }

    private var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    private var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    func fetchBootstrap() async throws -> BootstrapPayload {
        try await request(path: "bootstrap")
    }

    func createTask(_ task: HomieTask) async throws -> HomieTask {
        try await request(path: "tasks", method: "POST", body: task)
    }

    func updateTask(_ task: HomieTask) async throws -> HomieTask {
        try await request(path: "tasks/\(task.id)", method: "PUT", body: task)
    }

    func completeTask(id: UUID, completed: Bool) async throws -> HomieTask {
        struct Completion: Codable { let completed: Bool }
        return try await request(path: "tasks/\(id)/completion", method: "PATCH", body: Completion(completed: completed))
    }

    func sendMessage(_ message: ChatMessage) async throws -> ChatMessage {
        try await request(path: "chats/\(message.chatId)/messages", method: "POST", body: message)
    }

    func joinHousehold(code: String, userName: String) async throws -> HouseholdProfile {
        struct JoinRequest: Encodable {
            let code: String
            let userName: String
        }
        return try await request(
            path: "households/join",
            method: "POST",
            body: JoinRequest(code: code, userName: userName)
        )
    }

    func createHousehold(name: String, userName: String, emails: [String]) async throws -> HouseholdProfile {
        struct CreateRequest: Encodable {
            let name: String
            let userName: String
            let emails: [String]
        }
        return try await request(
            path: "households",
            method: "POST",
            body: CreateRequest(name: name, userName: userName, emails: emails)
        )
    }

    private func request<Response: Decodable>(path: String, method: String = "GET") async throws -> Response {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        return try await execute(request)
    }

    private func request<Response: Decodable, Body: Encodable>(
        path: String,
        method: String,
        body: Body
    ) async throws -> Response {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        return try await execute(request)
    }

    private func execute<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw APIError.server(http.statusCode) }
        return try decoder.decode(Response.self, from: data)
    }
}

