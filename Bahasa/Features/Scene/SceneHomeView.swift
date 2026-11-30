import SwiftUI

/// One Scene: its goal, the Rehearsal Loop ladder, culture notes and the lines you own.
struct SceneHomeView: View {
    let scene: RehearsalScene
    var initialStage: Stage?

    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var purchases: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var paywall: PaywallContext?
    /// The Plus offer after a learner's first finished chat is shown once, when they're happiest.
    @AppStorage("bahasa.firstChatOffer") private var firstChatOfferShown = false

    @State private var playing: PlayRequest?
    @State private var queued: Stage?
    @State private var showLive = false
    @State private var showProfile = false
    @State private var warmUp: WarmUp?
    @State private var didOpenInitial = false

    struct PlayRequest: Identifiable {
        let id = UUID()
        let stage: Stage
        var recall: [RehearsalState.RecallItem] = []
    }

    private var record: RehearsalState.SceneRecord { progress.rehearsal.record(scene.id) }
    private var tint: Color { scene.color }
    private var actionTint: Color {
        scene.accent == .sambal ? Theme.sambalAction : tint.darker(scene.accent == .kunyit ? 0.42 : 0.17)
    }

    @ObservedObject private var speaker = Speaker.shared
    @State private var greeting: String?

    var body: some View {
        CozyPage(title: scene.title, subtitle: scene.titleEn, artHeight: 205, compact: true, pinned: true) {
            heroArt
        } accessory: {
            topBar
        } content: {
            goalLine
            nextButton
            greetingBubble
            if !scene.warmUps.isEmpty { prep }
            if let tip = scene.culture.first { localTip(tip) }
            yourLines
            if let next = teaserScene { teaserCard(next) }
        }
        .fullScreenCover(item: $playing, onDismiss: runQueued) { request in
            ScenePlayerView(scene: scene, stage: request.stage, store: progress, recallItems: request.recall) { next in
                queued = next
            }
            .environmentObject(progress)
        }
        .paywall($paywall)
        .sheet(isPresented: $showLive) {
            LiveCardView(scene: scene)
                .environmentObject(progress)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showProfile) {
            ProfileSheet()
                .environmentObject(progress)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(item: Binding(
            get: { warmUp.flatMap { w in Curriculum.lesson(w.lessonID).map { WarmUpRequest(lesson: $0) } } },
            set: { if $0 == nil { warmUp = nil } }
        )) { request in
            if let unit = Curriculum.unit(for: request.lesson.id) {
                LessonPlayerView(lesson: request.lesson, unit: unit, offersChat: false)
                    .environmentObject(progress)
            }
        }
        .onAppear {
            guard !didOpenInitial, let initialStage else { return }
            didOpenInitial = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { open(initialStage, force: true) }
        }
    }

    private struct WarmUpRequest: Identifiable {
        let lesson: Lesson
        var id: String { lesson.id }
    }

    private func runQueued() {
        guard let next = queued else {
            offerPlusAfterFirstChat()
            return
        }
        queued = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { open(next, force: true) }
    }

    private func offerPlusAfterFirstChat() {
        guard !purchases.isPlus, !firstChatOfferShown, record.stars > 0 else { return }
        firstChatOfferShown = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { paywall = .firstChat(scene) }
    }

    /// In a free chat that's been played, a gentle look at the next neighbour (in Plus).
    private var teaserScene: RehearsalScene? {
        guard !purchases.isPlus, Access.freeSceneIDs.contains(scene.id), record.stars > 0 else { return nil }
        return SceneLibrary.scenes.first { !Access.scene($0.id, plan: .free) }
    }

    private func teaserCard(_ next: RehearsalScene) -> some View {
        Button {
            Haptics.select()
            paywall = .scene(next)
        } label: {
            HStack(spacing: 12) {
                PlaceIllustration(scene: next, expression: .happy, compact: true)
                    .frame(width: 92, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Next door")
                        .font(.ui(12, .bold))
                        .foregroundStyle(next.color)
                    Text("\(next.character.name) is waiting")
                        .font(.rounded(16, .bold))
                        .foregroundStyle(Theme.ink)
                    Text(next.titleEn)
                        .font(.ui(13))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 0)
                PlusBadge(size: 24)
            }
            .cozyCard(padding: 12)
        }
        .buttonStyle(.squish)
    }

    private func open(_ stage: Stage, force: Bool = false) {
        guard force || progress.rehearsal.isUnlocked(stage, scene: scene.id) else { return }
        Haptics.select()
        switch stage {
        case .live:
            showLive = true
        case .recall:
            let due = progress.rehearsal.recallItems(for: scene.id).filter { $0.due <= Date() }
            let items = due.isEmpty ? progress.rehearsal.recallItems(for: scene.id) : due
            playing = PlayRequest(stage: .recall, recall: items)
        default:
            playing = PlayRequest(stage: stage)
        }
    }

    // MARK: Sections

    private var topBar: some View {
        HStack {
            Button {
                Haptics.tap()
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(.ultraThinMaterial))
            }
            .buttonStyle(.squish)
            .accessibilityLabel("Close")
            Spacer()
            if record.stars > 0 || record.lived {
                ArtChip(text: record.lived ? "Lived" : String(repeating: "★", count: record.stars),
                        tint: record.lived ? Theme.sawah : Theme.kunyit)
            }
            Button {
                Haptics.tap()
                showProfile = true
            } label: {
                Image(systemName: "person.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(.ultraThinMaterial))
            }
            .buttonStyle(.squish)
            .accessibilityLabel("Profile")
        }
        .frame(maxWidth: .infinity)
    }

    /// The place. Tap it and the character says hello.
    private var heroArt: some View {
        let hello = progress.filler.fill(scene.node(scene.entry)?.them.text ?? "Halo!")
        let speaking = greeting != nil && speaker.speakingText == greeting
        return PlaceIllustration(scene: scene, speaking: speaking,
                                 expression: speaking ? .neutral : (record.lived ? .happy : .neutral),
                                 groundPad: 23)
            .contentShape(Rectangle())
            .onTapGesture {
                Haptics.pop()
                greeting = hello
                speaker.say(hello, voice: scene.character.id)
            }
            .accessibilityHidden(true)
    }

    private var greetingBubble: some View {
        let firstLine = scene.node(scene.entry)?.them
        let hello = progress.filler.fill(firstLine?.text ?? "Halo!")
        let gloss = progress.filler.fill(firstLine?.gloss ?? "")
        let speaking = speaker.isSpeaking(hello)
        return Button {
            Haptics.tap()
            greeting = hello
            speaker.say(hello, voice: scene.character.id)
        } label: {
            HStack(spacing: 10) {
                if !textSize.isAccessibilitySize {
                    CharacterPortrait(characterID: scene.character.id, tint: tint, size: 34,
                                      speaking: speaking, animated: speaking)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(scene.character.name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(actionTint)
                    Text(hello)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    if !gloss.isEmpty {
                        Text(gloss)
                            .font(.footnote)
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 2)
                CuteSpeaker(speaking: speaking, tint: actionTint, size: 32)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
        }
        .buttonStyle(.candy(tint, radius: 20))
        .accessibilityHint("Plays the opening line")
        .accessibilityIdentifier("scene.greeting")
    }

    private var nextButton: some View {
        let recommendation = nextStage
        let stage = recommendation ?? .perform
        let title = recommendation == nil ? "Practise again" : stage.overviewAction
        let detail = recommendation == nil ? "Try a different exchange" : stage.cozyLine
        return Button {
            Haptics.pop()
            open(stage, force: true)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(.headline, design: .rounded, weight: .bold))
                    Text(detail).font(.subheadline).foregroundStyle(.white.opacity(0.95))
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: stage == .live ? "figure.walk" : "play.fill")
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundStyle(actionTint)
                    .frame(width: 38, height: 38)
                    .background(.white, in: Circle())
                    .bob(2, period: 1.8)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 58)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(LinearGradient(colors: [actionTint.lighter(0.05), actionTint], startPoint: .top, endPoint: .bottom))
            )
            .overlay(alignment: .top) {
                Capsule().fill(LinearGradient(colors: [.white.opacity(0.1), .white.opacity(0)], startPoint: .top, endPoint: .bottom))
                    .frame(height: 16).padding(.horizontal, 14).padding(.top, 4).allowsHitTesting(false)
            }
        }
        .buttonStyle(CandyCardStyle(tint: actionTint, shape: RoundedRectangle(cornerRadius: 20, style: .continuous),
                                    fill: .clear, depth: 5, base: actionTint.darker(0.3)))
        .accessibilityIdentifier("scene.start")
    }

