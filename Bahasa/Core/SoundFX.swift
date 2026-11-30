import AudioToolbox
import Foundation

/// Tiny sound effects under the haptics: soft marimba and wood-block tones made by
/// `tools/sfx/make_sfx.py` into `Bahasa/Sounds/`.
///
/// Played as system sounds, so they follow the ringer volume and go quiet on the silent switch,
/// while the Indonesian voices (Speaker, `.playback`) keep working. Profile › Sound effects
/// turns them off (`SoundFX.enabledKey`), separately from haptics.
enum SoundFX: String, CaseIterable {
    case correct, wrong, tile, tileOut = "tile-out", bubble, finish

    static let enabledKey = "bahasa.sfx"
    static var isEnabled: Bool { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }

    private static var ids: [SoundFX: SystemSoundID] = [:]

    func play() {
        guard Self.isEnabled, let id = Self.soundID(for: self) else { return }
        AudioServicesPlaySystemSound(id)
    }

    /// Created lazily from the bundled WAV and kept for the app's lifetime.
    private static func soundID(for sound: SoundFX) -> SystemSoundID? {
        if let id = ids[sound] { return id }
        guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "wav") else { return nil }
        var id: SystemSoundID = 0
        guard AudioServicesCreateSystemSoundID(url as CFURL, &id) == kAudioServicesNoError else { return nil }
        ids[sound] = id
        return id
    }
}
