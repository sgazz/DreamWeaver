import Foundation

final class OpenAIReconstructionService: DreamReconstructionService {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func reconstruct(fragments: String, mode: ReconstructionMode) async throws -> String {
        guard !apiKey.isEmpty else {
            throw ReconstructionError.invalidAPIKey
        }

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": "gpt-4o",
            "max_tokens": 500,
            "messages": [
                ["role": "system", "content": DreamSystemPrompt.build(for: mode)],
                ["role": "user", "content": fragments]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ReconstructionError.networkFailure
        }

        guard httpResponse.statusCode == 200 else {
            throw ReconstructionError.networkFailure
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let text = message["content"] as? String else {
            throw ReconstructionError.emptyResponse
        }

        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
