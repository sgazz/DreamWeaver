import SwiftUI

struct ReconstructionModal: View {
    let fragments: String
    let reconstruction: String
    let mode: ReconstructionMode
    let onSave: () -> Void
    let onDiscard: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DreamGradient.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        modeBadge
                        reconstructionText
                        originalFragments
                        actionButtons
                    }
                    .padding()
                }
            }
            .navigationTitle("Dream Reconstruction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
            }
        }
    }

    private var modeBadge: some View {
        HStack {
            Image(systemName: mode == .surreal ? "eye.fill" : mode == .cinematic ? "film.fill" : "person.fill")
            Text(mode.rawValue)
        }
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(.black)
        .padding(.vertical, 6)
        .padding(.horizontal, 14)
        .background(
            mode == .surreal
                ? DreamGradient.neonPurple
                : DreamGradient.neonCyan
        )
        .clipShape(Capsule())
    }

    private var reconstructionText: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(reconstruction)
                .font(.system(size: 16, weight: .light, design: .serif))
                .foregroundStyle(.white)
                .lineSpacing(6)
        }
        .padding(16)
        .glass()
        .onLongPressGesture {
            UIPasteboard.general.string = reconstruction
            HapticFeedbackManager.success()
        }
    }

    private var originalFragments: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Original Fragments")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.textSecondary)
                .textCase(.uppercase)

            Text(fragments)
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.textSecondary)
                .italic()
        }
        .padding(16)
        .glass()
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button("Discard") {
                HapticFeedbackManager.light()
                dismiss()
                onDiscard()
            }
            .buttonStyle(GlowButtonStyle(color: .neonPurple))

            Button("Save Dream") {
                HapticFeedbackManager.success()
                dismiss()
                onSave()
            }
            .buttonStyle(GlowButtonStyle(color: .neonCyan))
        }
    }
}

#Preview {
    ReconstructionModal(
        fragments: "Voz… škola… more…",
        reconstruction: "Hodaš kroz hodnik škole...",
        mode: .realistic,
        onSave: {},
        onDiscard: {}
    )
}
