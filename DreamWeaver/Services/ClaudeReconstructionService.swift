import Foundation

final class ClaudeReconstructionService: DreamReconstructionService {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func reconstruct(fragments: String, mode: ReconstructionMode) async throws -> String {
        guard !apiKey.isEmpty else {
            throw ReconstructionError.invalidAPIKey
        }

        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "anthropic-dangerous-direct-browser-access")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 500,
            "system": DreamSystemPrompt.build(for: mode),
            "messages": [
                ["role": "user", "content": fragments]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ReconstructionError.networkFailure
        }

        guard httpResponse.statusCode == 200 else {
            if let errorJSON = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               errorJSON["error"] != nil {
                throw ReconstructionError.emptyResponse
            }
            throw ReconstructionError.networkFailure
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let first = content.first,
              let text = first["text"] as? String else {
            throw ReconstructionError.emptyResponse
        }

        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
