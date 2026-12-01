import SwiftUI

/// The frame every mini-game sits in (blueprint 06 Gameplay):
/// pause button, game title, round counter, progress bar, the game's own
/// play area, and the points/timer bar. It also shows the Correct /
/// Try Again overlays, the Pause Menu, Exit Confirmation and finally the
/// Result screen, and saves the result.
struct GameScaffold<Content: View>: View {
    let session: GameSession
    let onFeedbackDismissed: () -> Void
    let onRestart: () -> Void
    /// Number shown in the top-right counter. Defaults to the round number
    /// ("3/10"); Bee-Spotter passes bees found ("2/5").
    var counterCurrent: Int? = nil
    @ViewBuilder var content: () -> Content

    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress
    @Environment(\.scenePhase) private var scenePhase

    @State private var outcome: RecordOutcome? = nil

    var body: some View {
        ZStack {
            if let result = session.result {
                ResultView(result: result, outcome: outcome) {
                    outcome = nil
                    onRestart()
                }
                .transition(.opacity)
            } else {
                gameplay
            }
        }
        .animation(.easeInOut(duration: 0.3), value: session.isFinished)
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: session.isFinished) { _, finished in
            if finished, let result = session.result {
                outcome = progress.record(result)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Leaving the app pauses the game, so the timer is fair.
            if phase != .active { session.pause() }
        }
    }

    // MARK: Gameplay screen

    private var gameplay: some View {
        ZStack {
            FBScreen(showsFooter: false) {
                VStack(spacing: FBSpace.m) {
                    header
                    HoneyProgressBar(progress: session.progress)
                        .padding(.horizontal, FBSpace.l)

                    content()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        ScoreTimerBar(points: session.points,
                                      seconds: session.elapsedSeconds(at: context.date))
                    }
                    .padding(.horizontal, FBSpace.m)
                    .padding(.bottom, FBSpace.s)
                }
            }

            if let kind = session.feedback {
                FeedbackOverlay(kind: kind, onDismiss: onFeedbackDismissed)
                    .transition(.opacity)
                    .zIndex(1)
            }

            if session.isPaused && !session.isConfirmingExit {
                PauseMenuView(
                    onResume: { session.resume() },
                    onRestart: { onRestart() },
                    onHowToPlay: { router.push(.howToPlay(firstRun: false)) },
                    onExit: { session.isConfirmingExit = true }
                )
                .transition(.opacity)
                .zIndex(2)
            }

            if session.isConfirmingExit {
                ExitConfirmationView(
                    onNo: { session.isConfirmingExit = false },
                    onYes: { router.pop(to: .gameSelection(session.game.difficulty)) }
                )
                .transition(.opacity)
                .zIndex(3)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: session.feedback)
        .animation(.easeInOut(duration: 0.2), value: session.isPaused)
        .animation(.easeInOut(duration: 0.2), value: session.isConfirmingExit)
    }

    private var header: some View {
        HStack(spacing: FBSpace.s) {
            CircleIconButton(icon: .pause) { session.pause() }
                .disabled(!session.canInteract)

            Text(session.game.title)
                .font(FBFont.heading)
                .foregroundStyle(FBColor.brown)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)

            RoundCounter(current: counterCurrent ?? session.displayRound, total: session.totalRounds)
        }
        .padding(.horizontal, FBSpace.s)
        .padding(.top, FBSpace.xs)
    }
}
