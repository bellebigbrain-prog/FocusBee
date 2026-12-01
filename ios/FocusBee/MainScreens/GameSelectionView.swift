import SwiftUI

/// 04 Game Selection – the two games of one mode.
struct GameSelectionView: View {
    let difficulty: Difficulty

    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress

    var body: some View {
        FBScreen {
            ScrollView {
                VStack(spacing: FBSpace.l) {
                    ScreenHeader(icon: .back) { router.pop() }

                    // Ribbon title with a flower on each side, as in the blueprint.
                    HStack(alignment: .bottom, spacing: FBSpace.xs) {
                        ArtImage(.flowerPink, width: 40)
                        RibbonBanner(text: difficulty.adventureTitle, style: .yellow, width: 270)
                        ArtImage(.daisy, width: 40)
                    }
                    .padding(.top, -FBSpace.l)

                    VStack(spacing: FBSpace.m) {
                        ForEach(GameID.games(for: difficulty)) { game in
                            GameCard(title: game.title,
                                     description: game.cardDescription,
                                     icon: game.cardIcon,
                                     bestStars: progress.record(for: game)?.bestStars) {
                                router.push(.instruction(game))
                            }
                        }
                    }
                    .padding(.horizontal, FBSpace.l)
                    .padding(.bottom, 110)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

#Preview {
    NavigationStack { GameSelectionView(difficulty: .easy) }
        .environment(Router())
        .environment(ProgressStore())
}
