import UIKit

/// Gentle vibrations (iPhone only; iPads ignore them) and the matching
/// sound effect (if Sound Effects is on in Settings).
enum Haptics {
    static func correct() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        AudioManager.shared.play(.correct)
    }

    /// A soft tap rather than an "error" buzz, so a miss never feels like a telling-off.
    static func tryAgain() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        AudioManager.shared.play(.tryAgain)
    }

    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        AudioManager.shared.play(.tap)
    }
}
