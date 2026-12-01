import SwiftUI
import UIKit

/// Correct Feedback (supporting interface S1) and Try Again (S2).
///
/// Shown over the gameplay screen. Correct dismisses itself after a short
/// moment; Try Again waits for the child to tap "Try again".
struct FeedbackOverlay: View {

    enum Kind {
        case correct
        case tryAgain

        var pose: MascotPose { self == .correct ? .cheering : .confused }
        var ribbon: RibbonBanner.Style { self == .correct ? .green : .pink }
        var title: String { self == .correct ? "Correct!" : "Try Again!" }
        var message: String {
            self == .correct ? "Amazing! You found it!" : "Almost there! Look carefully!"
        }
    }

    let kind: Kind
    /// Called when the overlay should close.
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        ZStack {
            FBColor.brown.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture { if kind == .correct { onDismiss() } }

            VStack(spacing: FBSpace.s) {
                ZStack {
                    if kind == .correct {
                        ArtImage(.burst, width: 210)
                            .offset(y: -20)
                    }
                    MascotView(pose: kind.pose, size: 150)
                }

                RibbonBanner(text: kind.title, style: kind.ribbon, width: 260)
                    .padding(.top, -FBSpace.l)

                Text(kind.message)
                    .font(FBFont.bodyLarge)
                    .foregroundStyle(FBColor.brown)
                    .multilineTextAlignment(.center)

                if kind == .tryAgain {
                    Button("Try again", action: onDismiss)
                        .buttonStyle(.honey(.primary))
                        .padding(.top, FBSpace.xs)
                }
            }
            .padding(FBSpace.l)
            .frame(maxWidth: 340)
            .focusCard(fill: FBColor.cream)
            .scaleEffect(appeared || reduceMotion ? 1 : 0.8)
            .opacity(appeared ? 1 : 0)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { appeared = true }
            UIAccessibility.post(notification: .announcement, argument: "\(kind.title) \(kind.message)")
        }
        .task {
            // Correct closes itself. A task (not a timer) is cancelled automatically
            // if the overlay is closed early, so it can never close a later overlay.
            guard kind == .correct else { return }
            try? await Task.sleep(for: .seconds(1.3))
            if !Task.isCancelled { onDismiss() }
        }
    }
}
