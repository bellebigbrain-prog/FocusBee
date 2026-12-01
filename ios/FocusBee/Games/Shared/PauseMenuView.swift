import SwiftUI

/// S3 Pause Menu – Resume, Restart, How to Play, Exit. The timer is
/// stopped while it's open.
struct PauseMenuView: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onHowToPlay: () -> Void
    let onExit: () -> Void

    var body: some View {
        ZStack {
            FBColor.brown.opacity(0.35).ignoresSafeArea()

            VStack(spacing: FBSpace.m) {
                ZStack {
                    Text("Pause")
                        .font(FBFont.title)
                        .foregroundStyle(FBColor.brown)
                        .accessibilityAddTraits(.isHeader)
                    HStack {
                        Spacer()
                        CircleIconButton(icon: .close, action: onResume)
                            .accessibilityLabel("Close and resume")
                    }
                }

                Button(action: onResume) {
                    Label("Resume", systemImage: "play.fill")
                }
                .buttonStyle(.honey(.primary, fullWidth: true))

                Button(action: onRestart) {
                    Label("Restart", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.honey(.secondary, fullWidth: true))

                Button(action: onHowToPlay) {
                    Label("How to Play", systemImage: "questionmark.circle.fill")
                }
                .buttonStyle(.honey(.secondary, fullWidth: true))

                Button(action: onExit) {
                    Label("Exit", systemImage: "xmark")
                }
                .buttonStyle(.honey(.secondary, fullWidth: true))
            }
            .padding(FBSpace.l)
            .frame(maxWidth: 360)
            .focusCard(fill: FBColor.cream)
            .padding(FBSpace.l)
        }
        .accessibilityAddTraits(.isModal)
    }
}

#Preview {
    PauseMenuView(onResume: {}, onRestart: {}, onHowToPlay: {}, onExit: {})
}
