import SwiftUI

/// S6 Settings – Sound Effects, Background Music, How to Play, About FocusBee
/// (plus Your Journey, which opens the Progress Map).
struct SettingsView: View {
    @Environment(Router.self) private var router
    @Environment(SettingsStore.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        FBScreen {
            ScrollView {
                VStack(spacing: FBSpace.l) {
                    ScreenHeader(title: "Settings", icon: .back) { router.pop() }

                    MascotView(pose: .singing, size: 130, bobbing: true)

                    VStack(spacing: 0) {
                        Toggle(isOn: $settings.soundEffectsOn) {
                            rowLabel("Sound Effects", systemImage: "speaker.wave.2.fill")
                        }
                        .toggleStyle(HoneyToggleStyle())
                        .padding(.horizontal, FBSpace.m)

                        divider

                        Toggle(isOn: $settings.musicOn) {
                            rowLabel("Background Music", systemImage: "music.note")
                        }
                        .toggleStyle(HoneyToggleStyle())
                        .padding(.horizontal, FBSpace.m)
                    }
                    .focusCard(fill: FBColor.white, radius: FBRadius.tile)
                    .padding(.horizontal, FBSpace.l)

                    VStack(spacing: 0) {
                        linkRow("How to Play", systemImage: "questionmark.circle.fill") {
                            router.push(.howToPlay(firstRun: false))
                        }
                        divider
                        linkRow("Your Journey", systemImage: "map.fill") {
                            router.push(.progressMap)
                        }
                        divider
                        linkRow("About FocusBee", systemImage: "info.circle.fill") {
                            router.push(.about)
                        }
                    }
                    .focusCard(fill: FBColor.white, radius: FBRadius.tile)
                    .padding(.horizontal, FBSpace.l)
                    .padding(.bottom, 110)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(FBColor.lockedGrey)
            .frame(height: 2)
            .padding(.horizontal, FBSpace.m)
    }

    private func rowLabel(_ title: String, systemImage: String) -> some View {
        HStack(spacing: FBSpace.s) {
            Image(systemName: systemImage)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(FBColor.amber)
                .frame(width: 30)
            Text(title)
                .font(FBFont.bodyLarge)
                .foregroundStyle(FBColor.brown)
        }
    }

    private func linkRow(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                rowLabel(title, systemImage: systemImage)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(FBColor.amber)
            }
            .padding(.horizontal, FBSpace.m)
            .frame(minHeight: FBSize.minTap)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDownStyle())
    }
}

#Preview {
    NavigationStack { SettingsView() }
        .environment(Router())
        .environment(SettingsStore())
}
