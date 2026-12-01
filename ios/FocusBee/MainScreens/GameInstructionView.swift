import SwiftUI

/// 05 Game Instruction – one shared layout filled in by each game:
/// ribbon title, mascot with speech bubble, example picture, START.
struct GameInstructionView: View {
    let game: GameID

    @Environment(Router.self) private var router
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        FBScreen {
            ScrollView {
                VStack(spacing: FBSpace.l) {
                    ScreenHeader(icon: .back) { router.pop() }

                    RibbonBanner(text: game.title, style: .yellow, width: 290)
                        .padding(.top, -FBSpace.l)

                    if let pose = game.instructionPose {
                        HStack(alignment: .top, spacing: 0) {
                            MascotView(pose: pose, size: sizeClass == .regular ? 220 : 160, bobbing: true)
                            SpeechBubble(text: game.instructionText, tail: .left)
                                .padding(.top, FBSpace.s)
                        }
                        .padding(.horizontal, FBSpace.m)
                    } else {
                        SpeechBubble(text: game.instructionText, tail: .bottom)
                            .padding(.horizontal, FBSpace.xl)
                    }

                    example
                        .padding(.horizontal, FBSpace.l)

                    Text("Skill: \(game.skill)")
                        .font(FBFont.caption)
                        .foregroundStyle(FBColor.brown.opacity(0.7))

                    Button("START") { router.push(.gameplay(game)) }
                        .buttonStyle(.honey(.primary))
                        .frame(width: 200)
                        .accessibilityHint("Starts \(game.title)")
                        .padding(.bottom, 110)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// The small picture of what the game looks like.
    private var example: some View {
        let art = game.exampleArt
        let big = game.instructionPose == nil      // no mascot → larger shapes
        return HStack(spacing: FBSpace.m) {
            ForEach(Array(art.enumerated()), id: \.offset) { pair in
                ArtImage(pair.element, width: big ? 72 : 52, height: big ? 72 : 52)
            }
        }
        .padding(.vertical, FBSpace.m)
        .frame(maxWidth: .infinity)
        .focusCard(fill: FBColor.white, radius: FBRadius.tile)
        .accessibilityHidden(true)
    }
}

#Preview {
    NavigationStack { GameInstructionView(game: .findTheTarget) }
        .environment(Router())
}
