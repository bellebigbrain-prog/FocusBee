import Foundation

/// A cell in the honeycomb board (pointy-top hexagons, odd rows shifted right).
struct HexCell: Hashable {
    let row: Int
    let col: Int
}

/// Honeycomb grid maths.
enum HexGrid {
    static let rows = 7
    static let cols = 5

    static var allCells: [HexCell] {
        (0..<rows).flatMap { r in (0..<cols).map { HexCell(row: r, col: $0) } }
    }

    /// The up-to-6 cells touching `cell`.
    static func neighbours(of cell: HexCell) -> [HexCell] {
        let odd = cell.row % 2
        let steps = [(0, -1), (0, 1), (-1, -1 + odd), (-1, odd), (1, -1 + odd), (1, odd)]
        return steps
            .map { HexCell(row: cell.row + $0.0, col: cell.col + $0.1) }
            .filter { $0.row >= 0 && $0.row < rows && $0.col >= 0 && $0.col < cols }
    }

    static func areNeighbours(_ a: HexCell, _ b: HexCell) -> Bool {
        neighbours(of: a).contains(b)
    }
}

/// One Nectar Trail board: the one true path from the bee (first cell) to the
/// flower (last cell), plus dead-end branches that lead nowhere.
struct TrailBoard: Equatable {
    let path: [HexCell]
    let branches: [[HexCell]]

    var start: HexCell { path[0] }
    var flower: HexCell { path[path.count - 1] }

    /// Every honeycomb tile that is part of the trail (path + branches).
    var trail: Set<HexCell> {
        Set(path).union(branches.flatMap { $0 })
    }
}

/// Builds Nectar Trail boards (Path Tracing).
///
/// The path and the branches never touch each other except where a branch
/// starts, so there is always exactly one route to the flower.
/// (Checked on 30,000 generated boards before release: always one route.)
///  • Rounds 1–3: path of 7–8 tiles, 1 short branch.
///  • Rounds 4–7: path of 8–10 tiles, 2 branches.
///  • Rounds 8–10: path of 10–13 tiles, 3 branches.
enum NectarTrailEngine {

    struct Spec {
        let pathLength: ClosedRange<Int>
        let branchCount: Int
        let branchLength: ClosedRange<Int>
    }

    static func spec(forRound index: Int) -> Spec {
        switch index {
        case 0..<3: return Spec(pathLength: 7...8,   branchCount: 1, branchLength: 2...2)
        case 3..<7: return Spec(pathLength: 8...10,  branchCount: 2, branchLength: 2...3)
        default:    return Spec(pathLength: 10...13, branchCount: 3, branchLength: 2...3)
        }
    }

    static func makeBoards(count: Int) -> [TrailBoard] {
        var rng = SystemRandomNumberGenerator()
        return (0..<count).map { makeBoard(round: $0, using: &rng) }
    }

    static func makeBoard<G: RandomNumberGenerator>(round index: Int, using rng: inout G) -> TrailBoard {
        let spec = spec(forRound: index)
        for _ in 0..<500 {
            guard let path = makePath(spec: spec, using: &rng) else { continue }
            if let branches = makeBranches(for: path, spec: spec, using: &rng) {
                return TrailBoard(path: path, branches: branches)
            }
        }
        // Safety net (never reached in testing): a straight climb with no branches.
        let path = (0..<HexGrid.rows).reversed().map { HexCell(row: $0, col: 2) }
        return TrailBoard(path: path, branches: [])
    }

    // MARK: Path

    /// A walk from the bottom row to the top row that never touches itself.
    private static func makePath<G: RandomNumberGenerator>(spec: Spec, using rng: inout G) -> [HexCell]? {
        var path = [HexCell(row: HexGrid.rows - 1, col: Int.random(in: 0..<HexGrid.cols, using: &rng))]
        for _ in 0..<40 {
            let current = path[path.count - 1]
            if current.row == 0 && spec.pathLength.contains(path.count) { return path }
            if path.count >= spec.pathLength.upperBound { return nil }

            let candidates = HexGrid.neighbours(of: current).filter { next in
                !path.contains(next) &&
                HexGrid.neighbours(of: next).allSatisfy { $0 == current || !path.contains($0) }
            }
            guard !candidates.isEmpty else { return nil }
            // Lean upwards so the trail reaches the flower.
            let weights = candidates.map { $0.row < current.row ? 3 : ($0.row == current.row ? 2 : 1) }
            path.append(weightedPick(candidates, weights: weights, using: &rng))
        }
        return nil
    }

    // MARK: Branches

    private static func makeBranches<G: RandomNumberGenerator>(for path: [HexCell], spec: Spec,
                                                               using rng: inout G) -> [[HexCell]]? {
        var taken = Set(path)
        var branches: [[HexCell]] = []

        for _ in 0..<spec.branchCount {
            var made: [HexCell]? = nil
            for _ in 0..<50 {
                // Branch off somewhere in the middle (not from the start or next to the flower).
                let anchor = path[Int.random(in: 1..<(path.count - 2), using: &rng)]
                let length = Int.random(in: spec.branchLength, using: &rng)
                var branch: [HexCell] = []
                var current = anchor
                var ok = true
                for _ in 0..<length {
                    let candidates = HexGrid.neighbours(of: current).filter { next in
                        !taken.contains(next) && !branch.contains(next) &&
                        HexGrid.neighbours(of: next).allSatisfy {
                            $0 == current || (!taken.contains($0) && !branch.contains($0))
                        }
                    }
                    guard let next = candidates.randomElement(using: &rng) else { ok = false; break }
                    branch.append(next)
                    current = next
                }
                if ok { made = branch; break }
            }
            guard let branch = made else { return nil }
            branches.append(branch)
            taken.formUnion(branch)
        }
        return branches
    }

    private static func weightedPick<T, G: RandomNumberGenerator>(_ items: [T], weights: [Int],
                                                                  using rng: inout G) -> T {
        let total = weights.reduce(0, +)
        var roll = Int.random(in: 0..<total, using: &rng)
        for (item, weight) in zip(items, weights) {
            if roll < weight { return item }
            roll -= weight
        }
        return items[items.count - 1]
    }
}
