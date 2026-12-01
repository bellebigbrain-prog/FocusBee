import SwiftUI

// MARK: - Focus card

/// The single card style used for panels, instruction boxes, result
/// panels, pause and exit dialogs. Rounded, outlined, solid bottom edge.
struct FocusCardModifier: ViewModifier {
    var fill: Color = FBColor.white
    var edge: Color = FBColor.creamEdge
    var radius: CGFloat = FBRadius.card

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return content
            .background(shape.fill(fill))
            .overlay(shape.strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
            .background(
                shape.fill(edge)
                    .overlay(shape.strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
                    .offset(y: FBStroke.edge)
            )
            .padding(.bottom, FBStroke.edge)
    }
}

extension View {
    func focusCard(fill: Color = FBColor.white,
                   edge: Color = FBColor.creamEdge,
                   radius: CGFloat = FBRadius.card) -> some View {
        modifier(FocusCardModifier(fill: fill, edge: edge, radius: radius))
    }
}

// MARK: - Mode card (Select Mode screen)

/// One difficulty row on Select Mode: icon, name, arrow – or a lock.
struct ModeCard: View {
    let difficulty: Difficulty
    var isLocked: Bool = false
    let action: () -> Void

    @State private var shake: CGFloat = 0

    var body: some View {
        Button {
            if isLocked {
                withAnimation(.linear(duration: 0.4)) { shake += 1 }
            } else {
                action()
            }
        } label: {
            HStack(spacing: FBSpace.m) {
                ArtImage(difficulty.icon, width: 44, height: 44)
                    .frame(width: 52, height: 52)

                Text(difficulty.title)
                    .font(FBFont.heading)
                    .foregroundStyle(FBColor.brown)
                    .frame(maxWidth: .infinity)

                Image(systemName: isLocked ? "lock.fill" : "chevron.right")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(isLocked ? FBColor.brown : FBColor.amber)
                    .frame(width: 52, height: 52)
            }
            .padding(.horizontal, FBSpace.m)
            .padding(.vertical, FBSpace.xs)
            .frame(minHeight: 72)
            .opacity(isLocked ? 0.6 : 1)
            .focusCard(fill: isLocked ? FBColor.lockedGrey : difficulty.tint,
                       edge: isLocked ? FBColor.greyEdge : difficulty.edge,
                       radius: 40)
        }
        .buttonStyle(PressDownStyle())
        .modifier(ShakeEffect(animatableData: shake))
        .accessibilityLabel("\(difficulty.title) mode")
        .accessibilityHint(isLocked ? "Locked. Finish the previous mode to unlock." : "Opens the \(difficulty.title) games.")
    }
}

// MARK: - Game card (Game Selection screen)

/// One game on Game Selection: icon, title, one-line description, best stars.
struct GameCard: View {
    let title: String
    let description: String
    let icon: Image
    var bestStars: Int? = nil
    var isLocked: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: FBSpace.m) {
                icon
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(FBFont.heading)
                        .foregroundStyle(FBColor.brown)
                    Text(description)
                        .font(FBFont.caption)
                        .foregroundStyle(FBColor.brown.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                    if let bestStars {
                        StarRating(stars: bestStars, size: 20, arched: false)
                            .padding(.top, 2)
                    }
                }
                .multilineTextAlignment(.leading)

                Spacer(minLength: FBSpace.xs)

                Image(systemName: isLocked ? "lock.fill" : "chevron.right")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(FBColor.brown)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(FBColor.honeyGold))
                    .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 2))
            }
            .padding(FBSpace.m)
            .opacity(isLocked ? 0.6 : 1)
            .focusCard(fill: isLocked ? FBColor.lockedGrey : FBColor.cream,
                       edge: isLocked ? FBColor.greyEdge : FBColor.creamEdge)
        }
        .buttonStyle(PressDownStyle())
        .disabled(isLocked)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(description)")
    }
}

// MARK: - Shared helpers

/// Pushes a card down slightly while it's pressed.
struct PressDownStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 3 : 0)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// A short side-to-side wiggle used for locked items and wrong answers.
struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 8
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(
            translationX: amount * sin(animatableData * .pi * shakesPerUnit * 2),
            y: 0))
    }
}
