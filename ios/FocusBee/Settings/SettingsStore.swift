import Foundation
import Observation

/// The two Settings switches, saved on the device so they're remembered
/// after closing the app. Both start ON.
@Observable
final class SettingsStore {

    enum Keys {
        static let soundEffects = "settings.soundEffects"
        static let music = "settings.music"
    }

    var soundEffectsOn: Bool {
        didSet { UserDefaults.standard.set(soundEffectsOn, forKey: Keys.soundEffects) }
    }

    var musicOn: Bool {
        didSet {
            UserDefaults.standard.set(musicOn, forKey: Keys.music)
            AudioManager.shared.updateMusic()
        }
    }

    init() {
        let defaults = UserDefaults.standard
        soundEffectsOn = defaults.object(forKey: Keys.soundEffects) as? Bool ?? true
        musicOn = defaults.object(forKey: Keys.music) as? Bool ?? true
    }
}
