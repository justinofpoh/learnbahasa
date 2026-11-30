import CoreHaptics
import UIKit

/// The app's haptic palette: small, soft and on purpose. Each moment has its own feel, so the
/// phone "speaks" the same language every time:
///
/// - `select`   choosing an option (system tick)
/// - `tap`      speaker and small buttons (soft, light)
/// - `press`    a chunky button going down; `pop` when it lets go
/// - `tileIn`   a word tile snapping into the answer; `tileOut` sliding back
/// - `bubble`   a chat bubble landing (barely there)
/// - `correct`  two rising taps, "ba-ding"
/// - `wrong`    two soft low taps, "uh-uh" (never the harsh system error buzz)
/// - `celebrate` finishing a lesson or chat: a short swell and a sparkle
///
/// Moments with a matching sound play it through `SoundFX` first (its own toggle).
/// Turned off with Profile › Haptics (`Haptics.enabledKey`). Custom patterns use Core Haptics and
/// fall back to UIKit feedback on devices without it.
enum Haptics {
    static let enabledKey = "bahasa.haptics"
    static var isEnabled: Bool { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }

    // Reused generators answer faster than a new one per tap.
    private static let selection = UISelectionFeedbackGenerator()
    private static let soft = UIImpactFeedbackGenerator(style: .soft)
    private static let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private static let notification = UINotificationFeedbackGenerator()

    // MARK: Light touches

    static func select() {
        guard isEnabled else { return }
        selection.selectionChanged()
        selection.prepare()
    }

    static func tap() { impact(soft, 0.55) }

    /// A chunky button pressed down.
    static func press() { impact(soft, 0.4) }

    /// A chunky button released, or a confirm.
    static func pop() { impact(rigid, 0.5) }

    static func tileIn() { SoundFX.tile.play(); impact(rigid, 0.42) }

    static func tileOut() { SoundFX.tileOut.play(); impact(soft, 0.32) }

    static func bubble() { SoundFX.bubble.play(); impact(soft, 0.26) }

    // MARK: Moments

    static func correct() {
        SoundFX.correct.play()
        play(Pattern.correct) { notification.notificationOccurred(.success) }
    }

    static func wrong() {
        SoundFX.wrong.play()
        play(Pattern.wrong) {
            soft.impactOccurred(intensity: 0.45)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.11) { soft.impactOccurred(intensity: 0.3) }
        }
    }

    static func celebrate() {
        SoundFX.finish.play()
        play(Pattern.celebrate) { notification.notificationOccurred(.success) }
    }

    /// Warms things up so the first haptic of a session isn't late. Call when a lesson or chat opens.
    static func prepare() {
        guard isEnabled else { return }
        selection.prepare(); soft.prepare(); rigid.prepare(); notification.prepare()
        _ = engine
    }

    // MARK: - Plumbing

    private static func impact(_ generator: UIImpactFeedbackGenerator, _ intensity: CGFloat) {
        guard isEnabled else { return }
        generator.impactOccurred(intensity: intensity)
        generator.prepare()
    }

    private static let supportsCustom = CHHapticEngine.capabilitiesForHardware().supportsHaptics

    private static let engine: CHHapticEngine? = {
        guard supportsCustom, let engine = try? CHHapticEngine() else { return nil }
        engine.playsHapticsOnly = true
        engine.isAutoShutdownEnabled = true
        engine.resetHandler = { try? engine.start() }
        engine.stoppedHandler = { _ in }
        try? engine.start()
        return engine
    }()

    private static func play(_ events: [CHHapticEvent], curves: [CHHapticParameterCurve] = [], fallback: () -> Void) {
        guard isEnabled else { return }
        guard let engine else { fallback(); return }
        do {
            try engine.start()
            let pattern = try CHHapticPattern(events: events, parameterCurves: curves)
            try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
        } catch {
            fallback()
        }
    }

    private static func play(_ p: (events: [CHHapticEvent], curves: [CHHapticParameterCurve]), fallback: () -> Void) {
        play(p.events, curves: p.curves, fallback: fallback)
    }

    private enum Pattern {
        static func tick(_ time: TimeInterval, _ intensity: Float, _ sharpness: Float) -> CHHapticEvent {
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ], relativeTime: time)
        }

        /// "ba-ding": a soft tap, then a brighter one.
        static let correct: (events: [CHHapticEvent], curves: [CHHapticParameterCurve]) = (
            [tick(0, 0.5, 0.35), tick(0.085, 0.75, 0.6)], []
        )

        /// "uh-uh": two dull, fading taps.
        static let wrong: (events: [CHHapticEvent], curves: [CHHapticParameterCurve]) = (
            [tick(0, 0.45, 0.1), tick(0.11, 0.3, 0.05)], []
        )

        /// A gentle swell, then three sparkles getting lighter and brighter.
        static let celebrate: (events: [CHHapticEvent], curves: [CHHapticParameterCurve]) = {
            let swell = CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
            ], relativeTime: 0, duration: 0.32)
            let ramp = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
                .init(relativeTime: 0, value: 0.15),
                .init(relativeTime: 0.28, value: 0.85),
                .init(relativeTime: 0.32, value: 0)
            ], relativeTime: 0)
            return ([swell, tick(0.36, 0.8, 0.5), tick(0.47, 0.55, 0.7), tick(0.57, 0.38, 0.85)], [ramp])
        }()
    }
}
