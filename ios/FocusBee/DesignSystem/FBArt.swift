import SwiftUI

// Typed names for every piece of Belle's artwork in Assets.xcassets.
// Using enums instead of loose strings means a typo can't silently show
// an empty image, and the gallery can list everything automatically.

/// Full-body mascot poses (PDF page 1).
enum MascotPose: String, CaseIterable, Identifiable {
    case laughing       = "bee_laughing"
    case starEyes       = "bee_starEyes"
    case surprised      = "bee_surprised"
    case confused       = "bee_confused"
    case love           = "bee_love"
    case crown          = "bee_crown"
    case shy            = "bee_shy"
    case nervous        = "bee_nervous"
    case restingSigh    = "bee_restingSigh"
    case singing        = "bee_singing"
    case lyingContent   = "bee_lyingContent"
    case peekGrass      = "bee_peekGrass"
    case focusedTablet  = "bee_focusedTablet"
    case magnifier      = "bee_magnifier"
    case holdingStar    = "bee_holdingStar"
    case clipboard      = "bee_clipboard"
    case sad            = "bee_sad"
    case angry          = "bee_angry"
    case sleepyZzz      = "bee_sleepyZzz"
    case cheering       = "bee_cheering"
    case bored          = "bee_bored"
    case determined     = "bee_determined"

    var id: String { rawValue }
    var image: Image { Image(rawValue) }
}

/// Head-only expressions (PDF page 3, bottom row).
enum MascotHead: String, CaseIterable, Identifiable {
    case happy     = "head_happy"
    case laughing  = "head_laughing"
    case starEyes  = "head_starEyes"
    case surprised = "head_surprised"
    case sad       = "head_sad"
    case angry     = "head_angry"
    case sleepy    = "head_sleepy"
    case worried   = "head_worried"

    var id: String { rawValue }
    var image: Image { Image(rawValue) }
}

/// Scenery, UI pieces and game pieces (PDF pages 2–4).
enum Art: String, CaseIterable, Identifiable {
    // Brand
    case logo              = "logo_focusbee"
    // UI
    case ribbonYellow      = "ribbon_yellow"
    case ribbonGreen       = "ribbon_green"
    case ribbonPink        = "ribbon_pink"
    case medal, crown, sparkle, burst
    // Game pieces – honeycomb
    case hexPink           = "hex_pink"
    case hexBlue           = "hex_blue"
    case hexGreen          = "hex_green"
    case hexPurple         = "hex_purple"
    case hexCream          = "hex_cream"
    case hexGold           = "hex_gold"
    // Game pieces – shapes
    case shapeStar         = "shape_star"
    case shapeHeart        = "shape_heart"
    case shapeCircle       = "shape_circle"
    case shapeTriangle     = "shape_triangle"
    case shapeSquare       = "shape_square"
    case shapeLeaf         = "shape_leaf"
    case shapeHexagon      = "shape_hexagon"
    // Scenery
    case bushSmall         = "bush_small"
    case bushLarge         = "bush_large"
    case bushDaisy         = "bush_daisy"
    case bushWhiteFlowers  = "bush_whiteFlowers"
    case bushPinkFlowers   = "bush_pinkFlowers"
    case grassLow          = "grass_low"
    case grassTuft1        = "grass_tuft1"
    case grassTuft2        = "grass_tuft2"
    case flowerDaisyStem   = "flower_daisyStem"
    case flowerPinkStem    = "flower_pinkStem"
    case flowerPink        = "flower_pink"
    case daisy, clover, apple, pond, log, stump, beehive
    case leafLight         = "leaf_light"
    case leafDark          = "leaf_dark"
    case leavesSprig       = "leaves_sprig"
    case branchLeaves      = "branch_leaves"
    case mushroomRed       = "mushroom_red"
    case mushroomOrange    = "mushroom_orange"
    case rockBig           = "rock_big"
    case rocksPair         = "rocks_pair"
    case signYellow        = "sign_yellow"
    case signOrange        = "sign_orange"
    case honeyJar          = "honey_jar"
    case honeycombCluster  = "honeycomb_cluster"
    case dirtMound         = "dirt_mound"

    var id: String { rawValue }
    var image: Image { Image(rawValue) }
}

/// Shows any of Belle's images at a given size without ever stretching it.
struct ArtImage: View {
    let image: Image
    var width: CGFloat? = nil
    var height: CGFloat? = nil

    init(_ art: Art, width: CGFloat? = nil, height: CGFloat? = nil) {
        self.image = art.image; self.width = width; self.height = height
    }
    init(_ head: MascotHead, width: CGFloat? = nil, height: CGFloat? = nil) {
        self.image = head.image; self.width = width; self.height = height
    }

    var body: some View {
        image
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: width, height: height)
            .accessibilityHidden(true)
    }
}
