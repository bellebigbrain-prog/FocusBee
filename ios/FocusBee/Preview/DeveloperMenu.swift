import SwiftUI

/// Testing tools for Belle, opened from the small wrench on the Start
/// screen. The wrench only exists in Debug builds (running from Xcode), so
/// children never see this menu.
struct DeveloperMenu: View {
    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress
    @Environment(\.dismiss) private var dismiss

    @State private var showGallery = false

    var body: some View {
        ZStack {
            FBColor.cream.ignoresSafeArea()

            ScrollView {
                VStack(spacing: FBSpace.m) {
                    Text("Developer Menu")
                        .font(FBFont.title)
                        .foregroundStyle(FBColor.brown)
                        .padding(.top, FBSpace.l)

                    Text(status)
                        .font(FBFont.caption)
                        .foregroundStyle(FBColor.brown.opacity(0.75))
                        .multilineTextAlignment(.center)

                    Button("Design System Gallery") { showGallery = true }
                        .buttonStyle(.honey(.secondary, fullWidth: true))

                    Button("Open Your Journey") {
                        dismiss()
                        router.push(.journey)
                    }
                    .buttonStyle(.honey(.secondary, fullWidth: true))

                    #if DEBUG
                    Button("Mark Easy completed") { progress.debugMarkCompleted(.easy) }
                        .buttonStyle(.honey(.primary, fullWidth: true))

                    Button("Mark Medium completed") { progress.debugMarkCompleted(.medium) }
                        .buttonStyle(.honey(.primary, fullWidth: true))

                    Button("Mark Hard completed") { progress.debugMarkCompleted(.hard) }
                        .buttonStyle(.honey(.primary, fullWidth: true))
                    #endif

                    Button("Reset all progress") { progress.reset() }
                        .buttonStyle(.honey(.secondary, fullWidth: true))

                    Button("Close") { dismiss() }
                        .buttonStyle(.honey(.primary))
                        .padding(.top, FBSpace.s)
                }
                .padding(FBSpace.l)
                .frame(maxWidth: FBSize.contentMaxWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .fullScreenCover(isPresented: $showGallery) {
            DesignGalleryView()
                .overlay(alignment: .topTrailing) {
                    CircleIconButton(icon: .close) { showGallery = false }
                        .padding(FBSpace.s)
                }
        }
    }

    private var status: String {
        let done = Difficulty.allCases.filter { progress.isCompleted($0) }.map(\.title)
        let seen = progress.hasSeenHowToPlay ? "seen" : "not seen yet"
        return "Completed modes: \(done.isEmpty ? "none" : done.joined(separator: ", "))\nHow to Play: \(seen)"
    }
}
