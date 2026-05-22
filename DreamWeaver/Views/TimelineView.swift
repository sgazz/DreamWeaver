import SwiftUI
import SwiftData

struct TimelineView: View {
    @Query(sort: \Dream.date, order: .reverse) private var dreams: [Dream]
    @State private var selectedDream: Dream? = nil
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            ZStack {
                DreamGradient.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        header
                        if dreams.isEmpty {
                            emptyState
                        } else {
                            dreamList
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Timeline")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedDream) { dream in
                DreamDetailView(dream: dream)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your Timeline")
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                Text("\(dreams.count) dream\(dreams.count == 1 ? "" : "s") recorded")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(Color.textSecondary)
            }
            Spacer()
        }
    }

    private var dreamList: some View {
        LazyVStack(spacing: 16) {
            ForEach(Array(dreams.enumerated()), id: \.element.id) { index, dream in
                TimelineCard(dream: dream)
                    .onTapGesture {
                        HapticFeedbackManager.light()
                        selectedDream = dream
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            HapticFeedbackManager.medium()
                            modelContext.delete(dream)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .bottom)),
                        removal: .opacity.combined(with: .move(edge: .trailing))
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: dreams.count)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.textSecondary)
            Text("No dreams yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
            Text("Capture your first dream fragment to begin your timeline.")
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 80)
    }
}

struct TimelineCard: View {
    let dream: Dream

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(dateFormatter.string(from: dream.date))
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(Color.textSecondary)

                    Spacer()

                    ModeBadge(mode: dream.mode)
                }

                Text(dream.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)

                Text(dream.content)
                    .font(.system(size: 13, weight: .light))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .glass()
    }
}

struct ModeBadge: View {
    let mode: String

    var body: some View {
        Text(mode)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.black)
            .padding(.vertical, 4)
            .padding(.horizontal, 10)
            .background(
                mode.lowercased() == "surreal"
                    ? DreamGradient.neonPurple
                    : DreamGradient.neonCyan
            )
            .clipShape(Capsule())
    }
}

#Preview {
    TimelineView()
}
