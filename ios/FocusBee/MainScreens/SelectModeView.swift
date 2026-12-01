import SwiftUI

/// 03 Select Mode – Easy, Medium, Hard. Locked modes wiggle when tapped.
struct SelectModeView: View {
    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress

    var body: some View {
        FBScreen {
            ScrollView {
                VStack(spacing: FBSpace.m) {
                    ScreenHeader(title: "Select Mode", icon: .back) { router.pop() }

                    // Mascot peeking over the garden, as in the blueprint.
                    ZStack(alignment: .bottom) {
                        HStack(alignment: .bottom) {
                            ArtImage(.bushDaisy, height: 70)
                            Spacer()
                            ArtImage(.bushWhiteFlowers, height: 70)
                        }
                        MascotView(pose: .laughing, size: 170, bobbing: true)
                            .padding(.bottom, 6)
                    }
                    .padding(.horizontal, FBSpace.m)

                    VStack(spacing: FBSpace.m) {
                        ForEach(Difficulty.allCases) { difficulty in
                            ModeCard(difficulty: difficulty,
                                     isLocked: !progress.isUnlocked(difficulty)) {
                                router.push(.gameSelection(difficulty))
                            }
                        }
                    }
                    .padding(.horizontal, FBSpace.l)

                    Text(hint)
                        .font(FBFont.caption)
                        .foregroundStyle(FBColor.brown.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, FBSpace.l)
                        .padding(.bottom, 110)   // room above the garden footer
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// A short line telling the child what unlocks the next mode.
    private var hint: String {
        switch progress.currentMode {
        case .easy:   return "Finish both Easy games to unlock Medium!"
        case .medium: return "Finish both Medium games to unlock Hard!"
        case .hard:
            return progress.isCompleted(.hard) ? "You beat all 6 games! Amazing!" : "You can play every mode now!"
        }
    }
}

#Preview {
    NavigationStack { SelectModeView() }
        .environment(Router())
        .environment(ProgressStore())
}
