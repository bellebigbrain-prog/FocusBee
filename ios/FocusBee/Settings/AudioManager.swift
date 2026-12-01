import AVFoundation

/// Plays FocusBee's sound effects and background music.
///
/// Sounds live in Assets/Sounds. A missing file is simply skipped, so a
/// sound can be removed or renamed without crashing the app. The audio
/// session is "ambient": it respects the silent switch and mixes with
/// other audio, which suits a children's game.
final class AudioManager {

    static let shared = AudioManager()

    enum Effect: String, CaseIterable {
        case tap
        case correct
        case tryAgain = "try_again"
        case win
        case levelComplete = "level_complete"
    }

    private var effects: [Effect: AVAudioPlayer] = [:]
    private var music: AVAudioPlayer?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for effect in Effect.allCases {
            if let url = Self.url(for: effect.rawValue), let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                effects[effect] = player
            }
        }
    }

    // MARK: Settings (stored by SettingsStore)

    var effectsOn: Bool {
        UserDefaults.standard.object(forKey: SettingsStore.Keys.soundEffects) as? Bool ?? true
    }

    var musicOn: Bool {
        UserDefaults.standard.object(forKey: SettingsStore.Keys.music) as? Bool ?? true
    }

    // MARK: Effects

    func play(_ effect: Effect) {
        guard effectsOn, let player = effects[effect] else { return }
        player.currentTime = 0
        player.play()
    }

    // MARK: Music

    /// Starts or stops the music to match the setting.
    func updateMusic() {
        if musicOn { startMusic() } else { music?.pause() }
    }

    /// Called when the app goes to the background.
    func pauseMusic() {
        music?.pause()
    }

    private func startMusic() {
        if music == nil, let url = Self.url(for: "music"), let player = try? AVAudioPlayer(contentsOf: url) {
            player.numberOfLoops = -1
            player.volume = 0.35
            player.prepareToPlay()
            music = player
        }
        if let music, !music.isPlaying { music.play() }
    }

    private static func url(for name: String) -> URL? {
        for ext in ["m4a", "mp3", "wav", "caf"] {
            if let url = Bundle.main.url(forResource: name, withExtension: ext) { return url }
        }
        return nil
    }
}
