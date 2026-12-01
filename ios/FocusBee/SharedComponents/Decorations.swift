import SwiftUI

// MARK: - Ribbon banner

/// Belle's ribbon artwork with a title on it ("Great Job!", "Correct!",
/// "Easy Adventures"). Yellow for results, green for correct, pink for
/// try again.
struct RibbonBanner: View {
    enum Style { case yellow, green, pink }

    let text: String
    var style: Style = .yellow
    var width: CGFloat = 280

    var body: some View {
        ZStack {
            ribbonArt
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: width)
                .accessibilityHidden(true)

            OutlinedText(text: text,
                         font: FBFont.display(size: width * 0.11, relativeTo: .title2),
                         fill: style == .green ? FBColor.white : FBColor.brown,
                         outline: style == .green ? FBColor.brown : .clear)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: width * 0.62)
                .offset(y: -width * 0.035)   // sits in the raised middle of the ribbon
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityAddTraits(.isHeader)
    }

    private var ribbonArt: Image {
        switch style {
        case .yellow: return Art.ribbonYellow.image
        case .green:  return Art.ribbonGreen.image
        case .pink:   return Art.ribbonPink.image
        }
    }
}

/// Text with a solid outline, like the white "Correct!" lettering on the
/// green ribbon in the blueprint.
struct OutlinedText: View {
    let text: String
    let font: Font
    var fill: Color = FBColor.white
    var outline: Color = FBColor.brown
    var width: CGFloat = 1.6

    var body: some View {
        ZStack {
            if outline != .clear {
                ForEach(0..<8, id: \.self) { i in
                    let angle = Double(i) * .pi / 4
                    Text(text)
                        .font(font)
                        .foregroundStyle(outline)
                        .offset(x: cos(angle) * width, y: sin(angle) * width)
                }
            }
            Text(text)
                .font(font)
                .foregroundStyle(fill)
        }
    }
}

// MARK: - Speech bubble

/// White rounded speech bubble with a tail, used for the mascot's lines on
/// instruction screens ("Look carefully! Can you find the matching object?").
struct SpeechBubble: View {
    enum Tail { case left, right, bottom }

    let text: String
    var tail: Tail = .left

    var body: some View {
        Text(text)
            .font(FBFont.bodyLarge)
            .foregroundStyle(FBColor.brown)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FBSpace.m)
            .padding(.vertical, FBSpace.s)
            .padding(tailPadding, 14)
            .background(BubbleShape(tail: tail).fill(FBColor.white))
            .overlay(BubbleShape(tail: tail).stroke(FBColor.brown,
                                                    style: StrokeStyle(lineWidth: FBStroke.outline, lineJoin: .round)))
    }

    private var tailPadding: Edge.Set {
        switch tail {
        case .left:   return .leading
        case .right:  return .trailing
        case .bottom: return .bottom
        }
    }
}

/// Rounded rectangle with a small triangular tail on one side.
struct BubbleShape: Shape {
    var tail: SpeechBubble.Tail
    var radius: CGFloat = 20
    var tailSize: CGFloat = 14

    func path(in rect: CGRect) -> Path {
        var body = rect
        switch tail {
        case .left:   body.origin.x += tailSize; body.size.width -= tailSize
        case .right:  body.size.width -= tailSize
        case .bottom: body.size.height -= tailSize
        }
        var p = Path(roundedRect: body, cornerRadius: radius, style: .continuous)
        var t = Path()
        switch tail {
        case .left:
            let y = body.midY
            t.move(to: CGPoint(x: body.minX + 2, y: y - tailSize * 0.7))
            t.addLine(to: CGPoint(x: rect.minX, y: y + tailSize * 0.4))
            t.addLine(to: CGPoint(x: body.minX + 2, y: y + tailSize * 0.5))
        case .right:
            let y = body.midY
            t.move(to: CGPoint(x: body.maxX - 2, y: y - tailSize * 0.7))
            t.addLine(to: CGPoint(x: rect.maxX, y: y + tailSize * 0.4))
            t.addLine(to: CGPoint(x: body.maxX - 2, y: y + tailSize * 0.5))
        case .bottom:
            let x = body.midX
            t.move(to: CGPoint(x: x - tailSize * 0.8, y: body.maxY - 2))
            t.addLine(to: CGPoint(x: x - tailSize * 0.2, y: rect.maxY))
            t.addLine(to: CGPoint(x: x + tailSize * 0.6, y: body.maxY - 2))
        }
        t.closeSubpath()
        p.addPath(t)
        return p
    }
}

