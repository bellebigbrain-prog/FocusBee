import SwiftUI

/// 08 Your Journey – the honeycomb path through Easy, Medium and Hard.
/// Finished modes have a tick, locked ones a padlock, and a little bee head
/// marks the mode the child is on now.
struct YourJourneyView: View {
    /// S5 Progress Map: opened from Settings, so it has a back button
    /// instead of the home button.
    var isProgressMap: Bool = false

    @Environment(Router.self) private var router
    @Environment(ProgressStore.self) private var progress

    /// Where each tile sits, as a fraction of the map area (zig-zag like the blueprint).
    private func anchor(_ d: Difficulty) -> UnitPoint {
        switch d {
        case .easy:   return UnitPoint(x: 0.64, y: 0.15)
        case .medium: return UnitPoint(x: 0.32, y: 0.50)
        case .hard:   return UnitPoint(x: 0.66, y: 0.85)
        }
    }

    var body: some View {
        FBScreen {
            VStack(spacing: FBSpace.s) {
                ScreenHeader(title: "Your Journey", icon: isProgressMap ? .back : .home) {
                    if isProgressMap { router.pop() } else { router.popToRoot() }
                }

                GeometryReader { geo in
                    let size = geo.size
                    let tile = min(size.width * 0.34, size.height * 0.27, 170)

                    ZStack {
                        trail(in: size)

                        ForEach(Difficulty.allCases) { d in
                            JourneyTile(difficulty: d,
                                        isUnlocked: progress.isUnlocked(d),
                                        isCompleted: progress.isCompleted(d),
                                        isCurrent: progress.currentMode == d && !progress.isCompleted(d),
                                        size: tile) {
                                router.push(.gameSelection(d))
                            }
                            .position(x: anchor(d).x * size.width, y: anchor(d).y * size.height)
                        }
                    }
                }
                .frame(maxHeight: 560)
                .padding(.horizontal, FBSpace.m)

                Text(summary)
                    .font(FBFont.bodyLarge)
                    .foregroundStyle(FBColor.brown)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, FBSpace.l)
                    .padding(.bottom, 100)
            }
        }
    }

    /// Dashed trail linking the three tiles.
    private func trail(in size: CGSize) -> some View {
        let p = { (d: Difficulty) in CGPoint(x: anchor(d).x * size.width, y: anchor(d).y * size.height) }
        return Path { path in
            path.move(to: p(.easy))
            path.addQuadCurve(to: p(.medium),
                              control: CGPoint(x: size.width * 0.95, y: size.height * 0.40))
            path.addQuadCurve(to: p(.hard),
                              control: CGPoint(x: size.width * 0.02, y: size.height * 0.80))
        }
        .stroke(FBColor.amber, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [2, 12]))
        .accessibilityHidden(true)
    }

    private var summary: String {
        if progress.isCompleted(.hard) { return "You finished every mode. You're a FocusBee star!" }
        switch progress.currentMode {
        case .easy:   return "Start with the Easy games!"
        case .medium: return "Easy done! Keep going in Medium."
        case .hard:   return "Medium done! Hard mode is open."
        }
    }
}

/// One hexagon tile on the journey map.
private struct JourneyTile: View {
    let difficulty: Difficulty
    let isUnlocked: Bool
    let isCompleted: Bool
    let isCurrent: Bool
    let size: CGFloat
    let action: () -> Void

    private var hexArt: Art {
        switch difficulty {
        case .easy:   return .hexGold
        case .medium: return .hexGreen
        case .hard:   return .hexPink
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                ArtImage(hexArt, width: size, height: size)
                VStack(spacing: 0) {
                    ArtImage(difficulty.icon, width: size * 0.34, height: size * 0.34)
                    Text(difficulty.title)
                        .font(FBFont.display(size: size * 0.14, relativeTo: .headline))
                        .foregroundStyle(FBColor.brown)
                }
            }
            .opacity(isUnlocked ? 1 : 0.75)
            .overlay(alignment: .topTrailing) { badge }
            .overlay(alignment: .leading) {
                if isCurrent {
                    ArtImage(.happy, width: size * 0.32, height: size * 0.32)
                        .offset(x: -size * 0.28)
                }
            }
        }
        .buttonStyle(PressDownStyle())
        .disabled(!isUnlocked)
        .accessibilityLabel("\(difficulty.title) mode")
        .accessibilityValue(isCompleted ? "Completed" : (isUnlocked ? "Unlocked" : "Locked"))
    }

    @ViewBuilder
    private var badge: some View {
        if isCompleted {
            Image(systemName: "checkmark")
                .font(.system(size: size * 0.13, weight: .black, design: .rounded))
                .foregroundStyle(FBColor.white)
                .frame(width: size * 0.26, height: size * 0.26)
                .background(Circle().fill(FBColor.meadowGreen))
                .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 2))
        } else if !isUnlocked {
            Image(systemName: "lock.fill")
                .font(.system(size: size * 0.12, weight: .bold, design: .rounded))
                .foregroundStyle(FBColor.brown)
                .frame(width: size * 0.26, height: size * 0.26)
                .background(Circle().fill(FBColor.honeyGold))
                .overlay(Circle().strokeBorder(FBColor.brown, lineWidth: 2))
        }
    }
}

#Preview {
    NavigationStack { YourJourneyView() }
        .environment(Router())
        .environment(ProgressStore())
}
