import SwiftUI

/// 06 Gameplay – Find the Target.
/// A prompt ("Find the yellow star!") over a 3 × 2 board of objects.
struct FindTheTargetView: View {
    @State private var model = FindTheTargetModel()

    var body: some View {
        GameScaffold(session: model.session,
                     onFeedbackDismissed: { model.feedbackDismissed() },
                     onRestart: { model.restart() }) {
            VStack(spacing: FBSpace.l) {
                PromptPill(text: model.prompt)
                    .id("prompt-\(model.session.roundIndex)")
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityAddTraits(.isHeader)

                board
                    .id("board-\(model.session.roundIndex)")
                    .transition(.opacity)
            }
            .animation(.easeInOut(duration: 0.25), value: model.session.roundIndex)
        }
    }

    private var board: some View {
        GeometryReader { geo in
            let spacing = FBSpace.m
            let side = max(60, min((geo.size.width - spacing * 2) / 3,
                                   (geo.size.height - spacing) / 2,
                                   170))
            let columns = Array(repeating: GridItem(.fixed(side), spacing: spacing), count: 3)

            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(model.current.choices) { item in
                    AnswerTile(feedback: model.tileFeedback[item.id] ?? .none,
                               size: side,
                               action: { model.tap(item) }) {
                        ArtImage(item.art)
                    }
                    .accessibilityLabel(item.name)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .padding(.horizontal, FBSpace.m)
    }
}

#Preview {
    NavigationStack { FindTheTargetView() }
        .environment(Router())
        .environment(ProgressStore())
}
