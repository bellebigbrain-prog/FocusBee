import SwiftUI

/// About FocusBee – what the app is, who made it, credits, and a
/// "Reset progress" button (with a confirmation) for testing and assessment.
struct AboutView: View {
    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress

    @State private var confirmingReset = false
    @State private var didReset = false

    var body: some View {
        ZStack {
            FBScreen {
                ScrollView {
                    VStack(spacing: FBSpace.l) {
                        ScreenHeader(title: "About", icon: .back) { router.pop() }

                        ArtImage(.logo, width: 240)
                        MascotView(pose: .love, size: 130, bobbing: true)

                        Text("FocusBee helps primary-school children practise visual attention: looking closely, searching, matching, tracing paths, comparing and remembering, through six short mini-games.")
                            .font(FBFont.body)
                            .foregroundStyle(FBColor.brown)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, FBSpace.l)

                        skills
                            .padding(.horizontal, FBSpace.l)

                        credits
                            .padding(.horizontal, FBSpace.l)

                        Button {
                            confirmingReset = true
                        } label: {
                            Label(didReset ? "Progress reset" : "Reset progress",
                                  systemImage: didReset ? "checkmark" : "arrow.counterclockwise")
                        }
                        .buttonStyle(.honey(.secondary))
                        .disabled(didReset)
                        .padding(.bottom, 110)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            if confirmingReset {
                resetConfirmation
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: confirmingReset)
    }

    private var skills: some View {
        VStack(spacing: 0) {
            ForEach(GameID.allCases) { game in
                HStack {
                    Text(game.title).font(FBFont.body)
                    Spacer()
                    Text(game.skill).font(FBFont.caption).opacity(0.75)
                }
                .foregroundStyle(FBColor.brown)
                .padding(.horizontal, FBSpace.m)
                .frame(minHeight: 40)
                .background(game.number.isMultiple(of: 2) ? FBColor.cream : FBColor.white)
                .accessibilityElement(children: .combine)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: FBRadius.tile, style: .continuous))
        .focusCard(fill: FBColor.white, radius: FBRadius.tile)
    }

    private var credits: some View {
        VStack(spacing: FBSpace.xs) {
            Text("Credits")
                .font(FBFont.heading)
            Text("Concept, mascot, illustrations and design: Belle")
            Text("Diploma in Multimedia final-year project")
            Text("Built with Swift and SwiftUI")
            Text("Font: Baloo 2 by Ek Type (SIL Open Font License)")
        }
        .font(FBFont.caption)
        .foregroundStyle(FBColor.brown)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(FBSpace.m)
        .focusCard(fill: FBColor.paleBlue, edge: FBColor.skyBlueEdge, radius: FBRadius.tile)
    }

    private var resetConfirmation: some View {
        ZStack {
            FBColor.brown.opacity(0.35).ignoresSafeArea()
            VStack(spacing: FBSpace.m) {
                MascotView(pose: .nervous, size: 110)
                Text("Reset progress?")
                    .font(FBFont.title)
                Text("All stars and unlocked modes will be cleared. This can't be undone.")
                    .font(FBFont.body)
                    .multilineTextAlignment(.center)
                HStack(spacing: FBSpace.m) {
                    Button("No") { confirmingReset = false }
                        .buttonStyle(.honey(.secondary, fullWidth: true))
                    Button("Yes") {
                        progress.reset()
                        didReset = true
                        confirmingReset = false
                    }
                    .buttonStyle(.honey(.primary, fullWidth: true))
                }
            }
            .foregroundStyle(FBColor.brown)
            .padding(FBSpace.l)
            .frame(maxWidth: 360)
            .focusCard(fill: FBColor.white)
            .padding(FBSpace.l)
        }
        .accessibilityAddTraits(.isModal)
    }
}

#Preview {
    NavigationStack { AboutView() }
        .environment(Router())
        .environment(ProgressStore())
}
