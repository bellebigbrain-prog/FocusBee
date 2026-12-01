import SwiftUI

/// 06 Gameplay – Nectar Trail. A honeycomb board: gold tiles are the trail,
/// green tiles are where the bee has been, the flower is the goal.
struct NectarTrailView: View {
    @State private var model = NectarTrailModel()

    var body: some View {
        GameScaffold(session: model.session,
                     onFeedbackDismissed: { model.feedbackDismissed() },
                     onRestart: { model.restart() }) {
            VStack(spacing: FBSpace.m) {
                PromptPill(text: model.reachedFlower ? "Yummy nectar!" : "Help FocusBee reach the flower!")
                HoneycombBoardView(model: model)
                    .id("board-\(model.session.roundIndex)")
                    .transition(.opacity)
                    .padding(.horizontal, FBSpace.m)
            }
            .animation(.easeInOut(duration: 0.3), value: model.session.roundIndex)
        }
    }
}

/// Draws the honeycomb and turns taps / drags into tile touches.
struct HoneycombBoardView: View {
    let model: NectarTrailModel

    @State private var lastDragCell: HexCell? = nil
    @State private var dragMoved = false

    private let sqrt3 = CGFloat(3).squareRoot()

    var body: some View {
        GeometryReader { geo in
            let layout = Layout(size: geo.size, sqrt3: sqrt3)

            ZStack(alignment: .topLeading) {
                ForEach(HexGrid.allCells, id: \.self) { cell in
                    tile(cell, layout: layout)
                }

                // Flower on the last tile
                ArtImage(.flowerPink, width: layout.tileWidth * 0.62)
                    .position(layout.center(of: model.board.flower))
                    .allowsHitTesting(false)

                // The bee
                ArtImage(.happy, width: layout.tileWidth * 0.66)
                    .modifier(ShakeEffect(amount: 6, animatableData: CGFloat(model.nudges)))
                    .position(layout.center(of: model.beeCell))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: model.position)
                    .animation(.linear(duration: 0.35), value: model.nudges)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard let cell = layout.cell(at: value.location) else { return }
                        if value.translation.width.magnitude > 8 || value.translation.height.magnitude > 8 {
                            dragMoved = true
                        }
                        if cell != lastDragCell {
                            lastDragCell = cell
                            if dragMoved { model.touch(cell, dragging: true) }
                        }
                    }
                    .onEnded { value in
                        // A short press without moving is a tap.
                        if !dragMoved, let cell = layout.cell(at: value.location) {
                            model.touch(cell)
                        }
                        lastDragCell = nil
                        dragMoved = false
                    }
            )
        }
    }

    // MARK: Tiles

    @ViewBuilder
    private func tile(_ cell: HexCell, layout: Layout) -> some View {
        let art = tileArt(cell)
        let onTrail = model.board.trail.contains(cell)
        ArtImage(art, width: layout.tileWidth * 0.97, height: layout.tileHeight * 0.97)
            .opacity(onTrail ? 1 : 0.4)
            .position(layout.center(of: cell))
            .accessibilityElement()
            .accessibilityLabel(accessibilityName(cell))
            .accessibilityAddTraits(onTrail ? .isButton : [])
            .accessibilityAction { model.touch(cell) }
            .accessibilityHidden(!onTrail)
    }

    private func tileArt(_ cell: HexCell) -> Art {
        if cell == model.wrongCell { return .hexPink }
        if model.visited.contains(cell) { return .hexGreen }
        if model.board.trail.contains(cell) { return .hexGold }
        return .hexCream
    }

    private func accessibilityName(_ cell: HexCell) -> String {
        if cell == model.beeCell { return "FocusBee is here" }
        if cell == model.board.flower { return "Flower" }
        if model.visited.contains(cell) { return "Visited tile" }
        if HexGrid.areNeighbours(cell, model.beeCell) { return "Honey tile next to the bee" }
        return "Honey tile"
    }

    // MARK: Geometry

    /// Positions of the pointy-top hexagons, fitted and centred in the space available.
    struct Layout {
        let radius: CGFloat
        let originX: CGFloat
        let originY: CGFloat
        let sqrt3: CGFloat

        init(size: CGSize, sqrt3: CGFloat) {
            self.sqrt3 = sqrt3
            let cols = CGFloat(HexGrid.cols), rows = CGFloat(HexGrid.rows)
            let byWidth = size.width / ((cols + 0.5) * sqrt3)
            let byHeight = size.height / ((rows - 1) * 1.5 + 2)
            let r = max(8, min(byWidth, byHeight))
            radius = r
            let gridWidth = (cols + 0.5) * sqrt3 * r
            let gridHeight = ((rows - 1) * 1.5 + 2) * r
            originX = (size.width - gridWidth) / 2
            originY = (size.height - gridHeight) / 2
        }

        var tileWidth: CGFloat { sqrt3 * radius }
        var tileHeight: CGFloat { 2 * radius }

        func center(of cell: HexCell) -> CGPoint {
            let shift: CGFloat = cell.row % 2 == 1 ? tileWidth / 2 : 0
            return CGPoint(x: originX + tileWidth / 2 + CGFloat(cell.col) * tileWidth + shift,
                           y: originY + radius + CGFloat(cell.row) * 1.5 * radius)
        }

        /// The tile under a point, if the point is inside one.
        func cell(at point: CGPoint) -> HexCell? {
            var best: HexCell? = nil
            var bestDistance = CGFloat.greatestFiniteMagnitude
            for cell in HexGrid.allCells {
                let c = center(of: cell)
                let d = hypot(c.x - point.x, c.y - point.y)
                if d < bestDistance { bestDistance = d; best = cell }
            }
            return bestDistance <= radius ? best : nil
        }
    }
}

#Preview {
    NavigationStack { NectarTrailView() }
        .environment(Router())
        .environment(ProgressStore())
}
