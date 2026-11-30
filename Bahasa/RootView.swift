import SwiftUI

enum AppTab: String, CaseIterable {
    case learn, talk, patterns, phrases

    var title: String {
        switch self {
        case .learn: return "Learn"
        case .talk: return "Talk"
        case .patterns: return "Patterns"
        case .phrases: return "Phrases"
        }
    }

    var symbol: String {
        switch self {
        case .learn: return "book.closed.fill"
        case .talk: return "bubble.left.and.bubble.right.fill"
        case .patterns: return "square.grid.3x2.fill"
        case .phrases: return "text.book.closed.fill"
        }
    }
}

/// `bahasa://talk/<scene id>` or `https://learnbahasa.app/talk/<scene id>` opens that Scene. Old ids (`s1`…`s5`, used by the App Store event) still work.
final class EventRouter: ObservableObject {
    struct SceneRequest: Equatable {
        let id: String
        let stage: Stage?
    }

    @Published private(set) var sceneRequest: SceneRequest?
    /// Another screen asking to switch tabs (the Learn page's Explore tiles and "All chats").
    @Published var tabRequest: AppTab?

    /// Accepts `bahasa://talk/<id>` and the universal link `https://learnbahasa.app/talk/<id>`.
    func open(_ url: URL) {
        let id: String
        if url.scheme == "bahasa", url.host == "talk" {
            id = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        } else if url.scheme == "https", url.host == "learnbahasa.app" || url.host == "www.learnbahasa.app",
                  url.pathComponents.count >= 3, url.pathComponents[1] == "talk" {
            id = url.pathComponents[2]
        } else {
            return
        }
        openScene(id)
    }

    func openScene(_ id: String, stage: Stage? = nil) {
        guard let scene = SceneLibrary.resolve(id) else { return }
        sceneRequest = SceneRequest(id: scene.id, stage: stage)
    }

    func takeSceneRequest() -> SceneRequest? {
        let request = sceneRequest
        sceneRequest = nil
        return request
    }
}

struct RootView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var events = EventRouter()
    @State private var tab: AppTab = LaunchArgs.tab ?? .learn
    @AppStorage("bahasa.onboarded") private var onboarded = false
    @State private var forceOnboarding = LaunchArgs.forceOnboarding
    @State private var handledLaunchRoute = false
    @State private var paywall: PaywallContext? = LaunchArgs.paywall ? .general : nil

    /// Screenshot runs (any -tab/-scene/-lesson launch arg) skip the intro unless -onboarding is set.
    private var needsOnboarding: Bool {
        forceOnboarding || (!onboarded && !LaunchArgs.skipIntro)
    }

    var body: some View {
        ZStack {
            if needsOnboarding {
                OnboardingView(onFinish: finishOnboarding)
                .transition(.opacity)
            } else {
                tabs
                    .transition(.opacity)
            }
        }
        .environmentObject(events)
        .paywall($paywall)
        .onOpenURL { events.open($0) }
        .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
            if let url = activity.webpageURL { events.open(url) }
        }
        .onAppear {
            guard !handledLaunchRoute else { return }
            handledLaunchRoute = true
            if events.sceneRequest == nil, let id = LaunchArgs.scene ?? LaunchArgs.scenario {
                events.openScene(id, stage: LaunchArgs.stage)
            }
        }
        .onChange(of: events.sceneRequest) { _, request in
            if !needsOnboarding, request != nil { tab = .talk }
        }
    }

    private func finishOnboarding(_ startChat: Bool) {
        Analytics.track("onboarding_finished", ["start_chat": startChat])
        LaunchArgs.forceOnboarding = false
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
            if startChat, events.sceneRequest == nil {
                events.openScene(SceneLibrary.warungLunch.id, stage: .rehearse)
            }
            tab = events.sceneRequest == nil ? .learn : .talk
            onboarded = true
            forceOnboarding = false
        }
    }

    private var tabs: some View {
        TabView(selection: $tab) {
            LearnView()
                .tabItem { Label(AppTab.learn.title, systemImage: AppTab.learn.symbol) }
                .tag(AppTab.learn)
            TalkView(isActive: tab == .talk)
                .tabItem { Label(AppTab.talk.title, systemImage: AppTab.talk.symbol) }
                .tag(AppTab.talk)
            PatternsView()
                .tabItem { Label(AppTab.patterns.title, systemImage: AppTab.patterns.symbol) }
                .tag(AppTab.patterns)
            PhrasesView()
                .tabItem { Label(AppTab.phrases.title, systemImage: AppTab.phrases.symbol) }
                .tag(AppTab.phrases)
        }
        .tint(Theme.sambal)
        .onChange(of: events.tabRequest) { _, request in
            guard let request else { return }
            tab = request
            events.tabRequest = nil
        }
    }
}
