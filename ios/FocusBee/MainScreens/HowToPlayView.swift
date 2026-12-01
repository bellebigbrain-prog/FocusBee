import SwiftUI

/// 02 How to Play – built to Belle's existing design:
/// title, mascot with a speech bubble, three instruction cards, LET'S GO!
struct HowToPlayView: View {
    /// True when opened from PLAY on first launch.
    let firstRun: Bool

    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress

    private struct Tip: Identifiable {
        let id: Int
        let title: String
        let detail: String
        let fill: Color
        let edge: Color
    }

    private static let tips: [Tip] = [
        Tip(id: 1, title: "Look Closely!", detail: "Pay attention to every detail.",
            fill: FBColor.skyBlue, edge: FBColor.skyBlueEdge),
        Tip(id: 2, title: "Spot & Match!", detail: "Tap the right bee, shape or path.",
            fill: FBColor.honeyGold, edge: FBColor.amber),
        Tip(id: 3, title: "Beat All 6 Games!", detail: "Unlock every challenge in the hive.",
            fill: FBColor.pink, edge: FBColor.pinkEdge),
    ]

    var body: some View {
        FBScreen(showsFooter: false) {
            ScrollView {
                VStack(spacing: FBSpace.l) {
                    Text("How to Play")
                        .font(FBFont.title)
                        .foregroundStyle(FBColor.brown)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, FBSpace.xl)

                    HStack(alignment: .center, spacing: 0) {
                        SpeechBubble(text: "Ready to train your eyes? Here's how!", tail: .right)
                        MascotView(pose: .laughing, size: 96)
                    }

                    VStack(spacing: FBSpace.m) {
                        ForEach(Self.tips) { tip in
                            VStack(spacing: FBSpace.xxs) {
                                Text(tip.title)
                                    .font(FBFont.heading)
                                Text(tip.detail)
                                    .font(FBFont.body)
                                    .multilineTextAlignment(.center)
                            }
                            .foregroundStyle(FBColor.brown)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, FBSpace.m)
                            .padding(.horizontal, FBSpace.m)
                            .focusCard(fill: tip.fill, edge: tip.edge, radius: FBRadius.tile)
                            .accessibilityElement(children: .combine)
                        }
                    }

                    Button("LET'S GO!", action: letsGo)
                        .buttonStyle(.honey(.primary))
                        .frame(width: 220)
                        .padding(.top, FBSpace.xs)
                        .padding(.bottom, FBSpace.xl)
                }
                .padding(.horizontal, FBSpace.l)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func letsGo() {
        progress.markHowToPlaySeen()
        if firstRun {
            // Back on Select Mode should return to Start, not to this screen.
            router.replace(with: [.selectMode])
        } else {
            router.pop()
        }
    }
}

#Preview {
    NavigationStack { HowToPlayView(firstRun: true) }
        .environment(Router())
        .environment(ProgressStore())
}
