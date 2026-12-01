import CoreGraphics
import Observation

// MARK: - Scene data

/// One piece of scenery placed in a garden scene.
struct SceneProp: Equatable {
    let art: Art
    /// Centre, as a fraction of the scene's width / height.
    let x: CGFloat
    let y: CGFloat
    /// Width as a fraction of the scene's width (height follows the artwork).
    let width: CGFloat
    /// Drawing layer. A prop covers every bee whose layer is lower.
    let layer: Int
    let flipped: Bool
}

/// A place where a bee can hide, partly tucked behind scenery.
struct HidingSpot: Equatable {
    let x: CGFloat
    let y: CGFloat
    /// Bee width as a fraction of the scene's width.
    let size: CGFloat
    let layer: Int
    /// Slight head tilt in degrees, so the bees don't all look the same.
    let tilt: Double
}

/// A garden scene built from Belle's scenery art (no new illustrations).
struct GardenScene: Equatable {
    let name: String
    /// Where the meadow meets the sky, as a fraction of the height.
    let horizon: CGFloat
    let props: [SceneProp]
    let spots: [HidingSpot]

    /// Scenes are drawn 3 wide × 4 tall on every device.
    static let aspectRatio: CGFloat = 3.0 / 4.0
}

/// A bee placed in one hiding spot for this game.
struct HiddenBee: Identifiable, Equatable {
    let id: Int
    let spot: HidingSpot
    let face: MascotHead
}

// MARK: - Game model

/// Bee-Spotter (Visual Search): find the 5 bees hiding in a garden.
///
/// Each game picks one of the garden scenes and 5 of its 9 checked hiding
/// spots at random. Each bee found is one "round" in the shared session:
/// Correct after every bee. A tap on the scene that misses gives Try Again,
/// and the next bee found then scores 0 (approved rule Q3).
@Observable
final class BeeSpotterModel {

    static let beesPerGame = 5
    /// Friendly expressions only (no angry or sad faces hiding in the garden).
    static let faces: [MascotHead] = [.happy, .laughing, .starEyes, .surprised, .worried, .sleepy]

    let session: GameSession
    private(set) var scene: GardenScene
    private(set) var bees: [HiddenBee]
    private(set) var found: Set<Int> = []

    init() {
        session = GameSession(game: .beeSpotter, totalRounds: Self.beesPerGame)
        let board = Self.makeBoard()
        scene = board.scene
        bees = board.bees
    }

    var foundCount: Int { found.count }
    var remaining: Int { bees.count - found.count }

    func isFound(_ bee: HiddenBee) -> Bool { found.contains(bee.id) }

    var prompt: String {
        switch remaining {
        case 0:  return "You found them all!"
        case 1:  return "Find the last hidden bee!"
        default: return "Find the hidden bees! \(remaining) left"
        }
    }

    // MARK: Taps

    func tapBee(_ bee: HiddenBee) {
        guard session.canInteract, !found.contains(bee.id) else { return }
        found.insert(bee.id)
        Haptics.correct()
        session.registerAnswer(correct: true)
    }

    /// A tap on the scene that isn't a bee.
    func tapMiss() {
        guard session.canInteract else { return }
        Haptics.tryAgain()
        session.registerAnswer(correct: false)
    }

    func feedbackDismissed() {
        session.feedbackDismissed()
    }

    /// Restart / Replay: new scene and new hiding spots.
    func restart() {
        let board = Self.makeBoard()
        scene = board.scene
        bees = board.bees
        found = []
        session.reset()
    }

    // MARK: Board

    private struct Board {
        let scene: GardenScene
        let bees: [HiddenBee]
    }

    private static func makeBoard() -> Board {
        let scene = GardenScene.all.randomElement() ?? GardenScene.meadow
        let spots = scene.spots.shuffled().prefix(beesPerGame)
        let bees = spots.enumerated().map { index, spot in
            HiddenBee(id: index, spot: spot, face: faces.randomElement() ?? .happy)
        }
        return Board(scene: scene, bees: bees)
    }
}
