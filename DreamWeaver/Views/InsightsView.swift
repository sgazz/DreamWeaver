import SwiftUI
import SwiftData

struct InsightsView: View {
    @Query(sort: \Dream.date, order: .reverse) private var dreams: [Dream]

    private var stats: DreamStats {
        DreamAnalyzer.analyze(dreams: dreams)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DreamGradient.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        headerSection
                        statsGrid
                        ModeDistributionView(
                            realistic: stats.realisticCount,
                            cinematic: stats.cinematicCount,
                            surreal: stats.surrealCount
                        )
                        ActivityHeatmap(dailyActivity: stats.dailyActivity)
                        if !stats.themes.isEmpty {
                            ThemeBubblesView(themes: stats.themes)
                        }
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Your Subconscious")
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundStyle(.white)
            Text("Patterns in your dreamscape")
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statsGrid: some View {
        HStack(spacing: 16) {
            RingCounterView(
                value: stats.totalDreams,
                label: "Dreams",
                color: .neonCyan
            )

            VStack(spacing: 12) {
                StreakBadge(streak: stats.currentStreak, label: "Current Streak")
                StreakBadge(streak: stats.longestStreak, label: "Best Streak")
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    InsightsView()
}
