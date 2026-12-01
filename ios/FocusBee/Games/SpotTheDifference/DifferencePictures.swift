import CoreGraphics

// Generated from the checked picture layouts. Each game uses 5 of the 9 differences.
// The mascot (first prop) is never changed.

extension DifferencePicture {
    static let all: [DifferencePicture] = [garden, pond]

    static let garden = DifferencePicture(
        name: "Bee's Garden",
        horizon: 0.3,
        props: [
            PictureProp(asset: "bee_laughing", x: 0.5, y: 0.5, width: 0.46, flipped: false),
            PictureProp(asset: "beehive", x: 0.2, y: 0.12, width: 0.28, flipped: false),
            PictureProp(asset: "bush_small", x: 0.8, y: 0.33, width: 0.28, flipped: false),
            PictureProp(asset: "clover", x: 0.1, y: 0.4, width: 0.13, flipped: false),
            PictureProp(asset: "flower_pinkStem", x: 0.14, y: 0.66, width: 0.18, flipped: false),
            PictureProp(asset: "flower_daisyStem", x: 0.86, y: 0.66, width: 0.18, flipped: false),
            PictureProp(asset: "mushroom_red", x: 0.2, y: 0.88, width: 0.2, flipped: false),
            PictureProp(asset: "apple", x: 0.5, y: 0.88, width: 0.13, flipped: false),
            PictureProp(asset: "grass_tuft1", x: 0.82, y: 0.89, width: 0.16, flipped: false),
        ],
        differences: [
            PictureDifference(id: 0, kind: .missing, propIndex: 1, extra: nil),
            PictureDifference(id: 1, kind: .bigger, propIndex: 2, extra: nil),
            PictureDifference(id: 2, kind: .missing, propIndex: 3, extra: nil),
            PictureDifference(id: 3, kind: .swapped(to: "flower_daisyStem"), propIndex: 4, extra: nil),
            PictureDifference(id: 4, kind: .flipped, propIndex: 5, extra: nil),
            PictureDifference(id: 5, kind: .swapped(to: "mushroom_orange"), propIndex: 6, extra: nil),
            PictureDifference(id: 6, kind: .missing, propIndex: 7, extra: nil),
            PictureDifference(id: 7, kind: .extra, propIndex: nil, extra: PictureProp(asset: "sparkle", x: 0.84, y: 0.11, width: 0.12, flipped: false)),
            PictureDifference(id: 8, kind: .extra, propIndex: nil, extra: PictureProp(asset: "honey_jar", x: 0.64, y: 0.89, width: 0.12, flipped: false)),
        ]
    )

    static let pond = DifferencePicture(
        name: "Lily Pond Picnic",
        horizon: 0.28,
        props: [
            PictureProp(asset: "bee_love", x: 0.5, y: 0.44, width: 0.44, flipped: false),
            PictureProp(asset: "daisy", x: 0.12, y: 0.12, width: 0.13, flipped: false),
            PictureProp(asset: "leaves_sprig", x: 0.86, y: 0.14, width: 0.18, flipped: false),
            PictureProp(asset: "sign_yellow", x: 0.15, y: 0.42, width: 0.22, flipped: false),
            PictureProp(asset: "rocks_pair", x: 0.86, y: 0.48, width: 0.2, flipped: false),
            PictureProp(asset: "mushroom_orange", x: 0.12, y: 0.66, width: 0.15, flipped: false),
            PictureProp(asset: "pond", x: 0.52, y: 0.8, width: 0.56, flipped: false),
            PictureProp(asset: "grass_tuft2", x: 0.12, y: 0.9, width: 0.16, flipped: false),
            PictureProp(asset: "flower_pink", x: 0.9, y: 0.88, width: 0.12, flipped: false),
        ],
        differences: [
            PictureDifference(id: 0, kind: .swapped(to: "flower_pink"), propIndex: 1, extra: nil),
            PictureDifference(id: 1, kind: .bigger, propIndex: 2, extra: nil),
            PictureDifference(id: 2, kind: .flipped, propIndex: 3, extra: nil),
            PictureDifference(id: 3, kind: .missing, propIndex: 4, extra: nil),
            PictureDifference(id: 4, kind: .swapped(to: "mushroom_red"), propIndex: 5, extra: nil),
            PictureDifference(id: 5, kind: .missing, propIndex: 7, extra: nil),
            PictureDifference(id: 6, kind: .swapped(to: "daisy"), propIndex: 8, extra: nil),
            PictureDifference(id: 7, kind: .extra, propIndex: nil, extra: PictureProp(asset: "clover", x: 0.88, y: 0.68, width: 0.11, flipped: false)),
            PictureDifference(id: 8, kind: .extra, propIndex: nil, extra: PictureProp(asset: "apple", x: 0.33, y: 0.2, width: 0.11, flipped: false)),
        ]
    )

}
