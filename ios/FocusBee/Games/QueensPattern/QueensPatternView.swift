import SwiftUI

/// 06 Gameplay – Queen's Pattern.
/// "Watch the pattern!" card, "Repeat the pattern!" slots, colour palette.
struct QueensPatternView: View {
    @State private var model = QueensPatternModel()

    var body: some View {
        GameScaffold(session: model.session,
                     onFeedbackDismissed: { model.feedbackDismissed() },
                     onRestart: { model.restart() }) {
            GeometryReader { geo in
                let tile = min(64, (geo.size.width - FBSpace.m * 2 - FBSpace.xs * 4) / 5)
                let swatch = min(64, (geo.size.width - FBSpace.xs * 5) / 6)

                VStack(spacing: FBSpace.m) {
                    watchCard(tile: tile)
                    repeatCard(tile: tile)
                    palette(size: swatch)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, FBSpace.m)
        }
        .task(id: model.playToken) {
            await model.playPattern()
        }
    }

    // MARK: Watch

    private func watchCard(tile: CGFloat) -> some View {
        VStack(spacing: FBSpace.s) {
            Text(model.phase == .watching ? "Watch the pattern!" : "Remember it?")
                .font(FBFont.prompt)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: FBSpace.xs) {
                ForEach(Array(model.sequence.enumerated()), id: \.offset) { pair in
                    let showing = (model.phase == .watching && pair.offset < model.revealed)
                        || model.phase == .checking
                    ZStack {
                        ArtImage(showing ? pair.element.art : Art.hexCream, width: tile, height: tile)
                            .opacity(showing ? 1 : 0.55)
                        if !showing && model.phase != .watching {
                            Text("?")
                                .font(FBFont.display(size: tile * 0.4))
                                .foregroundStyle(FBColor.brown.opacity(0.6))
                        }
                    }
                    .scaleEffect(showing ? 1 : 0.9)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showing)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(watchAccessibilityText)
        }
        .foregroundStyle(FBColor.brown)
        .frame(maxWidth: .infinity)
        .padding(FBSpace.m)
        .focusCard(fill: FBColor.white, radius: FBRadius.tile)
    }

    private var watchAccessibilityText: String {
        switch model.phase {
        case .watching:
            let shown = model.sequence.prefix(model.revealed).map(\.rawValue)
            return shown.isEmpty ? "Get ready" : "Pattern: " + shown.joined(separator: ", ")
        case .repeating: return "Pattern hidden"
        case .checking:  return "Pattern: " + model.sequence.map(\.rawValue).joined(separator: ", ")
        }
    }

    // MARK: Repeat

    private func repeatCard(tile: CGFloat) -> some View {
        VStack(spacing: FBSpace.s) {
            HStack {
                Text("Repeat the pattern!")
                    .font(FBFont.prompt)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    model.undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundStyle(FBColor.brown)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(FBColor.honeyGold))
                        .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 2))
                }
                .buttonStyle(PressDownStyle())
                .disabled(model.answer.isEmpty || model.phase != .repeating)
                .opacity(model.answer.isEmpty || model.phase != .repeating ? 0.4 : 1)
                .accessibilityLabel("Undo last colour")
            }

            HStack(spacing: FBSpace.xs) {
                ForEach(0..<model.sequence.count, id: \.self) { index in
                    slot(index, tile: tile)
                }
            }
        }
        .foregroundStyle(FBColor.brown)
        .frame(maxWidth: .infinity)
        .padding(FBSpace.m)
        .focusCard(fill: FBColor.white, radius: FBRadius.tile)
        .opacity(model.phase == .watching ? 0.5 : 1)
    }

    private func slot(_ index: Int, tile: CGFloat) -> some View {
        let filled: HoneyColour? = index < model.answer.count ? model.answer[index] : nil
        let result: Bool? = model.slotResults.map { index < $0.count ? $0[index] : false }

        return ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                .foregroundStyle(FBColor.brown.opacity(0.45))
                .frame(width: tile, height: tile)
                .opacity(filled == nil ? 1 : 0)

            if let filled {
                ArtImage(filled.art, width: tile, height: tile)
                    .transition(.scale.combined(with: .opacity))
            }

            if let result {
                Image(systemName: result ? "checkmark" : "xmark")
                    .font(.system(size: tile * 0.26, weight: .black, design: .rounded))
                    .foregroundStyle(FBColor.white)
                    .padding(5)
                    .background(Circle().fill(result ? FBColor.meadowGreen : FBColor.pinkEdge))
                    .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 1.5))
                    .offset(x: tile * 0.3, y: -tile * 0.3)
            }
        }
        .frame(width: tile, height: tile)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: model.answer.count)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Slot \(index + 1): \(filled?.rawValue ?? "empty")")
    }

    // MARK: Palette

    private func palette(size: CGFloat) -> some View {
        HStack(spacing: FBSpace.xs) {
            ForEach(HoneyColour.allCases) { colour in
                Button {
                    model.choose(colour)
                } label: {
                    ArtImage(colour.art, width: size, height: size)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(PressDownStyle())
                .disabled(!model.canChoose)
                .accessibilityLabel(colour.rawValue)
            }
        }
        .opacity(model.canChoose ? 1 : 0.45)
        .animation(.easeInOut(duration: 0.2), value: model.canChoose)
    }
}

#Preview {
    NavigationStack { QueensPatternView() }
        .environment(Router())
        .environment(ProgressStore())
}
