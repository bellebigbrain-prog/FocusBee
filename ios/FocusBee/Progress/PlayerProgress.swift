import Foundation

/// The best result a child has reached in one game.
struct GameRecord: Codable, Equatable {
    var bestStars: Int
    var bestPoints: Int
    var bestCorrect: Int
    var totalRounds: Int
    /// Fastest completion time in seconds.
    var bestSeconds: Int
    var timesPlayed: Int
}

/// Everything FocusBee remembers between launches.
struct PlayerProgress: Codable, Equatable {
    /// Best result per game, keyed by `GameID.rawValue`.
    var records: [String: GameRecord] = [:]
    /// Modes whose games have all been completed.
    var completedModes: [Difficulty] = []
    /// Modes whose Level Completion screen has already been shown.
    var celebratedModes: [Difficulty] = []
    /// After the first PLAY, How to Play is skipped.
    var hasSeenHowToPlay: Bool = false
}
