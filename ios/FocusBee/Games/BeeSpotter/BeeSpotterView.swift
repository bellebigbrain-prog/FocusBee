import SwiftUI

/// 06 Gameplay – Bee-Spotter. A garden scene with 5 bees peeking out
/// from behind the scenery. Counter shows bees found (0/5 … 5/5).
struct BeeSpotterView: View {
    @State private var model = BeeSpotterModel()

    var body: some View {
        GameScaffold(session: model.session,
                     onFeedbackDismissed: { model.feedbackDismissed() },
                     onRestart: { model.restart() },
                     counterCurrent: model.foundCount) {
            VStack(spacing: FBSpace.m) {
                PromptPill(text: model.prompt)
                    .accessibilityAddTraits(.isHeader)

                GardenSceneView(model: model)
                    .aspectRatio(GardenScene.aspectRatio, contentMode: .fit)
                    .padding(.horizontal, FBSpace.m)
            }
        }
    }
}

/// Draws a garden scene layer by layer, with the bees tucked between layers.
struct GardenSceneView: View {
    let model: BeeSpotterModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let layers = 0...4

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let scene = model.scene

            ZStack(alignment: .topLeading) {
                // Sky and meadow
                FBColor.paleBlue
                Ellipse()
                    .fill(FBColor.meadowTint)
                    .frame(width: w * 1.6, height: h * 1.65)
                    .position(x: w / 2, y: scene.horizon * h + h * 0.775)

                // Any tap that doesn't land on a bee is a miss.
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { model.tapMiss() }
                    .accessibilityHidden(true)

                ForEach(layers, id: \.self) { layer in
                    ForEach(propIndices(scene, layer: layer), id: \.self) { index in
                        propView(scene.props[index], w: w, h: h)
                    }
                    ForEach(model.bees.filter { $0.spot.layer == layer && !model.isFound($0) }) { bee in
                        hiddenBee(bee, w: w, h: h)
                    }
                }

                // Found bees pop out in front of everything, with a gold ring.
                ForEach(model.bees.filter { model.isFound($0) }) { bee in
                    foundBee(bee, w: w, h: h)
                        .transition(reduceMotion ? .opacity : .scale(scale: 0.4).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.6), value: model.found)
        }
        .clipShape(RoundedRectangle(cornerRadius: FBRadius.tile, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: FBRadius.tile, style: .continuous)
            .strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(model.scene.name) garden")
    }

    // MARK: Pieces

    private func propIndices(_ scene: GardenScene, layer: Int) -> [Int] {
        scene.props.indices.filter { scene.props[$0].layer == layer }
    }

    private func propView(_ prop: SceneProp, w: CGFloat, h: CGFloat) -> some View {
        prop.art.image
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .scaleEffect(x: prop.flipped ? -1 : 1, y: 1)
            .frame(width: prop.width * w)
            .position(x: prop.x * w, y: prop.y * h)
            .allowsHitTesting(false)          // taps fall through to bees hiding behind
            .accessibilityHidden(true)
    }

    private func hiddenBee(_ bee: HiddenBee, w: CGFloat, h: CGFloat) -> some View {
        Button {
            model.tapBee(bee)
        } label: {
            bee.face.image
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: bee.spot.size * w)
                .rotationEffect(.degrees(bee.spot.tilt))
                .frame(minWidth: 48, minHeight: 48)   // comfortable touch area
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .position(x: bee.spot.x * w, y: bee.spot.y * h)
        .accessibilityLabel("Hidden bee")
    }

    private func foundBee(_ bee: HiddenBee, w: CGFloat, h: CGFloat) -> some View {
        let size = bee.spot.size * w
        return ZStack {
            Circle()
                .fill(FBColor.honeyGold.opacity(0.55))
                .overlay(Circle().strokeBorder(FBColor.amber, lineWidth: 3))
                .frame(width: size * 1.7, height: size * 1.7)
            bee.face.image
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size * 1.15)
        }
        .overlay(alignment: .topTrailing) {
            Image(systemName: "checkmark")
                .font(.system(size: max(10, size * 0.28), weight: .black, design: .rounded))
                .foregroundStyle(FBColor.white)
                .padding(4)
                .background(Circle().fill(FBColor.meadowGreen))
                .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 1.5))
        }
        .position(x: bee.spot.x * w, y: bee.spot.y * h)
        .allowsHitTesting(false)
        .accessibilityLabel("Bee found")
    }
}

#Preview {
    NavigationStack { BeeSpotterView() }
        .environment(Router())
        .environment(ProgressStore())
}
