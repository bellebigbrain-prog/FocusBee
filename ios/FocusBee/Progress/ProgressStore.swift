import Foundation
import Observation

/// Loads, changes and saves the player's progress.
///
/// Progress is stored as a small JSON file in the app's Application Support
/// folder, so it survives closing and reopening the app. Nothing leaves
/// the device.
@Observable
final class ProgressStore {

    private(set) var progress: PlayerProgress

    @ObservationIgnored private let fileURL: URL

    init(fileURL: URL = ProgressStore.defaultFileURL) {
        self.fileURL = fileURL
        self.progress = Self.load(from: fileURL)
    }

    // MARK: Questions the screens ask

    /// Approved rule (Q8): Easy is always open; each next mode opens when
    /// every game of the previous mode has been completed.
    func isUnlocked(_ difficulty: Difficulty) -> Bool {
        switch difficulty {
        case .easy:   return true
        case .medium: return isCompleted(.easy)
        case .hard:   return isCompleted(.medium)
        }
    }

    func isCompleted(_ difficulty: Difficulty) -> Bool {
        progress.completedModes.contains(difficulty)
    }

    func record(for game: GameID) -> GameRecord? {
        progress.records[game.rawValue]
    }

    /// The mode the child is working on now: the first unlocked mode that
    /// isn't finished yet (or Hard once everything is finished).
    var currentMode: Difficulty {
        Difficulty.allCases.first { isUnlocked($0) && !isCompleted($0) } ?? .hard
    }

    var hasSeenHowToPlay: Bool { progress.hasSeenHowToPlay }

    // MARK: Changes

    func markHowToPlaySeen() {
        guard !progress.hasSeenHowToPlay else { return }
        progress.hasSeenHowToPlay = true
        save()
    }

    /// Saves a finished game: keeps the best stars, score and correct
    /// answers, the fastest time, and counts the play. When every game of a
    /// mode has been finished, the mode becomes completed (which unlocks the next).
    @discardableResult
    func record(_ result: GameResult) -> RecordOutcome {
        let key = result.game.rawValue
        let previous = progress.records[key]
        var rec = previous ?? GameRecord(bestStars: 0, bestPoints: 0, bestCorrect: 0,
                                         totalRounds: result.total, bestSeconds: result.seconds,
                                         timesPlayed: 0)
        let isNewBest = previous == nil || result.points > rec.bestPoints

        rec.bestStars   = max(rec.bestStars, result.stars)
        rec.bestPoints  = max(rec.bestPoints, result.points)
        rec.bestCorrect = max(rec.bestCorrect, result.correct)
        rec.bestSeconds = previous == nil ? result.seconds : min(rec.bestSeconds, result.seconds)
        rec.totalRounds = result.total
        rec.timesPlayed += 1
        progress.records[key] = rec

        var newlyCompleted: Difficulty? = nil
        let mode = result.game.difficulty
        let allPlayed = GameID.games(for: mode).allSatisfy { progress.records[$0.rawValue] != nil }
        if allPlayed && !progress.completedModes.contains(mode) {
            progress.completedModes.append(mode)
            newlyCompleted = mode
        }

        save()
        return RecordOutcome(isNewBest: isNewBest, newlyCompletedMode: newlyCompleted)
    }

    /// True when a mode is finished but its Level Completion screen hasn't been shown yet.
    func needsCelebration(_ difficulty: Difficulty) -> Bool {
        isCompleted(difficulty) && !progress.celebratedModes.contains(difficulty)
    }

    func markCelebrated(_ difficulty: Difficulty) {
        guard !progress.celebratedModes.contains(difficulty) else { return }
        progress.celebratedModes.append(difficulty)
        save()
    }

    /// Where "Next Game" leads after `game`: first an unplayed game in the
    /// same mode, otherwise the following game if its mode is unlocked.
    /// `nil` means there is no next game (go to Your Journey).
    func nextGame(after game: GameID) -> GameID? {
        if let unplayed = GameID.games(for: game.difficulty)
            .first(where: { $0 != game && record(for: $0) == nil }) {
            return unplayed
        }
        if let following = game.next, isUnlocked(following.difficulty) {
            return following
        }
        return nil
    }

    /// Clears all progress (About screen, for testing and assessment).
    func reset() {
        progress = PlayerProgress()
        save()
    }

    #if DEBUG
    /// Developer menu only: marks a mode finished without playing it.
    func debugMarkCompleted(_ difficulty: Difficulty) {
        if !progress.completedModes.contains(difficulty) {
            progress.completedModes.append(difficulty)
        }
        save()
    }
    #endif

    // MARK: Saving

    static var defaultFileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base
            .appendingPathComponent("FocusBee", isDirectory: true)
            .appendingPathComponent("progress.json")
    }

    private static func load(from url: URL) -> PlayerProgress {
        guard let data = try? Data(contentsOf: url),
              let saved = try? JSONDecoder().decode(PlayerProgress.self, from: data) else {
            return PlayerProgress()
        }
        return saved
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(progress)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("FocusBee: could not save progress – \(error)")
        }
    }
}
