import Foundation
import PostHog
import RevenueCat

/// Product analytics and session replay through PostHog.
///
/// Config: `POSTHOG_API_KEY` (project token, `phc_…`) and `POSTHOG_HOST` (`https://us.i.posthog.com` or
/// `https://eu.i.posthog.com`) build settings → Info.plist `PostHogAPIKey` / `PostHogHost`.
/// Empty key = analytics off and every call here is a no-op.
///
/// Privacy: session replay masks every text field (name, sign-in) and runs in screenshot mode so SwiftUI
/// screens record correctly. Signed-in learners are identified by their account ID, the same ID RevenueCat
/// uses, so replays, events and purchases line up. No tracking across other companies' apps (no IDFA).
enum Analytics {
    private(set) static var isEnabled = false

    static func start() {
        guard !isEnabled else { return }
        let key = (Bundle.main.object(forInfoDictionaryKey: "PostHogAPIKey") as? String ?? "")
            .trimmingCharacters(in: .whitespaces)
        let host = (Bundle.main.object(forInfoDictionaryKey: "PostHogHost") as? String ?? "")
            .trimmingCharacters(in: .whitespaces)
        guard !key.isEmpty, !key.hasPrefix("$(") else { return }

        let config = PostHogConfig(projectToken: key, host: host.hasPrefix("$(") ? PostHogConfig.defaultHost : host)
        config.captureApplicationLifecycleEvents = true
        config.captureScreenViews = true
        config.personProfiles = .identifiedOnly
        config.sessionReplay = true
        config.sessionReplayConfig.screenshotMode = true      // required for SwiftUI screens
        config.sessionReplayConfig.maskAllTextInputs = true   // names and anything typed stay hidden
        config.sessionReplayConfig.maskAllImages = false      // our drawings and portraits are safe to show
        #if DEBUG
        config.debug = false
        #endif
        PostHogSDK.shared.setup(config)
        isEnabled = true
        linkRevenueCat()
    }

    /// Signed in: tie events, replays and purchases to the account.
    static func identify(userID: String, email: String?, provider: String) {
        guard isEnabled else { return }
        var props: [String: Any] = ["sign_in_provider": provider]
        if let email, !email.isEmpty { props["email"] = email }
        PostHogSDK.shared.identify(userID, userProperties: props)
        linkRevenueCat()
    }

    /// Signed out: start a fresh anonymous person.
    static func reset() {
        guard isEnabled else { return }
        PostHogSDK.shared.reset()
        linkRevenueCat()
    }

    static func track(_ event: String, _ properties: [String: Any] = [:]) {
        guard isEnabled else { return }
        PostHogSDK.shared.capture(event, properties: properties.isEmpty ? nil : properties)
    }

    /// Lets RevenueCat's PostHog integration send purchase and renewal events to the same person.
    private static func linkRevenueCat() {
        guard Purchases.isConfigured else { return }
        Purchases.shared.attribution.setPostHogUserID(PostHogSDK.shared.getDistinctId())
    }
}
