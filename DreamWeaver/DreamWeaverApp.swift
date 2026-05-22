//
//  DreamWeaverApp.swift
//  DreamWeaver
//
//  Created by Gazza on 22. 5. 2026..
//

import SwiftUI
import SwiftData

@main
struct DreamWeaverApp: App {

    // MARK: - Developer Configuration
    // Set your AI provider and API key here before building the app.
    private static let aiProvider: AIProvider = .claude
    private static let apiKey: String = "YOUR_API_KEY_HERE"
    private static let useMockAI: Bool = true // Set to false when using real API

    private var reconstructionService: DreamReconstructionService {
        if Self.useMockAI {
            return MockDreamReconstructionService()
        }
        switch Self.aiProvider {
        case .claude:
            return ClaudeReconstructionService(apiKey: Self.apiKey)
        case .openAI:
            return OpenAIReconstructionService(apiKey: Self.apiKey)
        case .gemini:
            return GeminiReconstructionService(apiKey: Self.apiKey)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(reconstructionService: reconstructionService)
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: Dream.self)
    }
}
