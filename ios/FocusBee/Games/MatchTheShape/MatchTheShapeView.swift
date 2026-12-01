import SwiftUI

/// 06 Gameplay – Match the Shape.
/// The example shape in a card on top, three options underneath.
struct MatchTheShapeView: View {
    @State private var model = MatchTheShapeModel()
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isWide: Bool { sizeClass == .regular }

    var body: some View {
        GameScaffold(session: model.session,
                     onFeedbackDismissed: { model.feedbackDismissed() },
                     onRestart: { model.restart() }) {
            VStack(spacing: FBSpace.l) {
                PromptPill(text: "Find the same shape and colour!")

                example
                    .id("example-\(model.session.roundIndex)")
                    .transition(.scale.combined(with: .opacity))

                Image(systemName: "arrow.down")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(FBColor.amber)
                    .accessibilityHidden(true)

                options
                    .id("options-\(model.session.roundIndex)")
                    .transition(.opacity)
            }
            .animation(.easeInOut(duration: 0.25), value: model.session.roundIndex)
            .padding(.horizontal, FBSpace.m)
        }
    }

    private var example: some View {
        let side: CGFloat = isWide ? 200 : 140
        return Image(model.current.example.assetName)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .padding(side * 0.16)
            .frame(width: side, height: side)
            .focusCard(fill: FBColor.paleBlue, edge: FBColor.skyBlueEdge, radius: FBRadius.card)
            .accessibilityElement()
            .accessibilityLabel("Example: \(model.current.example.name)")
            .accessibilityAddTraits(.isHeader)
    }

    private var options: some View {
        let side: CGFloat = isWide ? 160 : 100
        return HStack(spacing: FBSpace.m) {
            ForEach(model.current.options) { option in
                AnswerTile(feedback: model.tileFeedback[option.id] ?? .none,
                           size: side,
                           action: { model.tap(option) }) {
                    Image(option.assetName)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                }
                .accessibilityLabel(option.name)
            }
        }
    }
}

#Preview {
    NavigationStack { MatchTheShapeView() }
        .environment(Router())
        .environment(ProgressStore())
}
