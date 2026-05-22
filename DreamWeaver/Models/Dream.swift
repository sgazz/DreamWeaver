import Foundation
import SwiftData

@Model
class Dream {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var reconstruction: String
    var mode: String
    var date: Date
    var emotions: [String]
    var themes: [String]
    var audioURL: String?

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        reconstruction: String,
        mode: String,
        date: Date = Date(),
        emotions: [String] = [],
        themes: [String] = [],
        audioURL: String? = nil
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.reconstruction = reconstruction
        self.mode = mode
        self.date = date
        self.emotions = emotions
        self.themes = themes
        self.audioURL = audioURL
    }
}
