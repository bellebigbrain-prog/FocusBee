import Foundation

/// Every screen that can be pushed onto the navigation stack.
/// The Start screen (01) is the root, so it has no route.
enum Route: Hashable {
    /// 02 How to Play. `firstRun` = shown after PLAY on first launch
    /// (LET'S GO! continues to Select Mode). Otherwise it was opened from a
    /// menu and LET'S GO! simply goes back.
    case howToPlay(firstRun: Bool)
    /// 03 Select Mode
    case selectMode
    /// 04 Game Selection for one difficulty
    case gameSelection(Difficulty)
    /// 05 Game Instruction for one game
    case instruction(GameID)
    /// 06 Gameplay for one game
    case gameplay(GameID)
    /// 08 Your Journey
    case journey
    /// S4 Level Completion for a mode that was just finished
    case levelComplete(Difficulty)
    /// S5 Progress Map (Your Journey opened from Settings)
    case progressMap
    /// S6 Settings
    case settings
    /// About FocusBee
    case about
}
