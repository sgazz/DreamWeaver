import SwiftUI
import SwiftData

struct DreamDetailView: View {
    let dream: Dream

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .long
        f.timeStyle = .short
        return f
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DreamGradient.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        dateAndMode
                        reconstructionSection
                        originalFragmentsSection
                        deleteButton
                    }
                    .padding()
                }

                if let copied = copiedText {
                    VStack {
                        Spacer()
                        Text(copied)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.black)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 20)
                            .background(Color.neonCyan)
                            .clipShape(Capsule())
                            .shadow(color: .neonCyan.opacity(0.4), radius: 8)
                            .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.easeInOut(duration: 0.3), value: copiedText)
                }
            }
            .navigationTitle(dream.title)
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

    private var dateAndMode: some View {
        HStack {
            Text(dateFormatter.string(from: dream.date))
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.textSecondary)

            Spacer()

            ModeBadge(mode: dream.mode)
        }
    }

    @State private var copiedText: String? = nil

    private var reconstructionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Reconstruction")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.textSecondary)
                .textCase(.uppercase)

            Text(dream.reconstruction)
                .font(.system(size: 16, weight: .light, design: .serif))
                .foregroundStyle(.white)
                .lineSpacing(6)
        }
        .padding(16)
        .glass()
        .onLongPressGesture {
            UIPasteboard.general.string = dream.reconstruction
            HapticFeedbackManager.success()
            copiedText = "Reconstruction copied"
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                copiedText = nil
            }
        }
    }

    private var originalFragmentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Original Fragments")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.textSecondary)
                .textCase(.uppercase)

            Text(dream.content)
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.textSecondary)
                .italic()
        }
        .padding(16)
        .glass()
        .onLongPressGesture {
            UIPasteboard.general.string = dream.content
            HapticFeedbackManager.success()
            copiedText = "Fragments copied"
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                copiedText = nil
            }
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            HapticFeedbackManager.error()
            modelContext.delete(dream)
            dismiss()
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete Dream")
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
        .background(Color.red.opacity(0.2))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red.opacity(0.5), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    DreamDetailView(
        dream: Dream(
            title: "Voz i more",
            content: "Voz… škola… more…",
            reconstruction: "Hodaš kroz hodnik škole...",
            mode: "Realistic"
        )
    )
}
