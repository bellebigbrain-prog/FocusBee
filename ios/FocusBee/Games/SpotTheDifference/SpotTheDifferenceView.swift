import SwiftUI

/// 06 Gameplay – Spot the Difference. Two pictures side by side; tap what's
/// different in either one.
struct SpotTheDifferenceView: View {
    @State private var model = SpotTheDifferenceModel()

    var body: some View {
        GameScaffold(session: model.session,
                     onFeedbackDismissed: { model.feedbackDismissed() },
                     onRestart: { model.restart() },
                     counterCurrent: model.foundCount) {
            VStack(spacing: FBSpace.m) {
                PromptPill(text: model.prompt)
                    .accessibilityAddTraits(.isHeader)

                HStack(spacing: FBSpace.s) {
                    DifferencePictureView(picture: model.picture,
                                          props: model.leftProps,
                                          markers: model.foundMarkers) { point, size in
                        model.tap(at: point, pictureSize: size)
                    }
                    .accessibilityLabel("First picture")

                    DifferencePictureView(picture: model.picture,
                                          props: model.rightProps,
                                          markers: model.foundMarkers) { point, size in
                        model.tap(at: point, pictureSize: size)
                    }
                    .accessibilityLabel("Second picture")
                }
                .padding(.horizontal, FBSpace.s)
                .animation(.spring(response: 0.35, dampingFraction: 0.6), value: model.found)
            }
        }
    }
}

/// One of the two pictures.
struct DifferencePictureView: View {
    let picture: DifferencePicture
    let props: [DrawnProp]
    let markers: [DrawnProp]
    let onTap: (CGPoint, CGSize) -> Void

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .topLeading) {
                FBColor.paleBlue
                Ellipse()
                    .fill(FBColor.meadowTint)
                    .frame(width: w * 1.6, height: h * 1.65)
                    .position(x: w / 2, y: picture.horizon * h + h * 0.775)

                ForEach(props) { drawn in
                    Image(drawn.prop.asset)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .scaleEffect(x: drawn.prop.flipped ? -1 : 1, y: 1)
                        .frame(width: drawn.prop.width * w * drawn.scale)
                        .position(x: drawn.prop.x * w, y: drawn.prop.y * h)
                }

                ForEach(markers) { marker in
                    let r = SpotTheDifferenceModel.radius(for: marker.prop, scale: marker.scale, pictureWidth: w)
                    Circle()
                        .strokeBorder(FBColor.amber, lineWidth: 4)
                        .background(Circle().strokeBorder(FBColor.brown, lineWidth: 6.5))
                        .frame(width: r * 2, height: r * 2)
                        .position(x: marker.prop.x * w, y: marker.prop.y * h)
                        .transition(.scale(scale: 1.6).combined(with: .opacity))
                }
            }
            .frame(width: w, height: h)
            .contentShape(Rectangle())
            .onTapGesture { location in
                onTap(location, geo.size)
            }
        }
        .aspectRatio(DifferencePicture.aspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: FBRadius.small, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: FBRadius.small, style: .continuous)
            .strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Tap the part that is different.")
    }
}

#Preview {
    NavigationStack { SpotTheDifferenceView() }
        .environment(Router())
        .environment(ProgressStore())
}
