import SwiftUI

// MARK: - Honey button

/// The one button style used for every text button in FocusBee
/// (PLAY, LET'S GO!, START, Next, Replay, Continue, Yes/No).
///
/// Sticker look to match Belle's art: solid fill, brown outline and a
/// solid coloured bottom edge. Pressing pushes the button down onto its
/// edge – no blur, no glow, no gradient.
struct HoneyButtonStyle: ButtonStyle {

    enum Kind {
        case primary     // honey gold – the main action on a screen
        case secondary   // white – the quieter choice (Replay, No)
        case positive    // green – confirmations inside feedback
    }

    var kind: Kind = .primary
    var fullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .font(FBFont.button)
            .foregroundStyle(FBColor.brown)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, FBSpace.l)
            .frame(minWidth: 120, minHeight: FBSize.buttonHeight)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
            .offset(y: pressed ? FBStroke.edge : 0)
            .background(
                Capsule()
                    .fill(edge)
                    .overlay(Capsule().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
                    .offset(y: FBStroke.edge)
            )
            .padding(.bottom, FBStroke.edge)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: pressed)
            .contentShape(Capsule())
    }

    private var fill: Color {
        switch kind {
        case .primary:   return FBColor.honeyGold
        case .secondary: return FBColor.white
        case .positive:  return FBColor.meadowGreen
        }
    }

    private var edge: Color {
        switch kind {
        case .primary:   return FBColor.amber
        case .secondary: return FBColor.creamEdge
        case .positive:  return FBColor.meadowEdge
        }
    }
}

extension ButtonStyle where Self == HoneyButtonStyle {
    static var honey: HoneyButtonStyle { HoneyButtonStyle() }
    static func honey(_ kind: HoneyButtonStyle.Kind, fullWidth: Bool = false) -> HoneyButtonStyle {
        HoneyButtonStyle(kind: kind, fullWidth: fullWidth)
    }
}

// MARK: - Round icon button

/// The round buttons in the corners of the blueprint: back, pause,
/// close, home and settings.
struct CircleIconButton: View {

    enum Icon: String {
        case back     = "arrow.left"
        case pause    = "pause.fill"
        case close    = "xmark"
        case home     = "house.fill"
        case settings = "gearshape.fill"

        var label: String {
            switch self {
            case .back:     return "Back"
            case .pause:    return "Pause"
            case .close:    return "Close"
            case .home:     return "Home"
            case .settings: return "Settings"
            }
        }
    }

    let icon: Icon
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon.rawValue)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(FBColor.brown)
                .frame(width: FBSize.iconButton, height: FBSize.iconButton)
        }
        .buttonStyle(CircleIconStyle())
        .frame(minWidth: FBSize.minTap, minHeight: FBSize.minTap)
        .accessibilityLabel(icon.label)
    }
}

private struct CircleIconStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .background(Circle().fill(FBColor.white))
            .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
            .offset(y: pressed ? 3 : 0)
            .background(
                Circle()
                    .fill(FBColor.creamEdge)
                    .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: FBStroke.outline))
                    .offset(y: 3)
            )
            .padding(.bottom, 3)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: pressed)
            .contentShape(Circle())
    }
}
