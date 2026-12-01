import Foundation
import Observation

/// Game state for Nectar Trail.
///
/// The bee starts on the bottom tile. The child taps (or drags along) the
/// next honeycomb tile, one at a time, until the bee reaches the flower.
///  • Next tile on the true path → the bee moves there.
///  • A neighbouring tile that belongs to a dead-end branch → Try Again.
///  • Anything else (a far-away tile, an empty cell) → the bee just wiggles;
///    it isn't counted as a mistake.
@Observable
final class NectarTrailModel {

    let session: GameSession
    private(set) var boards: [TrailBoard]
    /// Index in the board's path where the bee is.
    private(set) var position = 0
    /// The branch tile tapped by mistake (shown pink during Try Again).
    private(set) var wrongCell: HexCell? = nil
    /// Increases to make the bee wiggle.
    private(set) var nudges = 0

    init() {
        let game = GameID.nectarTrail
        session = GameSession(game: game)
        boards = NectarTrailEngine.makeBoards(count: game.totalRounds)
    }

    var board: TrailBoard { boards[min(session.roundIndex, boards.count - 1)] }
    var beeCell: HexCell { board.path[min(position, board.path.count - 1)] }
    var visited: Set<HexCell> { Set(board.path.prefix(position + 1)) }
    var reachedFlower: Bool { position >= board.path.count - 1 }

    /// A tap, or the finger entering a tile while dragging.
    /// `dragging` = true ignores empty cells silently instead of wiggling.
    func touch(_ cell: HexCell, dragging: Bool = false) {
        guard session.canInteract, !reachedFlower else { return }
        guard cell != beeCell, !visited.contains(cell) else { return }

        let next = board.path[position + 1]
        if cell == next {
            position += 1
            if reachedFlower {
                Haptics.correct()
                session.registerAnswer(correct: true)
            } else {
                Haptics.tap()
            }
            return
        }

        if board.trail.contains(cell) && HexGrid.areNeighbours(cell, beeCell) {
            wrongCell = cell
            Haptics.tryAgain()
            session.registerAnswer(correct: false)
            return
        }

        if !dragging { nudges += 1 }
    }

    /// After Correct: next board, bee back at the start.
    /// After Try Again: same board, the bee stays where it got to.
    func feedbackDismissed() {
        let roundBefore = session.roundIndex
        wrongCell = nil
        session.feedbackDismissed()
        if session.roundIndex != roundBefore { position = 0 }
    }

    func restart() {
        boards = NectarTrailEngine.makeBoards(count: session.totalRounds)
        position = 0
        wrongCell = nil
        session.reset()
    }
}
