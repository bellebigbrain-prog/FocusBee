import SwiftUI

// MARK: - Stars

/// 0–3 stars from Belle's star artwork. Empty stars use the same artwork
/// in grey so the shape is always identical.
struct StarRating: View {
    let stars: Int
    var outOf: Int = 3
    var size: CGFloat = 44
    /// Raises the middle star, as on the Result screens.
    var arched: Bool = true
    /// Pops the earned stars in one after another.
    var animated: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    var body: some View {
        HStack(spacing: size * 0.12) {
            ForEach(0..<outOf, id: \.self) { i in
                let earned = i < stars
                let visible = !animated || reduceMotion || i < shown || !earned
                Art.shapeStar.image
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .grayscale(earned ? 0 : 1)
                    .opacity(earned ? 1 : 0.45)
                    .scaleEffect(visible ? 1 : 0.3)
                    .opacity(visible ? 1 : 0)
                    .offset(y: arched && outOf == 3 && i == 1 ? -size * 0.25 : 0)
            }
        }
        .padding(.top, arched ? size * 0.25 : 0)
        .onAppear {
            guard animated, !reduceMotion else { return }
            shown = 0
            for i in 0..<stars {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25 + Double(i) * 0.3) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { shown = i + 1 }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stars) out of \(outOf) stars")
    }
}

// MARK: - Round counter

/// "1/10" pill in the top-right of every gameplay screen.
struct RoundCounter: View {
    let current: Int
    let total: Int

    var body: some View {
        Text("\(current)/\(total)")
            .font(FBFont.number)
            .monospacedDigit()
            .foregroundStyle(FBColor.brown)
            .padding(.horizontal, FBSpace.m)
            .frame(minHeight: 40)
            .background(Capsule().fill(FBColor.white))
            .overlay(Capsule().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
            .accessibilityLabel("Round \(current) of \(total)")
    }
}

// MARK: - Progress bar

/// Honey-filled progress bar under the gameplay header.
struct HoneyProgressBar: View {
    /// 0...1
    let progress: Double
    var height: CGFloat = 18

    var body: some View {
        GeometryReader { geo in
            let clamped = min(max(progress, 0), 1)
            ZStack(alignment: .leading) {
                Capsule().fill(FBColor.lockedGrey)
                Capsule()
                    .fill(FBColor.amber)
                    .frame(width: max(height, geo.size.width * clamped))
                    .opacity(clamped > 0 ? 1 : 0)
                    .overlay(alignment: .top) {
                        // thin highlight line, the same detail as on Belle's honeycomb tiles
                        Capsule()
                            .fill(FBColor.honeyGold)
                            .frame(height: height * 0.22)
                            .padding(.horizontal, height * 0.5)
                            .padding(.top, height * 0.2)
                            .opacity(clamped > 0.05 ? 1 : 0)
                    }
                Capsule().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline)
            }
            .animation(.easeOut(duration: 0.35), value: clamped)
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(min(max(progress, 0), 1) * 100)) percent")
    }
}

// MARK: - Prompt pill

/// The instruction pill above the play area: "Find the yellow star!"
struct PromptPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(FBFont.prompt)
            .foregroundStyle(FBColor.brown)
            .multilineTextAlignment(.center)
            .padding(.horizontal, FBSpace.l)
            .padding(.vertical, FBSpace.xs)
            .frame(minHeight: 48)
            .background(Capsule().fill(FBColor.paleBlue))
            .overlay(Capsule().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
    }
}

// MARK: - Score and timer

/// Bottom bar of gameplay: points on the left, timer on the right.
struct ScoreTimerBar: View {
    let points: Int
    /// Elapsed seconds (the timer counts up).
    let seconds: Int

    var body: some View {
        HStack {
            HStack(spacing: FBSpace.xs) {
                ArtImage(.shapeStar, width: 28, height: 28)
                Text("\(points) pts")
                    .font(FBFont.number)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(points) points")

            Spacer()

            HStack(spacing: FBSpace.xs) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(FBColor.brown)
                Text(Self.format(seconds))
                    .font(FBFont.number)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Time \(seconds / 60) minutes \(seconds % 60) seconds")
        }
        .foregroundStyle(FBColor.brown)
        .padding(.horizontal, FBSpace.m)
        .frame(minHeight: 52)
        .focusCard(fill: FBColor.white, radius: 26)
    }

    static func format(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Answer tile

/// State of one answer tile.
enum AnswerFeedback { case none, correct, wrong }

/// A tappable answer box (Find the Target, Match the Shape).
/// Correct turns it green; wrong turns it pink and wiggles.
struct AnswerTile<Content: View>: View {
    var feedback: AnswerFeedback = .none
    var size: CGFloat = 96
    let action: () -> Void
    @ViewBuilder var content: () -> Content

    @State private var shake: CGFloat = 0

    var body: some View {
        Button(action: action) {
            content()
                .padding(size * 0.16)
                .frame(width: size, height: size)
                .focusCard(fill: fill, edge: edge, radius: FBRadius.tile)
                .overlay {
                    if feedback == .correct {
                        RoundedRectangle(cornerRadius: FBRadius.tile, style: .continuous)
                            .strokeBorder(FBColor.meadowGreen, lineWidth: 5)
                            .padding(.bottom, FBStroke.edge)
                    }
                }
        }
        .buttonStyle(PressDownStyle())
        .modifier(ShakeEffect(animatableData: shake))
        .onChange(of: feedback) { _, newValue in
            if newValue == .wrong {
                withAnimation(.linear(duration: 0.4)) { shake += 1 }
            }
        }
    }

    private var fill: Color {
        switch feedback {
        case .none:    return FBColor.white
        case .correct: return FBColor.meadowTint
        case .wrong:   return FBColor.pink
        }
    }

    private var edge: Color {
        switch feedback {
        case .none:    return FBColor.creamEdge
        case .correct: return FBColor.meadowEdge
        case .wrong:   return FBColor.pinkEdge
        }
    }
}

// MARK: - Toggle

/// Settings toggle: green when on, cream-grey when off.
struct HoneyToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack {
                configuration.label
                Spacer()
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(configuration.isOn ? FBColor.meadowGreen : FBColor.lockedGrey)
                        .frame(width: 60, height: 34)
                        .overlay(Capsule().strokeBorder(FBColor.brown, lineWidth: 2))
                    Circle()
                        .fill(FBColor.white)
                        .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 2))
                        .frame(width: 26, height: 26)
                        .padding(4)
                }
                .animation(.spring(response: 0.25, dampingFraction: 0.75), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(minHeight: FBSize.minTap)
        .accessibilityElement(children: .combine)
        .accessibilityValue(configuration.isOn ? "On" : "Off")
        .accessibilityAddTraits(.isButton)
    }
}
