import SwiftUI
import UIKit

/// 07 Result – shared by all six games.
/// Ribbon title, mascot chosen by stars, 1–3 stars, the three stats from
/// the blueprint, and Replay / Next Game.
struct ResultView: View {
    let result: GameResult
    /// What saving changed; nil for a moment while it's being saved.
    let outcome: RecordOutcome?
    let onReplay: () -> Void

    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var stars: Int { result.stars }

    private var title: String {
        stars >= 2 ? result.game.resultTitle : "Good Try!"
    }

    private var pose: MascotPose {
        switch stars {
        case 3:  return .starEyes
        case 2:  return .holdingStar
        default: return .shy
        }
    }

    private var encouragement: String {
        switch stars {
        case 3:  return "Super focus! You're a star!"
        case 2:  return "Great looking! Can you get 3 stars?"
        default: return "Keep practising. You'll get even better!"
        }
    }

    var body: some View {
        FBScreen {
            ScrollView {
                VStack(spacing: FBSpace.m) {
                    RibbonBanner(text: title, style: .yellow, width: 300)
                        .padding(.top, FBSpace.xl)

                    ZStack {
                        ArtImage(.burst, width: sizeClass == .regular ? 280 : 220)
                            .offset(y: -24)
                        MascotView(pose: pose, size: sizeClass == .regular ? 220 : 170, bobbing: true)
                    }

                    StarRating(stars: stars, size: 52, animated: true)

                    Text(encouragement)
                        .font(FBFont.bodyLarge)
                        .foregroundStyle(FBColor.brown)
                        .multilineTextAlignment(.center)

                    stats
                        .padding(.horizontal, FBSpace.l)

                    HStack(spacing: FBSpace.m) {
                        Button("Replay", action: onReplay)
                            .buttonStyle(.honey(.secondary, fullWidth: true))
                        Button(nextLabel, action: goNext)
                            .buttonStyle(.honey(.primary, fullWidth: true))
                            .disabled(outcome == nil)
                    }
                    .padding(.horizontal, FBSpace.l)
                    .padding(.bottom, 110)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear {
            AudioManager.shared.play(.win)
            UIAccessibility.post(notification: .announcement,
                                 argument: "\(title) \(stars) stars. \(result.correct) out of \(result.total) correct.")
        }
    }

    // MARK: Stats panel

    private var stats: some View {
        VStack(spacing: 0) {
            StatRow(icon: Image(systemName: "scope"), label: "Correct Answers",
                    value: "\(result.correct)/\(result.total)", shaded: false)
            StatRow(icon: Image(systemName: "timer"), label: "Time Taken",
                    value: ScoreTimerBar.format(result.seconds), shaded: true)
            StatRow(icon: Art.shapeStar.image, label: "Score",
                    value: "\(result.points) pts", shaded: false)
            if outcome?.isNewBest == true {
                Text("New best score!")
                    .font(FBFont.number)
                    .foregroundStyle(FBColor.brown)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, FBSpace.xs)
                    .background(FBColor.honeyGold)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: FBRadius.tile, style: .continuous))
        .focusCard(fill: FBColor.white, radius: FBRadius.tile)
    }

    // MARK: Next

    private var nextGame: GameID? { progress.nextGame(after: result.game) }

    private var celebrationDue: Difficulty? {
        if let mode = outcome?.newlyCompletedMode { return mode }
        return progress.needsCelebration(result.game.difficulty) ? result.game.difficulty : nil
    }

    private var nextLabel: String {
        if celebrationDue != nil { return "Next" }
        return nextGame == nil ? "Your Journey" : "Next Game"
    }

    private func goNext() {
        if let mode = celebrationDue {
            router.showLevelComplete(mode)
        } else if let game = nextGame {
            router.showInstruction(for: game)
        } else {
            router.showJourney()
        }
    }
}

/// One line of the stats panel: icon, label, value.
private struct StatRow: View {
    let icon: Image
    let label: String
    let value: String
    let shaded: Bool

    var body: some View {
        HStack(spacing: FBSpace.s) {
            icon
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(FBColor.amber)
                .accessibilityHidden(true)
            Text(label)
                .font(FBFont.body)
            Spacer()
            Text(value)
                .font(FBFont.number)
                .monospacedDigit()
        }
        .foregroundStyle(FBColor.brown)
        .padding(.horizontal, FBSpace.m)
        .frame(minHeight: 48)
        .background(shaded ? FBColor.cream : FBColor.white)
        .accessibilityElement(children: .combine)
    }
}
