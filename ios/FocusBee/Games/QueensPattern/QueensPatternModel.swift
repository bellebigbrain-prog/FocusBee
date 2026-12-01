import Foundation
import Observation

/// The six honeycomb colours, from Belle's glossy hex tiles.
enum HoneyColour: String, CaseIterable, Identifiable {
    case pink, blue, green, purple, cream, gold

    var id: String { rawValue }

    var art: Art {
        switch self {
        case .pink:   return .hexPink
        case .blue:   return .hexBlue
        case .green:  return .hexGreen
        case .purple: return .hexPurple
        case .cream:  return .hexCream
        case .gold:   return .hexGold
        }
    }
}

/// Queen's Pattern (Pattern Memory) – confirmed mechanic, do not change:
///  1. Show a sequence of coloured honeycomb tiles, one at a time.
///  2. Hold the whole sequence so the child can memorise it.
///  3. Hide the sequence.
///  4. Show empty answer slots.
///  5. The child picks colours to rebuild the sequence in the same order.
///  6. Check the completed sequence.
///  7. Correct or Try Again feedback (Try Again shows the same pattern again).
///  8. After 5 rounds, the result.
@Observable
final class QueensPatternModel {

    enum Phase { case watching, repeating, checking }

    /// Tiles per round (approved plan Q5).
    static let lengths = [3, 3, 4, 4, 5]
    /// Seconds each tile takes to appear, then the hold time (Q5).
    static let revealStep = 0.8
    static let holdTime = 2.0

    let session: GameSession
    private(set) var sequences: [[HoneyColour]]
    private(set) var phase: Phase = .watching
    /// How many tiles of the pattern are showing while watching.
    private(set) var revealed = 0
    private(set) var answer: [HoneyColour] = []
    /// After checking: which slots were right.
    private(set) var slotResults: [Bool]? = nil
    /// Changes whenever the pattern should be played (new round, retry, restart).
    private(set) var playToken = 0

    init() {
        session = GameSession(game: .queensPattern, totalRounds: Self.lengths.count)
        sequences = Self.makeSequences()
    }

    var sequence: [HoneyColour] {
        sequences[min(session.roundIndex, sequences.count - 1)]
    }

    var canChoose: Bool {
        phase == .repeating && session.canInteract && answer.count < sequence.count
    }

    // MARK: 1–4  Watch, hold, hide

    /// Plays the pattern. Runs from the view's `.task`, so it stops by itself
    /// if the screen goes away; it waits while the game is paused.
    @MainActor
    func playPattern() async {
        phase = .watching
        revealed = 0
        answer = []
        slotResults = nil

        for index in sequence.indices {
            guard await wait(Self.revealStep) else { return }
            revealed = index + 1
            Haptics.tap()
        }
        guard await wait(Self.holdTime) else { return }
        phase = .repeating
    }

    /// Sleeps for `seconds` of un-paused time. Returns false if cancelled.
    @MainActor
    private func wait(_ seconds: Double) async -> Bool {
        var left = seconds
        while left > 0 {
            if Task.isCancelled { return false }
            try? await Task.sleep(for: .milliseconds(100))
            if !session.isPaused && session.feedback == nil { left -= 0.1 }
        }
        return !Task.isCancelled
    }

    // MARK: 5  Rebuild

    func choose(_ colour: HoneyColour) {
        guard canChoose else { return }
        answer.append(colour)
        Haptics.tap()
        if answer.count == sequence.count { check() }
    }

    func undo() {
        guard phase == .repeating, session.canInteract, !answer.isEmpty else { return }
        answer.removeLast()
    }

    // MARK: 6–7  Check and feedback

    private func check() {
        phase = .checking
        let results = zip(answer, sequence).map { $0 == $1 }
        slotResults = results
        let correct = results.allSatisfy { $0 }
        if correct { Haptics.correct() } else { Haptics.tryAgain() }

        // Let the child see the green / pink slots for a moment first.
        let token = playToken
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            while session.isPaused { try? await Task.sleep(for: .milliseconds(100)) }
            // Skip if the game was restarted in the meantime.
            guard token == playToken, phase == .checking else { return }
            session.registerAnswer(correct: correct)
        }
    }

    /// After Correct: next pattern. After Try Again: the same pattern is shown again.
    func feedbackDismissed() {
        session.feedbackDismissed()
        if !session.isFinished { playToken += 1 }
    }

    func restart() {
        sequences = Self.makeSequences()
        session.reset()
        playToken += 1
    }

    // MARK: Patterns

    /// Random patterns; the same colour never sits next to itself, so every
    /// step is a visible change.
    static func makeSequences() -> [[HoneyColour]] {
        lengths.map { length in
            var pattern: [HoneyColour] = []
            for _ in 0..<length {
                let choices = HoneyColour.allCases.filter { $0 != pattern.last }
                pattern.append(choices.randomElement() ?? .gold)
            }
            return pattern
        }
    }
}