// MARK: - Mascot

/// Belle's mascot, always drawn with its original proportions.
/// `bobbing` adds a slow, gentle float that switches off when the device
/// has Reduce Motion turned on.
struct MascotView: View {
    let pose: MascotPose
    var size: CGFloat = 160
    var bobbing: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    var body: some View {
        pose.image
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .offset(y: (bobbing && !reduceMotion && up) ? -6 : 0)
            .onAppear {
                guard bobbing, !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                    up = true
                }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Bush footer

/// The garden strip along the bottom of most screens. Bushes sit at the
/// two edges so the middle of the screen stays clear for the content.
struct BushFooter: View {
    var height: CGFloat = 86

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ArtImage(.bushWhiteFlowers, height: height)
                .offset(x: -height * 0.35)
            ArtImage(.grassTuft1, height: height * 0.45)
                .offset(x: -height * 0.5)
            Spacer(minLength: 0)
            ArtImage(.flowerDaisyStem, height: height * 0.55)
                .offset(x: height * 0.3)
            ArtImage(.bushPinkFlowers, height: height)
                .offset(x: height * 0.35)
        }
        .frame(height: height, alignment: .bottom)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Screen container

/// Standard FocusBee screen: cream background with a faint honeycomb
/// texture (as in the blueprint), content centred with a maximum width on
/// iPad, optional garden footer.
struct FBScreen<Content: View>: View {
    var showsFooter: Bool = true
    var honeycomb: Bool = true
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack(alignment: .bottom) {
            FBColor.cream.ignoresSafeArea()

            if honeycomb {
                HoneycombTexture()
                    .ignoresSafeArea()
            }

            if showsFooter {
                BushFooter()
                    .ignoresSafeArea(edges: .bottom)
            }

            content()
                .frame(maxWidth: FBSize.contentMaxWidth)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Very faint honeycomb outline pattern behind every screen.
struct HoneycombTexture: View {
    var radius: CGFloat = 30

    var body: some View {
        Canvas { context, size in
            let w = CGFloat(3).squareRoot() * radius         // pointy-top hexagon width
            let h = 1.5 * radius              // vertical step between rows
            let rows = Int(size.height / h) + 2
            let cols = Int(size.width / w) + 2
            var path = Path()
            for row in 0..<rows {
                for col in 0..<cols {
                    let x = CGFloat(col) * w + (row.isMultiple(of: 2) ? 0 : w / 2)
                    let y = CGFloat(row) * h
                    for k in 0..<6 {
                        let angle = CGFloat(k) * .pi / 3 - .pi / 2
                        let point = CGPoint(x: x + radius * cos(angle), y: y + radius * sin(angle))
                        if k == 0 { path.move(to: point) } else { path.addLine(to: point) }
                    }
                    path.closeSubpath()
                }
            }
            context.stroke(path, with: .color(FBColor.goldShade.opacity(0.16)), lineWidth: 1.5)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Screen header

/// Round button in the top-left corner and a centred title.
struct ScreenHeader: View {
    var title: String? = nil
    var icon: CircleIconButton.Icon? = .back
    var action: () -> Void = {}

    var body: some View {
        ZStack {
            if let title {
                Text(title)
                    .font(FBFont.title)
                    .foregroundStyle(FBColor.brown)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 64)
                    .accessibilityAddTraits(.isHeader)
            }
            HStack {
                if let icon {
                    CircleIconButton(icon: icon, action: action)
                }
                Spacer()
            }
        }
        .frame(minHeight: FBSize.minTap)
        .padding(.horizontal, FBSpace.xs)
        .padding(.top, FBSpace.xs)
    }
}
