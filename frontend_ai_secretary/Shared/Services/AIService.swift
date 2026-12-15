import Foundation

// MARK: - Errors

enum AIServiceError: LocalizedError {
    case invalidResponse
    case serverError(Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidResponse:   return "Invalid server response."
        case .serverError(let code): return "Server error: \(code)."
        case .decodingFailed:    return "Failed to decode response."
        }
    }
}

// MARK: - Response Models

private struct AnthropicResponse: Decodable {
    let content: [ContentBlock]
    struct ContentBlock: Decodable {
        let type: String
        let text: String?
    }
}

// MARK: - Service

final class AIService {

    static let shared = AIService()
    private init() {}

    private let apiURL = URL(string: "https://api.anthropic.com/v1/messages")!
    private let apiKey = "YOUR_API_KEY_HERE" // ⚠️ Замість цього використай Keychain або конфіг

    func sendMessage(messages: [[String: String]]) async throws -> String {
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let body: [String: Any] = [
            "model": "claude-sonnet-4-6",
            "max_tokens": 1024,
            "system": "You are a helpful productivity assistant called Serene. Be concise and supportive.",
            "messages": messages
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }
        guard httpResponse.statusCode == 200 else {
            throw AIServiceError.serverError(httpResponse.statusCode)
        }

        let decoded = try JSONDecoder().decode(AnthropicResponse.self, from: data)
        guard let text = decoded.content.first(where: { $0.type == "text" })?.text else {
            throw AIServiceError.decodingFailed
        }

        return text
    }
}
