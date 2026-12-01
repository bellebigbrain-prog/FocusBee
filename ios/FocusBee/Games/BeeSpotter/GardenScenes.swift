import CoreGraphics

// Generated from the checked scene layouts (see Stage 5b notes).
// x, y = centre as a fraction of the scene; width = fraction of scene width.
// A prop covers every hiding spot whose layer is lower than its own.

extension GardenScene {
    static let all: [GardenScene] = [meadow, pond]

    static let meadow = GardenScene(
        name: "Flower Meadow",
        horizon: 0.3,
        props: [
            SceneProp(art: .beehive, x: 0.17, y: 0.1, width: 0.3, layer: 1, flipped: false),
            SceneProp(art: .bushSmall, x: 0.8, y: 0.33, width: 0.34, layer: 1, flipped: false),
            SceneProp(art: .bushLarge, x: 0.28, y: 0.36, width: 0.52, layer: 1, flipped: false),
            SceneProp(art: .stump, x: 0.62, y: 0.4, width: 0.22, layer: 2, flipped: false),
            SceneProp(art: .bushWhiteFlowers, x: 0.24, y: 0.55, width: 0.56, layer: 2, flipped: false),
            SceneProp(art: .bushPinkFlowers, x: 0.78, y: 0.56, width: 0.46, layer: 2, flipped: false),
            SceneProp(art: .rockBig, x: 0.52, y: 0.66, width: 0.22, layer: 3, flipped: false),
            SceneProp(art: .mushroomRed, x: 0.9, y: 0.7, width: 0.16, layer: 3, flipped: false),
            SceneProp(art: .flowerPinkStem, x: 0.08, y: 0.66, width: 0.12, layer: 3, flipped: false),
            SceneProp(art: .bushDaisy, x: 0.22, y: 0.84, width: 0.5, layer: 4, flipped: false),
            SceneProp(art: .bushLarge, x: 0.76, y: 0.86, width: 0.56, layer: 4, flipped: true),
            SceneProp(art: .grassTuft2, x: 0.5, y: 0.9, width: 0.16, layer: 4, flipped: false),
            SceneProp(art: .flowerDaisyStem, x: 0.95, y: 0.78, width: 0.12, layer: 4, flipped: false),
        ],
        spots: [
            HidingSpot(x: 0.265, y: 0.14, size: 0.085, layer: 0, tilt: -12),
            HidingSpot(x: 0.13, y: 0.3, size: 0.08, layer: 0, tilt: 8),
            HidingSpot(x: 0.86, y: 0.275, size: 0.075, layer: 0, tilt: -6),
            HidingSpot(x: 0.6, y: 0.362, size: 0.08, layer: 1, tilt: 10),
            HidingSpot(x: 0.4, y: 0.498, size: 0.085, layer: 1, tilt: -8),
            HidingSpot(x: 0.7, y: 0.497, size: 0.08, layer: 1, tilt: 6),
            HidingSpot(x: 0.43, y: 0.625, size: 0.08, layer: 2, tilt: -10),
            HidingSpot(x: 0.1, y: 0.772, size: 0.085, layer: 3, tilt: 12),
            HidingSpot(x: 0.62, y: 0.785, size: 0.085, layer: 3, tilt: -6),
        ]
    )

    static let pond = GardenScene(
        name: "Lily Pond",
        horizon: 0.28,
        props: [
            SceneProp(art: .branchLeaves, x: 0.86, y: 0.08, width: 0.3, layer: 1, flipped: true),
            SceneProp(art: .bushDaisy, x: 0.2, y: 0.31, width: 0.44, layer: 1, flipped: false),
            SceneProp(art: .bushSmall, x: 0.7, y: 0.32, width: 0.36, layer: 1, flipped: false),
            SceneProp(art: .log, x: 0.3, y: 0.47, width: 0.42, layer: 2, flipped: false),
            SceneProp(art: .signYellow, x: 0.82, y: 0.46, width: 0.24, layer: 2, flipped: false),
            SceneProp(art: .pond, x: 0.55, y: 0.62, width: 0.5, layer: 2, flipped: false),
            SceneProp(art: .mushroomOrange, x: 0.14, y: 0.62, width: 0.15, layer: 3, flipped: false),
            SceneProp(art: .rocksPair, x: 0.88, y: 0.66, width: 0.22, layer: 3, flipped: false),
            SceneProp(art: .bushPinkFlowers, x: 0.24, y: 0.85, width: 0.54, layer: 4, flipped: false),
            SceneProp(art: .bushWhiteFlowers, x: 0.78, y: 0.86, width: 0.5, layer: 4, flipped: true),
            SceneProp(art: .grassTuft1, x: 0.52, y: 0.91, width: 0.14, layer: 4, flipped: false),
        ],
        spots: [
            HidingSpot(x: 0.84, y: 0.08, size: 0.075, layer: 0, tilt: 10),
            HidingSpot(x: 0.1, y: 0.248, size: 0.08, layer: 0, tilt: -8),
            HidingSpot(x: 0.79, y: 0.262, size: 0.075, layer: 0, tilt: 6),
            HidingSpot(x: 0.42, y: 0.398, size: 0.08, layer: 1, tilt: -6),
            HidingSpot(x: 0.91, y: 0.398, size: 0.075, layer: 1, tilt: 8),
            HidingSpot(x: 0.635, y: 0.548, size: 0.08, layer: 1, tilt: -10),
            HidingSpot(x: 0.07, y: 0.585, size: 0.075, layer: 2, tilt: 6),
            HidingSpot(x: 0.37, y: 0.78, size: 0.085, layer: 3, tilt: -8),
            HidingSpot(x: 0.65, y: 0.805, size: 0.085, layer: 3, tilt: 10),
        ]
    )

}
