import Foundation

/// One object the child can be asked to find. Every object is one of
/// Belle's illustrations; `name` is what the prompt says.
struct TargetItem: Hashable, Identifiable {
    enum Kind { case shape, plant, food, mushroom, hive }

    let art: Art
    let name: String
    let colour: String
    let kind: Kind

    var id: String { art.rawValue }
}

/// One round: the object to find and the six objects on the board.
struct TargetRound: Equatable {
    let target: TargetItem
    /// Six choices, exactly one of which is the target.
    let choices: [TargetItem]
}

/// Builds the rounds for Find the Target (Object Discrimination).
///
/// Each round has the target plus five other objects. Some of those are
/// look-alikes: same colour (yellow star vs yellow square) or same kind
/// (pink flower vs white daisy). Early rounds have one look-alike and
/// later rounds up to three, so the game gets gradually harder.
enum FindTheTargetEngine {

    static let choicesPerRound = 6

    /// Every name is different, so a prompt can never match two objects.
    static let pool: [TargetItem] = [
        TargetItem(art: .shapeStar,      name: "yellow star",      colour: "yellow", kind: .shape),
        TargetItem(art: .shapeSquare,    name: "yellow square",    colour: "yellow", kind: .shape),
        TargetItem(art: .shapeHexagon,   name: "yellow hexagon",   colour: "yellow", kind: .shape),
        TargetItem(art: .shapeHeart,     name: "pink heart",       colour: "pink",   kind: .shape),
        TargetItem(art: .shapeCircle,    name: "blue circle",      colour: "blue",   kind: .shape),
        TargetItem(art: .shapeTriangle,  name: "orange triangle",  colour: "orange", kind: .shape),
        TargetItem(art: .shapeLeaf,      name: "green leaf",       colour: "green",  kind: .plant),
        TargetItem(art: .clover,         name: "green clover",     colour: "green",  kind: .plant),
        TargetItem(art: .flowerPink,     name: "pink flower",      colour: "pink",   kind: .plant),
        TargetItem(art: .daisy,          name: "white daisy",      colour: "white",  kind: .plant),
        TargetItem(art: .apple,          name: "red apple",        colour: "red",    kind: .food),
        TargetItem(art: .honeyJar,       name: "honey jar",        colour: "yellow", kind: .food),
        TargetItem(art: .mushroomRed,    name: "red mushroom",     colour: "red",    kind: .mushroom),
        TargetItem(art: .mushroomOrange, name: "orange mushroom",  colour: "orange", kind: .mushroom),
        TargetItem(art: .beehive,        name: "beehive",          colour: "yellow", kind: .hive),
    ]

    /// How many look-alikes a round gets (round index is 0-based).
    static func lookAlikes(forRound index: Int) -> Int {
        switch index {
        case 0..<3: return 1
        case 3..<7: return 2
        default:    return 3
        }
    }

    static func makeRounds(count: Int) -> [TargetRound] {
        var rng = SystemRandomNumberGenerator()
        return makeRounds(count: count, using: &rng)
    }

    static func makeRounds<G: RandomNumberGenerator>(count: Int, using rng: inout G) -> [TargetRound] {
        // A different target every round (the pool has more objects than rounds).
        let targets = pool.shuffled(using: &rng)
        var rounds: [TargetRound] = []

        for index in 0..<count {
            let target = targets[index % targets.count]
            let others = pool.filter { $0 != target }

            let similar = others
                .filter { $0.colour == target.colour || $0.kind == target.kind }
                .shuffled(using: &rng)
            var picked = Array(similar.prefix(lookAlikes(forRound: index)))

            let rest = others
                .filter { !picked.contains($0) }
                .shuffled(using: &rng)
            picked.append(contentsOf: rest.prefix(choicesPerRound - 1 - picked.count))

            let choices = (picked + [target]).shuffled(using: &rng)
            rounds.append(TargetRound(target: target, choices: choices))
        }
        return rounds
    }
}
