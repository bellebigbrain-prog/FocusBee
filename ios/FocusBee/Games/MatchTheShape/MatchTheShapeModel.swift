import Foundation
import Observation

/// Game state for Match the Shape.
@Observable
final class MatchTheShapeModel {

    let session: GameSession
    private(set) var rounds: [ShapeRound]
    private(set) var tileFeedback: [String: AnswerFeedback] = [:]

    init() {
        let game = GameID.matchTheShape
        session = GameSession(game: game)
        rounds = MatchTheShapeEngine.makeRounds(count: game.totalRounds)
    }

    var current: ShapeRound {
        rounds[min(session.roundIndex, rounds.count - 1)]
    }

    func tap(_ option: ShapeOption) {
        guard session.canInteract else { return }
        let correct = option == current.example
        tileFeedback = [option.id: correct ? .correct : .wrong]
        if correct { Haptics.correct() } else { Haptics.tryAgain() }
        session.registerAnswer(correct: correct)
    }

    func feedbackDismissed() {
        tileFeedback = [:]
        session.feedbackDismissed()
    }

    func restart() {
        rounds = MatchTheShapeEngine.makeRounds(count: session.totalRounds)
        tileFeedback = [:]
        session.reset()
    }
}
