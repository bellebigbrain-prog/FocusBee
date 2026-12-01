import Foundation

/// The shapes in Belle's asset sheet.
enum ShapeKind: String, CaseIterable {
    case star, heart, circle, triangle, square, hexagon, leaf
}

/// Colours taken from Belle's own artwork (star, triangle, heart, circle,
/// leaf and the purple honeycomb tile).
enum ShapeColour: String, CaseIterable {
    case yellow, orange, pink, blue, green, purple
}

/// One shape in one colour, e.g. a blue triangle.
/// Images are Belle's shapes recoloured with her own colours
/// (Assets › GamePieces › MatchShapes), outlines untouched.
struct ShapeOption: Hashable, Identifiable {
    let kind: ShapeKind
    let colour: ShapeColour

    var id: String { assetName }
    var assetName: String { "match_\(kind.rawValue)_\(colour.rawValue)" }
    /// Spoken by VoiceOver: "blue triangle".
    var name: String { "\(colour.rawValue) \(kind.rawValue)" }

    static let all: [ShapeOption] = ShapeKind.allCases.flatMap { kind in
        ShapeColour.allCases.map { ShapeOption(kind: kind, colour: $0) }
    }
}

/// One round: the example and the three options (exactly one identical to it).
struct ShapeRound: Equatable {
    let example: ShapeOption
    let options: [ShapeOption]
}

/// Builds the rounds for Match the Shape (Shape Recognition).
///
/// The matching option has the same shape AND the same colour as the example.
///  • Rounds 1–3: the two other options differ in both shape and colour.
///  • Rounds 4–7: one option is the same shape in a different colour.
///  • Rounds 8–10: one is the same shape in a different colour and one is a
///    different shape in the same colour, so the child must check both.
enum MatchTheShapeEngine {

    static let optionsPerRound = 3

    enum Stage { case easy, sameShape, both }

    static func stage(forRound index: Int) -> Stage {
        switch index {
        case 0..<3: return .easy
        case 3..<7: return .sameShape
        default:    return .both
        }
    }

    static func makeRounds(count: Int) -> [ShapeRound] {
        var rng = SystemRandomNumberGenerator()
        return makeRounds(count: count, using: &rng)
    }

    static func makeRounds<G: RandomNumberGenerator>(count: Int, using rng: inout G) -> [ShapeRound] {
        var rounds: [ShapeRound] = []
        var previous: ShapeOption? = nil

        for index in 0..<count {
            // A new example each round, never the same as the one before.
            let example = ShapeOption.all.filter { $0 != previous }.randomElement(using: &rng)!
            previous = example

            let others = ShapeOption.all.filter { $0 != example }
            let sameShape = others.filter { $0.kind == example.kind }.shuffled(using: &rng)
            let sameColour = others.filter { $0.colour == example.colour }.shuffled(using: &rng)
            let different = others.filter { $0.kind != example.kind && $0.colour != example.colour }
                .shuffled(using: &rng)

            var distractors: [ShapeOption] = []
            switch stage(forRound: index) {
            case .easy:
                distractors = Array(different.prefix(2))
            case .sameShape:
                distractors = [sameShape[0], different[0]]
            case .both:
                distractors = [sameShape[0], sameColour[0]]
            }

            let options = (distractors + [example]).shuffled(using: &rng)
            rounds.append(ShapeRound(example: example, options: options))
        }
        return rounds
    }
}
