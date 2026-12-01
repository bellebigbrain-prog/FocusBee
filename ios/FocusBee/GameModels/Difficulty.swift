import SwiftUI

/// The three FocusBee modes, unlocked in order: Easy → Medium → Hard.
enum Difficulty: String, CaseIterable, Identifiable, Codable {
    case easy, medium, hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy:   return "Easy"
        case .medium: return "Medium"
        case .hard:   return "Hard"
        }
    }

    /// Ribbon title on the Game Selection screen.
    var adventureTitle: String { "\(title) Adventures" }

    /// Card colour on Select Mode (blue / green / pink, as in the blueprint).
    var tint: Color {
        switch self {
        case .easy:   return FBColor.skyBlue
        case .medium: return FBColor.meadowTint
        case .hard:   return FBColor.pink
        }
    }

    var edge: Color {
        switch self {
        case .easy:   return FBColor.skyBlueEdge
        case .medium: return FBColor.meadowEdge
        case .hard:   return FBColor.pinkEdge
        }
    }

    /// Icon from Belle's asset sheet: daisy, leaf, crown.
    var icon: Art {
        switch self {
        case .easy:   return .daisy
        case .medium: return .leafLight
        case .hard:   return .crown
        }
    }
}
