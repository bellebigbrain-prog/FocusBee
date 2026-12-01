import Foundation

/// The approved FocusBee scoring rules (plan Q2, Q3, Q6). Every game uses these.
enum ScoringRules {
    /// Q2: 20 points for each correct answer.
    static let pointsPerCorrect = 20

    /// Q6: 3 stars for 90% or more, 2 stars for 60–89%, otherwise 1 star.
    /// Finishing a game always earns at least 1 star.
    static func stars(correct: Int, total: Int) -> Int {
        guard total > 0 else { return 1 }
        let ratio = Double(correct) / Double(total)
        if ratio >= 0.9 { return 3 }
        if ratio >= 0.6 { return 2 }
        return 1
    }
}

/// What a finished game produced. Built only from what the child actually did.
struct GameResult: Equatable {
    let game: GameID
    /// Rounds answered correctly on the first try (Q3).
    let correct: Int
    let total: Int
    let seconds: Int
    let points: Int

    var stars: Int { ScoringRules.stars(correct: correct, total: total) }
}

/// What saving a result changed.
struct RecordOutcome: Equatable {
    /// True when this run beat the previous best score (or was the first play).
    let isNewBest: Bool
    /// The mode that became complete because of this result, if any.
    let newlyCompletedMode: Difficulty?
}
