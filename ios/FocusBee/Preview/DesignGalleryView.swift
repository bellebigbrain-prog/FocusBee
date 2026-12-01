import SwiftUI

/// Stage 3 review screen: every design-system piece on one scrolling page.
///
/// Everything here is live. Buttons press, toggles switch, tiles show
/// correct/wrong states and the feedback overlays can be opened.
/// This screen is for review only and won't be part of the children's flow.
struct DesignGalleryView: View {

    @State private var sound = true
    @State private var music = false
    @State private var tileStates: [AnswerFeedback] = [.none, .none, .none]
    @State private var progress = 0.3
    @State private var feedback: FeedbackOverlay.Kind? = nil

    init() {
        // Makes Baloo 2 available in Xcode previews too (no-op if already registered).
        FontRegistrar.registerBundledFonts()
    }

    var body: some View {
        ZStack {
            FBColor.cream.ignoresSafeArea()

            ScrollView {
                VStack(spacing: FBSpace.xl) {
                    brand
                    section("Colours") { colours }
                    section("Typography") { typography }
                    section("Buttons") { buttons }
                    section("Select Mode cards") { modeCards }
                    section("Game Selection cards") { gameCards }
                    section("Ribbons and speech bubble") { ribbons }
                    section("Gameplay header and footer") { hud }
                    section("Answer tiles (tap them)") { tiles }
                    section("Stars") { stars }
                    section("Settings toggles") { toggles }
                    section("Feedback overlays") { feedbackButtons }
                    section("Mascot poses (\(MascotPose.allCases.count))") { mascotGrid }
                    section("Mascot heads (\(MascotHead.allCases.count))") { headGrid }
                    section("Elements (\(Art.allCases.count))") { artGrid }
                    BushFooter()
                        .padding(.horizontal, -FBSpace.m)
                }
                .padding(.horizontal, FBSpace.m)
                .padding(.top, FBSpace.l)
                .frame(maxWidth: FBSize.contentMaxWidth)
                .frame(maxWidth: .infinity)
            }

            if let feedback {
                FeedbackOverlay(kind: feedback) {
                    withAnimation { self.feedback = nil }
                }
                .transition(.opacity)
            }
        }
    }

    // MARK: Sections

    private var brand: some View {
        VStack(spacing: FBSpace.s) {
            ArtImage(.logo, width: 280)
            MascotView(pose: .laughing, size: 150, bobbing: true)
            Text("Design System · Stage 3")
                .font(FBFont.caption)
                .foregroundStyle(FBColor.brown.opacity(0.7))
        }
    }

