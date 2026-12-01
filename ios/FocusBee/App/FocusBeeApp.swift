import SwiftUI

/// FocusBee entry point.
///
/// Creates the two shared objects – the router (where am I?) and the
/// progress store (what have I finished?) – and hands them to every screen.
@main
struct FocusBeeApp: App {

    @State private var router = Router()
    @State private var progress = ProgressStore()
    @State private var settings = SettingsStore()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        FontRegistrar.registerBundledFonts()
    }

    var body: some Scene {
        WindowGroup {
            RootView(router: router)
                .environment(router)
                .environment(progress)
                .environment(settings)
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            // Music plays only while FocusBee is on screen.
            if phase == .active {
                AudioManager.shared.updateMusic()
            } else {
                AudioManager.shared.pauseMusic()
            }
        }
    }
}
