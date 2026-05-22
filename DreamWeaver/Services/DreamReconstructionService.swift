import Foundation

enum ReconstructionMode: String, CaseIterable, Identifiable {
    case realistic = "Realistic"
    case cinematic = "Cinematic"
    case surreal = "Surreal"

    var id: String { rawValue }

    var systemFlavor: String {
        switch self {
        case .realistic:
            return "Keep the dream grounded. Use logical scene transitions, plausible settings, and coherent cause-and-effect."
        case .cinematic:
            return "Heighten the drama. Use vivid visuals, strong pacing, dramatic tension, and film-like scene composition."
        case .surreal:
            return "Embrace the absurd. Allow impossible physics, sudden transformations, dreamlike illogic, and poetic juxtapositions."
        }
    }
}

enum ReconstructionError: Error {
    case networkFailure
    case emptyResponse
    case invalidAPIKey
    case unknown
}

protocol DreamReconstructionService {
    func reconstruct(fragments: String, mode: ReconstructionMode) async throws -> String
}

final class MockDreamReconstructionService: DreamReconstructionService {
    func reconstruct(fragments: String, mode: ReconstructionMode) async throws -> String {
        try await Task.sleep(nanoseconds: 1_500_000_000)

        let cleaned = fragments.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else {
            throw ReconstructionError.emptyResponse
        }

        switch mode {
        case .realistic:
            return realisticMock(for: cleaned)
        case .cinematic:
            return cinematicMock(for: cleaned)
        case .surreal:
            return surrealMock(for: cleaned)
        }
    }

    private func realisticMock(for fragments: String) -> String {
        """
        You find yourself drifting through familiar corridors, yet the architecture shifts subtly. The fragments of your memory—\(fragments)—begin to weave into a single coherent thread.

        The scene stabilizes. You recognize the place, though you cannot name it. Sounds become clearer: distant footsteps, a door closing, the hum of an old refrigerator. The dream breathes with quiet logic, each moment flowing into the next without rupture.
        """
    }

    private func cinematicMock(for fragments: String) -> String {
        """
        Light crashes across the horizon as \("\(fragments)".lowercased()) erupts into motion. The camera pulls back—wider, wider—until you see the vast stage of your own subconscious laid bare in high-contrast chiaroscuro.

        Tension grips every frame. Shadows lengthen. Colors saturate to impossible vibrancy. You are the protagonist in a film only you can direct, yet the plot unfolds with relentless, gorgeous inevitability.
        """
    }

    private func surrealMock(for fragments: String) -> String {
        """
        The rules of gravity dissolve. \(fragments) no longer describe things—they become the things, shifting like mercury under a heat lamp. A clock melts into a river of turquoise silk; you drink the hours and grow wings made of old postcards.

        Somewhere, a whale sings in a language of static and perfume. You understand every word. The dream refuses to end—it simply changes its mind about what it is, again and again, until waking feels like the strangest idea of all.
        """
    }
}
