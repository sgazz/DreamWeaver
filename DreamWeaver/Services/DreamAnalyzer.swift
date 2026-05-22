import Foundation

struct DreamStats {
    let totalDreams: Int
    let realisticCount: Int
    let cinematicCount: Int
    let surrealCount: Int
    let currentStreak: Int
    let longestStreak: Int
    let themes: [(word: String, count: Int)]
    let dreamsByWeek: [(date: Date, count: Int)]
    let dailyActivity: [Date: Int]
}

struct DreamAnalyzer {
    static func analyze(dreams: [Dream]) -> DreamStats {
        let realistic = dreams.filter { $0.mode.lowercased() == "realistic" }.count
        let cinematic = dreams.filter { $0.mode.lowercased() == "cinematic" }.count
        let surreal = dreams.filter { $0.mode.lowercased() == "surreal" }.count

        let calendar = Calendar.current
        let sorted = dreams.sorted { $0.date < $1.date }

        var currentStreak = 0
        var longestStreak = 0
        var tempStreak = 0
        var lastDate: Date?

        for dream in sorted {
            let dreamDay = calendar.startOfDay(for: dream.date)
            if let last = lastDate {
                let diff = calendar.dateComponents([.day], from: last, to: dreamDay).day ?? 0
                if diff == 1 {
                    tempStreak += 1
                } else if diff > 1 {
                    longestStreak = max(longestStreak, tempStreak)
                    tempStreak = 1
                }
            } else {
                tempStreak = 1
            }
            lastDate = dreamDay
        }
        longestStreak = max(longestStreak, tempStreak)

        if let lastDream = sorted.last {
            let lastDay = calendar.startOfDay(for: lastDream.date)
            let today = calendar.startOfDay(for: Date())
            let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if diff <= 1 {
                currentStreak = tempStreak
            } else {
                currentStreak = 0
            }
        }

        let wordCounts = extractThemes(from: dreams)
        let topThemes = wordCounts.sorted { $0.value > $1.value }.prefix(12).map { ($0.key, $0.value) }

        let now = Date()
        var dreamsByWeek: [(Date, Int)] = []
        var dailyActivity: [Date: Int] = [:]

        for dayOffset in stride(from: -35, through: 0, by: 7) {
            let weekStart = calendar.date(byAdding: .day, value: dayOffset, to: now)!
            let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart)!
            let count = dreams.filter {
                let d = calendar.startOfDay(for: $0.date)
                return d >= weekStart && d <= weekEnd
            }.count
            dreamsByWeek.append((weekStart, count))
        }

        for dream in dreams {
            let day = calendar.startOfDay(for: dream.date)
            dailyActivity[day, default: 0] += 1
        }

        return DreamStats(
            totalDreams: dreams.count,
            realisticCount: realistic,
            cinematicCount: cinematic,
            surrealCount: surreal,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
            themes: topThemes,
            dreamsByWeek: dreamsByWeek,
            dailyActivity: dailyActivity
        )
    }

    private static let stopWords: Set<String> = [
        "the", "a", "an", "and", "or", "but", "in", "on", "at", "to", "for", "of", "with", "by",
        "is", "was", "were", "be", "been", "being", "have", "has", "had", "do", "does", "did",
        "will", "would", "could", "should", "may", "might", "can", "shall", "i", "you", "he",
        "she", "it", "we", "they", "me", "him", "her", "us", "them", "my", "your", "his", "its",
        "our", "their", "this", "that", "these", "those", "not", "no", "yes", "so", "if", "then",
        "than", "as", "very", "too", "just", "only", "also", "even", "still", "yet", "already",
        "voz", "škola", "more", "neko", "jurio", "plava", "svetlost", "hodnik", "vidiš", "čuješ",
        "zidovi", "prozori", "vodu", "vrata", "odjednom", "čeka", "pozadi", "čuješ", "korake",
        "postaje", "plavkasto", "ulaziš", "vidiš", "gdje", "putanje", "sam", "kroz", "ali", "nije",
        "običan", "se", "protežu", "beskonačnost", "prelazaš", "već", "stojiš", "železničkoj",
        "stanici", "tu", "pozadi", "postaje", "ulaziš", "ne", "vidiš", "gdje", "je", "samo"
    ]

    private static func extractThemes(from dreams: [Dream]) -> [String: Int] {
        var counts: [String: Int] = [:]
        for dream in dreams {
            let text = "\(dream.title) \(dream.content) \(dream.reconstruction)".lowercased()
            let words = text.components(separatedBy: CharacterSet.letters.inverted)
                .filter { $0.count >= 3 && !stopWords.contains($0) }
            for word in words {
                counts[word, default: 0] += 1
            }
        }
        return counts
    }
}
