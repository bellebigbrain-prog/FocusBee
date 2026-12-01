import SwiftUI

/// S4 Level Completion – celebrates a finished mode and shows what it
/// unlocked. Shown once per mode; Continue goes to Your Journey.
struct LevelCompletionView: View {
    let difficulty: Difficulty

    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress

    private var unlocked: Difficulty? {
        switch difficulty {
        case .easy:   return .medium
        case .medium: return .hard
        case .hard:   return nil
        }
    }

    var body: some View {
        FBScreen {
            ScrollView {
                VStack(spacing: FBSpace.l) {
                    RibbonBanner(text: "\(difficulty.title) Completed!", style: .yellow, width: 320)
                        .padding(.top, FBSpace.xxl)

                    ZStack {
                        ArtImage(.burst, width: 250)
                            .offset(y: -30)
                        MascotView(pose: .cheering, size: 200, bobbing: true)
                    }

                    VStack(spacing: FBSpace.xs) {
                        Text("You've finished \(difficulty.adventureTitle)!")
                            .font(FBFont.heading)
                            .multilineTextAlignment(.center)

                        if let unlocked {
                            HStack(spacing: FBSpace.xs) {
                                Image(systemName: "lock.open.fill")
                                    .foregroundStyle(FBColor.amber)
                                Text("\(unlocked.title) Mode is now unlocked!")
                                    .font(FBFont.bodyLarge)
                            }
                        } else {
                            Text("You beat all 6 games. You're a FocusBee champion!")
                                .font(FBFont.bodyLarge)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .foregroundStyle(FBColor.brown)
                    .padding(FBSpace.l)
                    .focusCard(fill: FBColor.white)
                    .padding(.horizontal, FBSpace.l)
                    .accessibilityElement(children: .combine)

                    Button("Continue") {
                        progress.markCelebrated(difficulty)
                        router.showJourney()
                    }
                    .buttonStyle(.honey(.primary))
                    .frame(width: 220)
                    .padding(.bottom, 110)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear { AudioManager.shared.play(.levelComplete) }
    }
}

#Preview {
    NavigationStack { LevelCompletionView(difficulty: .easy) }
        .environment(Router())
        .environment(ProgressStore())
}
