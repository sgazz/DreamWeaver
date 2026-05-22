import Foundation

final class GeminiReconstructionService: DreamReconstructionService {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func reconstruct(fragments: String, mode: ReconstructionMode) async throws -> String {
        guard !apiKey.isEmpty else {
            throw ReconstructionError.invalidAPIKey
        }

        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw ReconstructionError.networkFailure
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": DreamSystemPrompt.build(for: mode)],
                        ["text": fragments]
                    ]
                ]
            ],
            "generationConfig": [
                "maxOutputTokens": 500,
                "temperature": 0.8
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
              let candidates = json["candidates"] as? [[String: Any]],
              let first = candidates.first,
              let content = first["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let firstPart = parts.first,
              let text = firstPart["text"] as? String else {
            throw ReconstructionError.emptyResponse
        }

        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
