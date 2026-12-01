import Foundation
import Observation

/// The shared heart of every mini-game: rounds, score, feedback, pause and
/// the count-up timer. Each game keeps its own content and rules for what
/// is correct, and reports answers here.
///
/// Round flow:
///   answer → `registerAnswer(correct:)` → Correct or Try Again overlay
///   → overlay closes → `feedbackDismissed()` → next round (after Correct)
///   or the same round again (after Try Again) → … → result.
@Observable
final class GameSession {

    let game: GameID
    let totalRounds: Int

    /// 0-based index of the round being played.
    private(set) var roundIndex = 0
    /// Rounds answered correctly on the first try.
    private(set) var correctFirstTry = 0
    private(set) var points = 0
    /// True once the child has missed in the current round (no points for it then).
    private(set) var missedThisRound = false
    /// The overlay being shown, if any.
    private(set) var feedback: FeedbackOverlay.Kind? = nil
    /// Pause Menu (S3) is open.
    private(set) var isPaused = false
    /// Exit Confirmation (S7) is open.
    var isConfirmingExit = false
    /// Set when the last round is finished.
    private(set) var result: GameResult? = nil

    // Timer state. The display reads `elapsedSeconds(at:)` every second.
    @ObservationIgnored private var accumulated: TimeInterval = 0
    @ObservationIgnored private var runningSince: Date? = Date()

    init(game: GameID, totalRounds: Int? = nil) {
        self.game = game
        self.totalRounds = totalRounds ?? game.totalRounds
    }

    // MARK: State the screens read

    var isFinished: Bool { result != nil }

    /// Taps on the play area are ignored while an overlay is up.
    var canInteract: Bool {
        feedback == nil && !isPaused && !isConfirmingExit && !isFinished
    }

    /// "3" in "3/10".
    var displayRound: Int { min(roundIndex + 1, totalRounds) }

    /// Share of rounds completed, for the progress bar.
    var progress: Double {
        guard totalRounds > 0 else { return 0 }
        return Double(isFinished ? totalRounds : roundIndex) / Double(totalRounds)
    }

    func elapsedSeconds(at date: Date = Date()) -> Int {
        var total = accumulated
        if let start = runningSince { total += date.timeIntervalSince(start) }
        return max(0, Int(total))
    }

    // MARK: Answers

    func registerAnswer(correct: Bool) {
        guard canInteract else { return }
        if correct {
            if !missedThisRound {
                correctFirstTry += 1
                points += ScoringRules.pointsPerCorrect
            }
            feedback = .correct
        } else {
            missedThisRound = true
            feedback = .tryAgain
        }
    }

    /// Called when the Correct / Try Again overlay closes.
    func feedbackDismissed() {
        guard let shown = feedback else { return }
        feedback = nil
        guard shown == .correct else { return }   // Try Again: same round again

        if roundIndex + 1 < totalRounds {
            roundIndex += 1
            missedThisRound = false
        } else {
            finish()
        }
    }

    // MARK: Pause, restart

    func pause() {
        guard !isPaused, !isFinished else { return }
        if let start = runningSince {
            accumulated += Date().timeIntervalSince(start)
            runningSince = nil
        }
        isPaused = true
    }

    func resume() {
        guard isPaused else { return }
        isPaused = false
        isConfirmingExit = false
        runningSince = Date()
    }

    /// Starts the same game again from round 1.
    func reset() {
        roundIndex = 0
        correctFirstTry = 0
        points = 0
        missedThisRound = false
        feedback = nil
        isPaused = false
        isConfirmingExit = false
        result = nil
        accumulated = 0
        runningSince = Date()
    }

    private func finish() {
        let seconds = elapsedSeconds()
        accumulated = TimeInterval(seconds)
        runningSince = nil
        result = GameResult(game: game,
                            correct: correctFirstTry,
                            total: totalRounds,
                            seconds: seconds,
                            points: points)
    }
}
