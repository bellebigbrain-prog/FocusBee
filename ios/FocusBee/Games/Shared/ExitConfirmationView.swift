import SwiftUI

/// S7 Exit Confirmation – "Exit Game? Are you sure you want to leave?"
/// with the crown bee peeking over the card.
struct ExitConfirmationView: View {
    let onNo: () -> Void
    let onYes: () -> Void

    var body: some View {
        ZStack {
            FBColor.brown.opacity(0.35).ignoresSafeArea()

            VStack(spacing: FBSpace.m) {
                Text("Exit Game?")
                    .font(FBFont.title)
                    .accessibilityAddTraits(.isHeader)
                Text("Are you sure you want to leave?")
                    .font(FBFont.bodyLarge)
                    .multilineTextAlignment(.center)
                Text("Your progress in this game won't be saved.")
                    .font(FBFont.caption)
                    .opacity(0.75)
                    .multilineTextAlignment(.center)

                HStack(spacing: FBSpace.m) {
                    Button("No", action: onNo)
                        .buttonStyle(.honey(.secondary, fullWidth: true))
                    Button("Yes", action: onYes)
                        .buttonStyle(.honey(.primary, fullWidth: true))
                }
                .padding(.top, FBSpace.xs)
            }
            .foregroundStyle(FBColor.brown)
            .padding(.horizontal, FBSpace.l)
            .padding(.top, 70)                 // room for the bee peeking over
            .padding(.bottom, FBSpace.l)
            .frame(maxWidth: 360)
            .focusCard(fill: FBColor.white)
            .overlay(alignment: .top) {
                MascotView(pose: .crown, size: 130)
                    .offset(y: -78)
            }
            .padding(FBSpace.l)
        }
        .accessibilityAddTraits(.isModal)
    }
}

#Preview {
    ExitConfirmationView(onNo: {}, onYes: {})
}
