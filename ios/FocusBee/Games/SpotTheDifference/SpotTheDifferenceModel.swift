import CoreGraphics
import Observation

// MARK: - Picture data

/// One piece of artwork placed in a picture.
struct PictureProp: Equatable {
    /// Asset name of one of Belle's images.
    let asset: String
    /// Centre, as a fraction of the picture's width / height.
    let x: CGFloat
    let y: CGFloat
    /// Width as a fraction of the picture's width.
    let width: CGFloat
    let flipped: Bool

    func with(asset: String? = nil, flipped: Bool? = nil) -> PictureProp {
        PictureProp(asset: asset ?? self.asset, x: x, y: y, width: width, flipped: flipped ?? self.flipped)
    }
}

/// One possible change between the left and right picture.
struct PictureDifference: Equatable, Identifiable {
    enum Kind: Equatable {
        case missing                  // the object isn't in the right picture
        case extra                    // an object only in the right picture
        case flipped                  // the object faces the other way
        case bigger                   // the object is bigger
        case swapped(to: String)      // a different object in the same place
    }

    let id: Int
    let kind: Kind
    /// The changed prop (nil for `.extra`).
    let propIndex: Int?
    /// The added prop (only for `.extra`).
    let extra: PictureProp?

    /// Where the difference is, for tapping and for the found circle.
    func anchor(in picture: DifferencePicture) -> PictureProp {
        if let extra { return extra }
        return picture.props[propIndex ?? 0]
    }

    var scale: CGFloat { kind == .bigger ? 1.35 : 1 }
}

/// A picture pair: the props are the left picture; the right picture is the
/// same with 5 of the `differences` applied. The mascot is never changed.
struct DifferencePicture: Equatable {
    let name: String
    let horizon: CGFloat
    let props: [PictureProp]
    let differences: [PictureDifference]

    static let aspectRatio: CGFloat = 3.0 / 4.0
}

/// A prop ready to draw, with its size multiplier.
struct DrawnProp: Identifiable {
    let id: String
    let prop: PictureProp
    let scale: CGFloat
}

// MARK: - Game model

/// Spot the Difference (Visual Comparison): find the 5 changes between two pictures.
///
/// Each game picks one picture pair and 5 of its 9 checked differences at
/// random. Tapping a difference in either picture circles it in both
/// (Correct); tapping anywhere else is Try Again, and the next difference
/// found then scores 0 (approved rule Q3).
@Observable
final class SpotTheDifferenceModel {

    static let differencesPerGame = 5

    let session: GameSession
    private(set) var picture: DifferencePicture
    private(set) var active: [PictureDifference]
    private(set) var found: Set<Int> = []

    init() {
        session = GameSession(game: .spotTheDifference, totalRounds: Self.differencesPerGame)
        let pick = Self.pick()
        picture = pick.picture
        active = pick.differences
    }

    var foundCount: Int { found.count }
    var remaining: Int { active.count - found.count }

    var prompt: String {
        switch remaining {
        case 0:  return "You found them all!"
        case 1:  return "Find the last difference!"
        default: return "Find \(remaining) differences!"
        }
    }

    // MARK: What to draw

    var leftProps: [DrawnProp] {
        picture.props.enumerated().map { DrawnProp(id: "p\($0.offset)", prop: $0.element, scale: 1) }
    }

    var rightProps: [DrawnProp] {
        var drawn: [DrawnProp] = []
        for (index, prop) in picture.props.enumerated() {
            var shown = prop
            var scale: CGFloat = 1
            if let change = active.first(where: { $0.propIndex == index }) {
                switch change.kind {
                case .missing:            continue
                case .flipped:            shown = prop.with(flipped: !prop.flipped)
                case .bigger:             scale = change.scale
                case .swapped(let asset): shown = prop.with(asset: asset)
                case .extra:              break
                }
            }
            drawn.append(DrawnProp(id: "p\(index)", prop: shown, scale: scale))
        }
        for change in active where change.kind == .extra {
            if let extra = change.extra {
                drawn.append(DrawnProp(id: "x\(change.id)", prop: extra, scale: 1))
            }
        }
        return drawn
    }

    /// Circles for the differences already found.
    var foundMarkers: [DrawnProp] {
        active.filter { found.contains($0.id) }.map {
            DrawnProp(id: "m\($0.id)", prop: $0.anchor(in: picture), scale: $0.scale)
        }
    }

    /// Radius of a difference's tap area / circle, in points.
    static func radius(for prop: PictureProp, scale: CGFloat, pictureWidth: CGFloat) -> CGFloat {
        max(prop.width * pictureWidth * scale * 0.62, 26)
    }

    // MARK: Taps

    /// A tap in either picture. `point` is in the picture's own coordinates.
    func tap(at point: CGPoint, pictureSize: CGSize) {
        guard session.canInteract else { return }

        func distance(to change: PictureDifference) -> CGFloat {
            let prop = change.anchor(in: picture)
            let dx = prop.x * pictureSize.width - point.x
            let dy = prop.y * pictureSize.height - point.y
            return (dx * dx + dy * dy).squareRoot()
        }
        func hits(_ change: PictureDifference) -> Bool {
            distance(to: change) <= Self.radius(for: change.anchor(in: picture),
                                                scale: change.scale,
                                                pictureWidth: pictureSize.width)
        }

        // The closest difference under the finger (two can be near each other).
        let closest = active.filter(hits).min { distance(to: $0) < distance(to: $1) }

        // Tapping a difference that's already circled does nothing.
        if let closest, found.contains(closest.id) { return }

        if let change = closest {
            found.insert(change.id)
            Haptics.correct()
            session.registerAnswer(correct: true)
        } else {
            Haptics.tryAgain()
            session.registerAnswer(correct: false)
        }
    }

    func feedbackDismissed() {
        session.feedbackDismissed()
    }

    /// Restart / Replay: new picture pair and new differences.
    func restart() {
        let pick = Self.pick()
        picture = pick.picture
        active = pick.differences
        found = []
        session.reset()
    }

    private struct Pick {
        let picture: DifferencePicture
        let differences: [PictureDifference]
    }

    private static func pick() -> Pick {
        let picture = DifferencePicture.all.randomElement() ?? DifferencePicture.garden
        let chosen = Array(picture.differences.shuffled().prefix(differencesPerGame))
        return Pick(picture: picture, differences: chosen)
    }
}