    private var nextStage: Stage? {
        if !record.watched && record.stars == 0 { return .watch }
        if record.stars < 1 { return .rehearse }
        if !record.performPassed { return .perform }
        if !record.lived { return .live }
        if !progress.rehearsal.recallItems(for: scene.id).filter({ $0.due <= Date() }).isEmpty { return .recall }
        return nil
    }

    private var goalLine: some View {
        Label {
            Text(scene.goalSummary)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "flag.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(actionTint)
                .accessibilityHidden(true)
        }
        .accessibilityLabel("Goal. \(scene.goalSummary)")
    }

    private func localTip(_ tip: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                GlossyIcon(symbol: "leaf.fill", tint: Theme.sawah, size: 32)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Local tip")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text(tip)
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .pastelCard(Theme.sawah, padding: 14, flower: true)
        .accessibilityElement(children: .combine)
    }

    private var prep: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Warm up")
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            let layout = textSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                : AnyLayout(FlowLayout(spacing: 6, lineSpacing: 2))
            layout {
                ForEach(scene.warmUps, id: \.lessonID) { warmUp in
                    let done = progress.isDone(lesson: warmUp.lessonID)
                    Button {
                        Haptics.select()
                        self.warmUp = warmUp
                    } label: {
                        Label(warmUp.title.components(separatedBy: " · ").first ?? warmUp.title,
                              systemImage: done ? "checkmark.circle.fill" : "bolt.fill")
                            .font(.system(.footnote, design: .rounded, weight: .heavy))
                            .foregroundStyle(done ? Theme.sawah : Theme.indigo)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(CandyCardStyle(tint: done ? Theme.sawah : Theme.indigo, shape: Capsule(),
                                                fill: (done ? Theme.sawah : Theme.indigo).opacity(0.08), depth: 3))
                    .padding(.vertical, 3)
                    .accessibilityValue(done ? "Completed" : "")
                }
            }
        }
    }

    @ViewBuilder
    private var yourLines: some View {
        let lines = progress.rehearsal.lines(for: scene.id)
        if !lines.isEmpty {
            CozySection("Your lines") {
                VStack(spacing: 0) {
                    ForEach(Array(lines.prefix(4).enumerated()), id: \.element.id) { i, line in
                        ExampleRow(indo: line.text, en: line.gloss, tint: tint)
                        if i < min(lines.count, 4) - 1 { Divider().overlay(Theme.line.opacity(0.7)) }
                    }
                }
                .cozyCard(padding: 14)
            }
        }
    }
}

private extension Stage {
    var overviewAction: String {
        switch self {
        case .watch: return "Start conversation"
        case .rehearse: return "Practise replies"
        case .perform: return "Speak on your own"
        case .live: return "Try it in real life"
        case .recall: return "Review your replies"
        }
    }

    var cozyLine: String {
        switch self {
        case .watch: return "Listen in first"
        case .rehearse: return "Your turn, with a little help"
        case .perform: return "Now in your own words"
        case .live: return "Ready for the real thing"
        case .recall: return "A quick refresher"
        }
    }
}

struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.ui(11, .bold))
            .tracking(1.1)
            .foregroundStyle(Theme.inkSoft)
    }
}
