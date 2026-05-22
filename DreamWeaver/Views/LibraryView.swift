import SwiftUI
import SwiftData

struct LibraryView: View {
    @Query(sort: \Dream.date, order: .reverse) private var dreams: [Dream]
    @State private var searchText: String = ""
    @State private var selectedDream: Dream? = nil

    private var filteredDreams: [Dream] {
        if searchText.isEmpty { return dreams }
        let lower = searchText.lowercased()
        return dreams.filter {
            $0.title.lowercased().contains(lower)
                || $0.content.lowercased().contains(lower)
                || $0.reconstruction.lowercased().contains(lower)
                || $0.mode.lowercased().contains(lower)
        }
    }

    private var groupedDreams: [(String, [Dream])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"

        let grouped = Dictionary(grouping: filteredDreams) { dream in
            formatter.string(from: dream.date)
        }
        return grouped.sorted {
            guard let d1 = $0.value.first?.date, let d2 = $1.value.first?.date else { return false }
            return d1 > d2
        }.map { ($0.key, $0.value) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DreamGradient.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        searchBar
                        if dreams.isEmpty {
                            emptyState
                        } else if filteredDreams.isEmpty {
                            noResultsState
                        } else {
                            libraryList
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedDream) { dream in
                DreamDetailView(dream: dream)
            }
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.textSecondary)
            TextField("Search dreams...", text: $searchText)
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(.white)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
        .padding(12)
        .glass()
    }

    private var libraryList: some View {
        LazyVStack(spacing: 24, pinnedViews: .sectionHeaders) {
            ForEach(groupedDreams, id: \.0) { month, dreams in
                Section {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(dreams) { dream in
                            LibraryCard(dream: dream)
                                .onTapGesture {
                                    HapticFeedbackManager.light()
                                    selectedDream = dream
                                }
                                .pressableScale()
                        }
                    }
                } header: {
                    HStack {
                        Text(month)
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .foregroundStyle(Color.neonCyan)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    .background(
                        DreamGradient.background
                            .ignoresSafeArea()
                    )
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.textSecondary)
            Text("No dreams yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
            Text("Your reconstructed dreams will appear here.")
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 80)
    }

    private var noResultsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 36))
                .foregroundStyle(Color.textSecondary)
            Text("No matches found")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
        }
        .padding(.top, 80)
    }
}

struct LibraryCard: View {
    let dream: Dream

    private var dayFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f
    }

    private var weekdayFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .center, spacing: 2) {
                    Text(weekdayFormatter.string(from: dream.date))
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color.neonCyan)
                    Text(dayFormatter.string(from: dream.date))
                        .font(.system(size: 22, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                }
                .frame(width: 44)

                Spacer()

                ModeBadge(mode: dream.mode)
            }

            Text(dream.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)

            Text(dream.reconstruction)
                .font(.system(size: 12, weight: .light))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(3)
                .lineSpacing(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glass()
    }
}

#Preview {
    LibraryView()
}
