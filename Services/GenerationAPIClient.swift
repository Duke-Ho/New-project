import Foundation

struct GenerationAPIClient {
    func checkHealth(baseURL: String) async throws -> HealthResponse {
        let endpoint = try makeURL(path: "/healthz", baseURL: baseURL)
        let (data, response) = try await URLSession.shared.data(from: endpoint)
        try validate(response: response, data: data)
        return try JSONDecoder().decode(HealthResponse.self, from: data)
    }

    func generate(request: GenerationRequest, baseURL: String) async throws -> GenerationResponse {
        let endpoint = try makeURL(path: "/api/generate", baseURL: baseURL)
        var urlRequest = URLRequest(url: endpoint)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        try validate(response: response, data: data)
        return try JSONDecoder().decode(GenerationResponse.self, from: data)
    }

    private func makeURL(path: String, baseURL: String) throws -> URL {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidURL
        }

        return url
    }

    private func validate(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            let message = String(data: data, encoding: .utf8) ?? "Unknown server error"
            throw APIError.serverError(message)
        }
    }
}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The backend URL is invalid."
        case .invalidResponse:
            return "The backend returned an invalid response."
        case .serverError(let message):
            return message
        }
    }
}