    private var colours: some View {
        let swatches: [Swatch] = [
            Swatch(name: "Warm Cream", color: FBColor.cream, hex: "#FFFAD6"),
            Swatch(name: "Honey Gold", color: FBColor.honeyGold, hex: "#F8DC75"),
            Swatch(name: "Warm Amber", color: FBColor.amber, hex: "#F3AD3B"),
            Swatch(name: "Golden Shading", color: FBColor.goldShade, hex: "#EBB946"),
            Swatch(name: "Pastel Sky Blue", color: FBColor.skyBlue, hex: "#CBEBFF"),
            Swatch(name: "Pastel Blue", color: FBColor.paleBlue, hex: "#D9F0FF"),
            Swatch(name: "Pastel Pink", color: FBColor.pink, hex: "#F4C2C2"),
            Swatch(name: "Deep Dark Brown", color: FBColor.brown, hex: "#4A2E10"),
            Swatch(name: "White", color: FBColor.white, hex: "#FFFFFF"),
            Swatch(name: "Locked Cream-Grey", color: FBColor.lockedGrey, hex: "#E8E2C8"),
            Swatch(name: "Meadow Green*", color: FBColor.meadowGreen, hex: "#91D224"),
            Swatch(name: "Meadow Tint*", color: FBColor.meadowTint, hex: "#DDF0B5"),
        ]
        return VStack(alignment: .leading, spacing: FBSpace.s) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: FBSpace.s)], spacing: FBSpace.s) {
                ForEach(swatches) { swatch in
                    VStack(alignment: .leading, spacing: 2) {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(swatch.color)
                            .frame(height: 48)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(FBColor.brown, lineWidth: 2))
                        Text(swatch.name).font(FBFont.caption)
                        Text(swatch.hex).font(.system(.caption, design: .monospaced))
                    }
                    .foregroundStyle(FBColor.brown)
                }
            }
            Text("* Sampled from your green ribbon and leaves, for Medium mode, Correct and toggles.")
                .font(FBFont.caption)
                .foregroundStyle(FBColor.brown.opacity(0.7))
        }
    }

    private var typography: some View {
        VStack(alignment: .leading, spacing: FBSpace.xs) {
            Text("Select Mode").font(FBFont.title)
            Text("Easy Adventures").font(FBFont.heading)
            Text("START").font(FBFont.button)
            Text("Find the yellow star!").font(FBFont.prompt)
            Text("8/10 · 160 pts").font(FBFont.number)
            Text("Pay attention to every detail. Tap the right bee, shape or path.")
                .font(FBFont.body)
            Text("Baloo 2 for titles · SF Pro Rounded for everything else")
                .font(FBFont.caption)
                .foregroundStyle(FBColor.brown.opacity(0.7))
        }
        .foregroundStyle(FBColor.brown)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var buttons: some View {
        VStack(spacing: FBSpace.m) {
            Button("START") {}.buttonStyle(.honey)
            HStack(spacing: FBSpace.m) {
                Button("Replay") {}.buttonStyle(.honey(.secondary))
                Button("Next Game") {}.buttonStyle(.honey(.primary))
            }
            HStack(spacing: FBSpace.m) {
                Button("No") {}.buttonStyle(.honey(.secondary))
                Button("Yes") {}.buttonStyle(.honey(.primary))
            }
            HStack(spacing: FBSpace.xs) {
                CircleIconButton(icon: .back) {}
                CircleIconButton(icon: .pause) {}
                CircleIconButton(icon: .close) {}
                CircleIconButton(icon: .home) {}
                CircleIconButton(icon: .settings) {}
            }
        }
    }

    private var modeCards: some View {
        VStack(spacing: FBSpace.s) {
            ModeCard(difficulty: .easy) {}
            ModeCard(difficulty: .medium) {}
            ModeCard(difficulty: .hard, isLocked: true) {}
            Text("Tap the locked Hard card: it wiggles instead of opening.")
                .font(FBFont.caption)
                .foregroundStyle(FBColor.brown.opacity(0.7))
        }
    }

    private var gameCards: some View {
        VStack(spacing: FBSpace.s) {
            GameCard(title: "Find the Target",
                     description: "Find the matching object!",
                     icon: MascotPose.magnifier.image,
                     bestStars: 2) {}
            GameCard(title: "Bee-Spotter",
                     description: "Spot the hidden bees!",
                     icon: MascotPose.peekGrass.image,
                     bestStars: 0) {}
        }
    }

    private var ribbons: some View {
        VStack(spacing: FBSpace.m) {
            RibbonBanner(text: "Great Job!", style: .yellow)
            RibbonBanner(text: "Correct!", style: .green)
            RibbonBanner(text: "Try Again!", style: .pink)
            HStack(alignment: .center, spacing: FBSpace.xs) {
                MascotView(pose: .magnifier, size: 120)
                SpeechBubble(text: "Look carefully! Can you find the matching object?", tail: .left)
            }
        }
    }

    private var hud: some View {
        VStack(spacing: FBSpace.m) {
            HStack {
                CircleIconButton(icon: .pause) {}
                Spacer()
                RoundCounter(current: 3, total: 10)
            }
            HoneyProgressBar(progress: progress)
            Slider(value: $progress, in: 0...1)
                .tint(FBColor.amber)
                .accessibilityLabel("Preview progress")
            PromptPill(text: "Find the yellow star!")
            ScoreTimerBar(points: 60, seconds: 45)
        }
    }

    private var tiles: some View {
        let items: [Art] = [.shapeStar, .shapeHeart, .flowerPink]
        return VStack(spacing: FBSpace.s) {
            HStack(spacing: FBSpace.m) {
                ForEach(0..<3, id: \.self) { i in
                    AnswerTile(feedback: tileStates[i], size: 96, action: {
                        tileStates = [.none, .none, .none]
                        tileStates[i] = (i == 0) ? .correct : .wrong
                    }) {
                        AnyView(ArtImage(items[i]))
                    }
                    .accessibilityLabel(items[i].rawValue)
                }
            }
            Text("The star is the right answer here; the others show Try Again.")
                .font(FBFont.caption)
                .foregroundStyle(FBColor.brown.opacity(0.7))
        }
    }

    private var stars: some View {
        HStack(spacing: FBSpace.l) {
            ForEach(1...3, id: \.self) { n in
                StarRating(stars: n, size: 30)
            }
        }
    }

    private var toggles: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $sound) {
                Label("Sound Effects", systemImage: "speaker.wave.2.fill")
                    .font(FBFont.bodyLarge)
                    .foregroundStyle(FBColor.brown)
            }
            .toggleStyle(HoneyToggleStyle())
            Toggle(isOn: $music) {
                Label("Background Music", systemImage: "music.note")
                    .font(FBFont.bodyLarge)
                    .foregroundStyle(FBColor.brown)
            }
            .toggleStyle(HoneyToggleStyle())
        }
        .padding(.horizontal, FBSpace.m)
        .focusCard()
    }

    private var feedbackButtons: some View {
        HStack(spacing: FBSpace.m) {
            Button("Correct") { withAnimation { feedback = .correct } }
                .buttonStyle(.honey(.positive))
            Button("Try Again") { withAnimation { feedback = .tryAgain } }
                .buttonStyle(.honey(.secondary))
        }
    }

    private var mascotGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: FBSpace.s)], spacing: FBSpace.s) {
            ForEach(MascotPose.allCases) { pose in
                VStack(spacing: 2) {
                    MascotView(pose: pose, size: 90)
                    Text(pose.rawValue)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(FBColor.brown)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }

    private var headGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: FBSpace.s)], spacing: FBSpace.s) {
            ForEach(MascotHead.allCases) { head in
                ArtImage(head, width: 56, height: 56)
            }
        }
    }

    private var artGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: FBSpace.s)], spacing: FBSpace.s) {
            ForEach(Art.allCases) { art in
                VStack(spacing: 2) {
                    ArtImage(art, width: 64, height: 64)
                    Text(art.rawValue)
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .foregroundStyle(FBColor.brown)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
        }
    }

    // MARK: Helpers

    private struct Swatch: Identifiable {
        let name: String
        let color: Color
        let hex: String
        var id: String { name }
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: FBSpace.m) {
            Text(title)
                .font(FBFont.heading)
                .foregroundStyle(FBColor.brown)
                .accessibilityAddTraits(.isHeader)
            content()
                .frame(maxWidth: .infinity)
        }
        .padding(FBSpace.m)
        .focusCard(fill: FBColor.white.opacity(0.55), edge: FBColor.creamEdge)
    }
}

#Preview("Gallery") {
    DesignGalleryView()
}
