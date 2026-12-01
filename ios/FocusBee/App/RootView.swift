import SwiftUI

/// The navigation stack. Start (01) is the root; every other screen is
/// pushed by the router using a `Route`.
struct RootView: View {
    @Bindable var router: Router

    var body: some View {
        NavigationStack(path: $router.path) {
            StartView()
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
        .tint(FBColor.brown)
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .howToPlay(let firstRun):
            HowToPlayView(firstRun: firstRun)
        case .selectMode:
            SelectModeView()
        case .gameSelection(let difficulty):
            GameSelectionView(difficulty: difficulty)
        case .instruction(let game):
            GameInstructionView(game: game)
        case .gameplay(let game):
            gameplay(for: game)
        case .journey:
            YourJourneyView()
        case .levelComplete(let difficulty):
            LevelCompletionView(difficulty: difficulty)
        case .progressMap:
            YourJourneyView(isProgressMap: true)
        case .settings:
            SettingsView()
        case .about:
            AboutView()
        }
    }

    /// Each game's own gameplay screen.
    @ViewBuilder
    private func gameplay(for game: GameID) -> some View {
        switch game {
        case .findTheTarget:
            FindTheTargetView()
        case .beeSpotter:
            BeeSpotterView()
        case .matchTheShape:
            MatchTheShapeView()
        case .nectarTrail:
            NectarTrailView()
        case .spotTheDifference:
            SpotTheDifferenceView()
        case .queensPattern:
            QueensPatternView()
        }
    }
}
