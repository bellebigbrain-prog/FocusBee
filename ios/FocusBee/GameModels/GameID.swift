import SwiftUI

/// The six FocusBee mini-games and everything the menus need to know
/// about them. Gameplay logic lives in each game's own folder (Stage 5).
enum GameID: String, CaseIterable, Identifiable, Codable, Hashable {
    case findTheTarget
    case beeSpotter
    case matchTheShape
    case nectarTrail
    case spotTheDifference
    case queensPattern

    var id: String { rawValue }

    /// 1–6, the order in the blueprint.
    var number: Int { (Self.allCases.firstIndex(of: self) ?? 0) + 1 }

    var difficulty: Difficulty {
        switch self {
        case .findTheTarget, .beeSpotter:        return .easy
        case .matchTheShape, .nectarTrail:       return .medium
        case .spotTheDifference, .queensPattern: return .hard
        }
    }

    var title: String {
        switch self {
        case .findTheTarget:     return "Find the Target"
        case .beeSpotter:        return "Bee-Spotter"
        case .matchTheShape:     return "Match the Shape"
        case .nectarTrail:       return "Nectar Trail"
        case .spotTheDifference: return "Spot the Difference"
        case .queensPattern:     return "Queen's Pattern"
        }
    }

    /// The visual-attention skill the game trains.
    var skill: String {
        switch self {
        case .findTheTarget:     return "Object Discrimination"
        case .beeSpotter:        return "Visual Search"
        case .matchTheShape:     return "Shape Recognition"
        case .nectarTrail:       return "Path Tracing"
        case .spotTheDifference: return "Visual Comparison"
        case .queensPattern:     return "Pattern Memory"
        }
    }

    /// One line on the Game Selection card.
    var cardDescription: String {
        switch self {
        case .findTheTarget:     return "Find the matching object!"
        case .beeSpotter:        return "Spot the hidden bees!"
        case .matchTheShape:     return "Find the shape that matches!"
        case .nectarTrail:       return "Help FocusBee reach the flower!"
        case .spotTheDifference: return "Find what's different!"
        case .queensPattern:     return "Remember the colour pattern!"
        }
    }

    /// What the mascot says on the Game Instruction screen.
    var instructionText: String {
        switch self {
        case .findTheTarget:     return "Look carefully! Can you find the matching object?"
        case .beeSpotter:        return "Spot all the hidden bees in the garden!"
        case .matchTheShape:     return "Find the shape that matches the example!"
        case .nectarTrail:       return "Follow the correct path and help FocusBee reach the flower!"
        case .spotTheDifference: return "Look at the two pictures. What's different?"
        case .queensPattern:     return "Remember the honeycomb colours, then repeat them in order!"
        }
    }

    /// Mascot pose on the Game Instruction screen. `nil` = the example
    /// picture is shown on its own (Match the Shape, as in the blueprint).
    /// Bee-Spotter and Nectar Trail use stand-in poses until Belle's
    /// binoculars and flower-path poses are ready.
    var instructionPose: MascotPose? {
        switch self {
        case .findTheTarget:     return .magnifier
        case .beeSpotter:        return .peekGrass      // stand-in for binoculars bee
        case .matchTheShape:     return nil
        case .nectarTrail:       return .singing        // stand-in for flower-path bee
        case .spotTheDifference: return .surprised
        case .queensPattern:     return .crown
        }
    }

    /// Small example picture under the mascot on the Instruction screen.
    var exampleArt: [Art] {
        switch self {
        case .findTheTarget:     return [.shapeStar, .shapeHeart, .shapeStar]
        case .beeSpotter:        return [.bushDaisy, .bushPinkFlowers]
        case .matchTheShape:     return [.shapeTriangle, .shapeCircle, .shapeSquare]
        case .nectarTrail:       return [.hexGold, .hexGold, .hexGold, .flowerPink]
        case .spotTheDifference: return [.flowerPinkStem, .flowerDaisyStem]
        case .queensPattern:     return [.hexPink, .hexBlue, .hexGreen]
        }
    }

    /// Icon on the Game Selection card (stand-ins where Belle's icon art is pending).
    var cardIcon: Image {
        switch self {
        case .findTheTarget:     return MascotPose.magnifier.image
        case .beeSpotter:        return MascotPose.peekGrass.image
        case .matchTheShape:     return Art.shapeTriangle.image
        case .nectarTrail:       return Art.honeycombCluster.image
        case .spotTheDifference: return MascotPose.surprised.image
        case .queensPattern:     return MascotPose.crown.image
        }
    }

    /// Ribbon title on the Result screen (2–3 stars), as in the blueprint.
    var resultTitle: String {
        switch self {
        case .findTheTarget:     return "Great Job!"
        case .beeSpotter:        return "Amazing!"
        case .matchTheShape:     return "Great Job!"
        case .nectarTrail:       return "Nice Work!"
        case .spotTheDifference: return "Well Done!"
        case .queensPattern:     return "Pattern Master!"
        }
    }

    /// Rounds per game (approved plan, Q9).
    var totalRounds: Int {
        switch self {
        case .findTheTarget, .matchTheShape, .nectarTrail: return 10
        case .beeSpotter, .spotTheDifference, .queensPattern: return 5
        }
    }

    /// The games in one mode, in blueprint order.
    static func games(for difficulty: Difficulty) -> [GameID] {
        allCases.filter { $0.difficulty == difficulty }
    }

    /// The game after this one ("Next Game"), or nil after the last game.
    var next: GameID? {
        let all = Self.allCases
        guard let i = all.firstIndex(of: self), i + 1 < all.count else { return nil }
        return all[i + 1]
    }
}
