import SwiftUI
import UIKit
import CoreText

/// FocusBee typography.
///
/// * Display text (titles, buttons, numbers): **Baloo 2**, bundled in
///   Assets/Fonts under the SIL Open Font License (Baloo2-OFL.txt).
/// * Supporting text: **SF Pro Rounded**, built into iOS.
///
/// All styles scale with Dynamic Type. If Baloo 2 ever fails to load,
/// display text falls back to SF Rounded Heavy so the look stays rounded.
enum FBFont {

    // MARK: Display (Baloo 2)
    /// Big screen titles – "Select Mode", "Your Journey".
    static var title: Font       { display("Baloo2-ExtraBold", size: 34, relativeTo: .largeTitle, fallback: .heavy) }
    /// Ribbon and card titles – "Easy Adventures", "Find the Target".
    static var heading: Font     { display("Baloo2-ExtraBold", size: 24, relativeTo: .title2, fallback: .heavy) }
    /// Button labels – "START", "Next Game".
    static var button: Font      { display("Baloo2-ExtraBold", size: 22, relativeTo: .title3, fallback: .heavy) }
    /// Small display text – counters "1/10", scores "160 pts".
    static var number: Font      { display("Baloo2-Bold", size: 18, relativeTo: .headline, fallback: .bold) }
    /// Prompt pill – "Find the yellow star!"
    static var prompt: Font      { display("Baloo2-Bold", size: 20, relativeTo: .headline, fallback: .bold) }

    // MARK: Supporting (SF Pro Rounded)
    static var body: Font        { Font.system(.body, design: .rounded).weight(.semibold) }
    static var bodyLarge: Font   { Font.system(.title3, design: .rounded).weight(.semibold) }
    static var caption: Font     { Font.system(.subheadline, design: .rounded).weight(.semibold) }

    /// Custom size helper for special cases such as the hero title.
    static func display(size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        display("Baloo2-ExtraBold", size: size, relativeTo: style, fallback: .heavy)
    }

    private static func display(_ name: String,
                                size: CGFloat,
                                relativeTo style: Font.TextStyle,
                                fallback: Font.Weight) -> Font {
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: style)
        }
        return .system(style, design: .rounded).weight(fallback)
    }
}

/// Registers the bundled Baloo 2 font files at launch.
///
/// Runtime registration means no Info.plist editing is needed and the
/// fonts work in SwiftUI previews as well as in the app.
enum FontRegistrar {
    static let fontFiles = ["Baloo2-ExtraBold", "Baloo2-Bold", "Baloo2-SemiBold"]

    static func registerBundledFonts() {
        for file in fontFiles {
            guard UIFont(name: file, size: 12) == nil,
                  let url = Bundle.main.url(forResource: file, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
