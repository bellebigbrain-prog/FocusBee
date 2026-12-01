import SwiftUI

/// Spacing scale – everything sits on an 8 pt grid.
enum FBSpace {
    static let xxs: CGFloat = 4
    static let xs: CGFloat  = 8
    static let s: CGFloat   = 12
    static let m: CGFloat   = 16
    static let l: CGFloat   = 24
    static let xl: CGFloat  = 32
    static let xxl: CGFloat = 48
}

/// Corner radii.
enum FBRadius {
    static let card: CGFloat  = 24
    static let tile: CGFloat  = 20
    static let small: CGFloat = 14
}

/// Outline and "sticker edge" sizes that echo the outlined style of
/// Belle's illustrations. No blurred drop shadows anywhere.
enum FBStroke {
    static let outline: CGFloat = 2.5
    static let edge: CGFloat    = 4      // the solid bottom edge under buttons and cards
}

/// Sizes that keep the app comfortable for small hands.
enum FBSize {
    static let minTap: CGFloat        = 60    // minimum touch target
    static let iconButton: CGFloat    = 52
    static let buttonHeight: CGFloat  = 60
    /// Content never stretches wider than this on iPad; decorations fill the edges.
    static let contentMaxWidth: CGFloat = 620
}
