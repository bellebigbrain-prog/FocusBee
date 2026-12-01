import SwiftUI

/// 01 Start Screen – built to Belle's existing design:
/// logo, PLAY button, star-eyed mascot rising from the bottom edge.
struct StartView: View {
    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var showDeveloperMenu = false

    private var isWide: Bool { sizeClass == .regular }

    var body: some View {
        FBScreen(showsFooter: false) {
            VStack(spacing: FBSpace.xl) {
                Spacer(minLength: FBSpace.l)

                ArtImage(.logo, width: isWide ? 420 : 290)
                    .accessibilityHidden(false)
                    .accessibilityLabel("FocusBee")
                    .accessibilityAddTraits(.isHeader)

                Button("PLAY", action: play)
                    .buttonStyle(.honey(.primary))
                    .frame(width: isWide ? 260 : 200)
                    .accessibilityHint("Starts FocusBee")

                Spacer(minLength: FBSpace.m)

                ZStack(alignment: .topTrailing) {
                    MascotView(pose: .starEyes, size: isWide ? 420 : 300, bobbing: true)
                }
                // The bee rises from the bottom edge, as in the design.
                .padding(.bottom, -(isWide ? 70 : 50))
            }
            .frame(maxWidth: .infinity)
        }
        .overlay(alignment: .topTrailing) {
            CircleIconButton(icon: .settings) { router.push(.settings) }
                .padding(.trailing, FBSpace.s)
                .padding(.top, FBSpace.xs)
        }
        .overlay(alignment: .topLeading) { developerButton }
        .sheet(isPresented: $showDeveloperMenu) {
            DeveloperMenu()
        }
    }

    private func play() {
        if progress.hasSeenHowToPlay {
            router.push(.selectMode)
        } else {
            router.push(.howToPlay(firstRun: true))
        }
    }

    /// Small wrench button that only exists in Debug builds (Xcode Run).
    /// It never appears in the version children use.
    @ViewBuilder
    private var developerButton: some View {
        #if DEBUG
        Button {
            showDeveloperMenu = true
        } label: {
            Image(systemName: "wrench.and.screwdriver.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(FBColor.brown.opacity(0.35))
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Developer menu")
        .padding(.leading, FBSpace.s)
        #endif
    }
}

#Preview {
    NavigationStack { StartView() }
        .environment(Router())
        .environment(ProgressStore())
        .environment(SettingsStore())
}
