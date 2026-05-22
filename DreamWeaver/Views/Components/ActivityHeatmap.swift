import SwiftUI

struct ActivityHeatmap: View {
    let dailyActivity: [Date: Int]

    private var calendar: Calendar { Calendar.current }
    private let cellSize: CGFloat = 28
    private let cellSpacing: CGFloat = 4

    private var weeks: [[Date?]] {
        let today = calendar.startOfDay(for: Date())
        guard let startDate = calendar.date(byAdding: .day, value: -90, to: today) else { return [] }

        var weeks: [[Date?]] = []
        var currentWeek: [Date?] = Array(repeating: nil, count: 7)

        var date = startDate
        while date <= today {
            let weekday = (calendar.component(.weekday, from: date) + 5) % 7
            currentWeek[weekday] = date

            if weekday == 6 || calendar.isDate(date, inSameDayAs: today) {
                weeks.append(currentWeek)
                currentWeek = Array(repeating: nil, count: 7)
            }
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }

        if currentWeek.contains(where: { $0 != nil }) {
            weeks.append(currentWeek)
        }

        return weeks
    }

    private func intensity(for date: Date?) -> Double {
        guard let date = date else { return 0 }
        let count = dailyActivity[date] ?? 0
        return min(Double(count) / 3.0, 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dream Activity")
                .font(.system(size: 14, weight: .bold, design: .serif))
                .foregroundStyle(.white)

            let days = weeks
            HStack(spacing: cellSpacing) {
                VStack(spacing: cellSpacing) {
                    ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 14, height: cellSize)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: cellSpacing) {
                        ForEach(days.indices, id: \.self) { weekIndex in
                            VStack(spacing: cellSpacing) {
                                ForEach(0..<7, id: \.self) { dayIndex in
                                    let date = days[weekIndex][dayIndex]
                                    let intensityValue = intensity(for: date)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(
                                            intensityValue > 0
                                                ? Color.neonCyan.opacity(0.2 + intensityValue * 0.8)
                                                : Color.glassWhite
                                        )
                                        .frame(width: cellSize, height: cellSize)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(intensityValue > 0 ? Color.neonCyan.opacity(0.5) : Color.clear, lineWidth: 1)
                                        )
                                }
                            }
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                Text("Less")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.textSecondary)
                ForEach(0..<4) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.neonCyan.opacity(0.2 + Double(i) * 0.25))
                        .frame(width: 12, height: 12)
                }
                Text("More")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(16)
        .glass()
    }
}
