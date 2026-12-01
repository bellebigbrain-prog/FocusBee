import SwiftUI
import Observation

/// Owns the navigation path. Screens never push views directly; they ask
/// the router, so every jump in the app is defined in one place.
@Observable
final class Router {

    var path: [Route] = []

    func push(_ route: Route) {
        path.append(route)
    }

    /// One step back (the round back buttons).
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    /// Back to the Start screen (the home button).
    func popToRoot() {
        path.removeAll()
    }

    /// Back to an earlier screen if it's in the path, e.g. from Exit to
    /// Game Selection. If it isn't, the route is pushed instead.
    func pop(to route: Route) {
        if let index = path.lastIndex(of: route) {
            path.removeSubrange((index + 1)...)
        } else {
            path.append(route)
        }
    }

    /// Replaces the whole path, e.g. after first-run How to Play so that
    /// Back on Select Mode returns to Start, not to How to Play.
    func replace(with routes: [Route]) {
        path = routes
    }

    // MARK: Jumps used after a game ends

    /// Goes to a game's Instruction screen with a clean back path:
    /// Start → Select Mode → Game Selection → Instruction.
    func showInstruction(for game: GameID) {
        path = [.selectMode, .gameSelection(game.difficulty), .instruction(game)]
    }

    /// Level Completion, with Back/Continue leading on to Your Journey.
    func showLevelComplete(_ difficulty: Difficulty) {
        path = [.selectMode, .levelComplete(difficulty)]
    }

    func showJourney() {
        path = [.selectMode, .journey]
    }
}
