import Foundation
import Observation

/// Game state for Find the Target: the rounds, which tile is green/pink,
/// and the shared session (score, timer, feedback).
@Observable
final class FindTheTargetModel {

    let session: GameSession
    private(set) var rounds: [TargetRound]
    /// Feedback colour for the tile the child just tapped, keyed by item id.
    private(set) var tileFeedback: [String: AnswerFeedback] = [:]

    init() {
        let game = GameID.findTheTarget
        session = GameSession(game: game)
        rounds = FindTheTargetEngine.makeRounds(count: game.totalRounds)
    }

    var current: TargetRound {
        rounds[min(session.roundIndex, rounds.count - 1)]
    }

    var prompt: String { "Find the \(current.target.name)!" }

    func tap(_ item: TargetItem) {
        guard session.canInteract else { return }
        let correct = item == current.target
        tileFeedback = [item.id: correct ? .correct : .wrong]
        if correct { Haptics.correct() } else { Haptics.tryAgain() }
        session.registerAnswer(correct: correct)
    }

    /// After Correct the board moves on; after Try Again the tiles reset
    /// and the child tries the same board again.
    func feedbackDismissed() {
        tileFeedback = [:]
        session.feedbackDismissed()
    }

    /// Restart / Replay: brand-new rounds, score and timer back to zero.
    func restart() {
        rounds = FindTheTargetEngine.makeRounds(count: session.totalRounds)
        tileFeedback = [:]
        session.reset()
    }
}
