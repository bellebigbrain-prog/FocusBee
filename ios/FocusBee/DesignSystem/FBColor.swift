import SwiftUI

/// The official FocusBee colour palette.
///
/// Every colour used in the app comes from here. The first ten are Belle's
/// official palette. The two greens are sampled directly from Belle's own
/// artwork (the green ribbon and leaves) because the blueprint uses green
/// for the Medium mode, the "Correct!" state and the Settings toggles.
enum FBColor {

    // MARK: Official palette
    static let cream        = Color(hex: 0xFFFAD6)   // Warm Cream – screen background
    static let honeyGold    = Color(hex: 0xF8DC75)   // Honey Gold – primary buttons
    static let amber        = Color(hex: 0xF3AD3B)   // Warm Amber – button edge, progress
    static let goldShade    = Color(hex: 0xEBB946)   // Golden Shading – pressed / borders on gold
    static let skyBlue      = Color(hex: 0xCBEBFF)   // Pastel Sky Blue – Easy mode
    static let paleBlue     = Color(hex: 0xD9F0FF)   // Pastel Blue – info panels
    static let pink         = Color(hex: 0xF4C2C2)   // Pastel Pink – Hard mode, Try Again
    static let brown        = Color(hex: 0x4A2E10)   // Deep Dark Brown – text, outlines, icons
    static let white        = Color(hex: 0xFFFFFF)
    static let lockedGrey   = Color(hex: 0xE8E2C8)   // Locked Cream-Grey

    // MARK: Sampled from Belle's artwork
    static let meadowGreen  = Color(hex: 0x91D224)   // green ribbon / leaves
    static let meadowTint   = Color(hex: 0xDDF0B5)   // light version for the Medium card

    // MARK: Darker "edge" tones for the sticker-style 3D bottom edge
    static let skyBlueEdge  = Color(hex: 0x9CCBEA)
    static let meadowEdge   = Color(hex: 0xA9CF6A)
    static let pinkEdge     = Color(hex: 0xDE9C9C)
    static let creamEdge    = Color(hex: 0xEFE3A8)
    static let greyEdge     = Color(hex: 0xCFC7A6)
}

extension Color {
    /// Creates a colour from a 0xRRGGBB value.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}
