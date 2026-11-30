import SwiftUI

/// First run: a tiny, real chat with Ibu Wayan at her warung. Two replies (order, spice),
/// her typing and reactions, then a small celebration. It *is* the app's pitch.
struct OnboardingView: View {
    var onFinish: (_ startFirstChat: Bool) -> Void

    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var speaker = Speaker.shared
    @State private var order: ReplyOption?
    @State private var spice: ReplyOption?
    @State private var acceptedReply: ReplyOption?
    @State private var rejected: ReplyOption?
    @State private var shakeTrigger: CGFloat = 0
    @State private var typing = true
    @State private var selectedLevel: LearnerLevel?
    @State private var lastAudio: String?
    @AccessibilityFocusState private var focus: Focus?

    private enum Focus: Hashable { case prompt, coach, result }
    private static let scene = SceneLibrary.warungLunch
    private var character: Character { Self.scene.character }

    /// The node waiting for the learner's reply right now.
    private var currentNode: SceneNode? {
        guard spice == nil else { return nil }
        return Self.scene.node(order?.next ?? Self.scene.entry)
    }

    private var step: Int { spice != nil ? 2 : (order != nil ? 1 : 0) }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        stage
                        thread
                        if let order, let spice {
                            celebration(order: order, spice: spice)
                                .id("end")
                        }
                        Color.clear.frame(height: 1).id("bottom")
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 20)
                    .frame(maxWidth: 540)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: scrollKey) { _, _ in
                    // Let new bubbles (or the celebration) lay out first, then follow them.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let node = currentNode, !typing, acceptedReply == nil {
                    replyPanel(node)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .background(Theme.paper.ignoresSafeArea())
        .overlay {
            if spice != nil { ConfettiBurst().ignoresSafeArea() }
        }
        .task { await herTurn(Self.scene.entry, delay: 900) }
        .onDisappear {
            if let lastAudio, speaker.isSpeaking(lastAudio) { speaker.stop() }
        }
    }

    private var scrollKey: String {
        "\(step)-\(typing)-\(acceptedReply?.id.uuidString ?? "")-\(rejected?.id.uuidString ?? "")"
    }

    // MARK: Top

    private var topBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 5) {
                ForEach(0..<2) { i in
                    Capsule()
                        .fill(i < step ? Theme.sawah : (i == step ? Theme.sambalAction : Theme.line))
                        .frame(width: i == step ? 26 : 10, height: 8)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: step)
            .accessibilityElement()
            .accessibilityLabel("Reply \(min(step + 1, 2)) of 2")
            Spacer()
            if spice == nil {
                Button("Skip") { finish(startChat: false) }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityIdentifier("onboarding.skip")
            }
        }
        .frame(minHeight: 44)
        .frame(maxWidth: 540)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
    }

    private var stage: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                PlaceIllustration(scene: Self.scene, speaking: isSpeakingHer,
                                  expression: herExpression, compact: true)
                    .frame(height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                Label("Ibu Wayan’s warung", systemImage: "fork.knife")
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.sambalAction)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.white.opacity(0.92), in: Capsule())
                    .padding(10)
            }
            .accessibilityHidden(true)
            .appearIn(0)

            VStack(alignment: .leading, spacing: 2) {
                Text(spice != nil ? "You did it!" : (order == nil ? "Your first chat" : "Nice! One more"))
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.sambalAction)
                Text(spice != nil ? "Lunch is ordered" : (order == nil ? "Order some lunch" : "How spicy?"))
                    .font(.system(.title, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($focus, equals: .prompt)
            }
            .animation(.easeInOut(duration: 0.2), value: step)
            .appearIn(1)
        }
    }

    private var isSpeakingHer: Bool {
        guard let lastAudio else { return false }
        return speaker.speakingText == lastAudio && lastAudio != order?.text && lastAudio != spice?.text
            && lastAudio != acceptedReply?.text
    }

    private var herExpression: CharacterExpression {
        if rejected != nil { return .confused }
        return order != nil || acceptedReply != nil ? .happy : .neutral
    }

    // MARK: Thread

    @ViewBuilder
    private var thread: some View {
        let entry = Self.scene.node(Self.scene.entry)
        VStack(alignment: .leading, spacing: 10) {
            if let entry, !(order == nil && typing) {
                theirBubble(entry.them)
            }
            if let order {
                myBubble(order)
                if let next = order.next.flatMap(Self.scene.node), !(spice == nil && typing) {
                    theirBubble(next.them)
                }
            }
            if let spice { myBubble(spice) }
            if let acceptedReply { myBubble(acceptedReply) }
            if let rejected {
                if let reaction = rejected.reaction { theirBubble(reaction, confused: true) }
                if let coach = rejected.coach {
                    Label(coach, systemImage: "lightbulb.fill")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(11)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.kunyit.opacity(0.16), in: RoundedRectangle(cornerRadius: 14))
                        .padding(.leading, 42)
                        .transition(.scale(scale: 0.9, anchor: .topLeading).combined(with: .opacity))
                        .accessibilityFocused($focus, equals: .coach)
                        .accessibilityIdentifier("onboarding.feedback")
                }
            }
            if typing && spice == nil {
                HStack(alignment: .bottom, spacing: 8) {
                    portrait(size: 34)
                    TypingDots(tint: Theme.sambalAction)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(Theme.card, in: ChatShape(mine: false))
                        .overlay(ChatShape(mine: false).stroke(Theme.line))
                }
                .transition(.opacity)
                .accessibilityLabel("\(character.name) is typing")
            }
        }
    }

    private func portrait(size: CGFloat) -> some View {
        CharacterPortrait(characterID: character.id, tint: Theme.sambal, size: size,
                          speaking: isSpeakingHer, expression: herExpression, animated: !reduceMotion)
    }

    private func theirBubble(_ line: Utterance, confused: Bool = false) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            portrait(size: 34)
            Button {
                Haptics.select()
                play(line.text, voice: character.id)
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(line.text)
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Image(systemName: speaker.isSpeaking(line.text) ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Theme.sambalAction.opacity(0.8))
                            .accessibilityHidden(true)
                    }
                    Text(line.gloss)
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(confused ? Theme.kunyit.opacity(0.10) : Theme.card, in: ChatShape(mine: false))
                .overlay(ChatShape(mine: false).stroke(Theme.line))
            }
            .buttonStyle(.squish)
            .accessibilityHint("Plays the Indonesian audio")
            .accessibilityIdentifier("onboarding.prompt.audio")
            Spacer(minLength: 30)
        }
        .transition(.scale(scale: 0.7, anchor: .bottomLeading).combined(with: .opacity))
    }

    private func myBubble(_ reply: ReplyOption) -> some View {
        HStack {
            Spacer(minLength: 50)
            Button {
                Haptics.select()
                play(reply.text, voice: "learner")
            } label: {
                VStack(alignment: .trailing, spacing: 3) {
                    Text(reply.text)
                        .font(.system(.body, design: .rounded, weight: .bold))
                        .foregroundStyle(.white)
                    Text(reply.gloss)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(Theme.sambalAction, in: ChatShape(mine: true))
                .overlay(alignment: .topLeading) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.kunyit)
                        .offset(x: -10, y: -9)
                }
            }
            .buttonStyle(.squish)
            .accessibilityLabel("You said \(reply.text)")
            .accessibilityIdentifier("onboarding.correct")
        }
        .transition(.scale(scale: 0.6, anchor: .bottomTrailing).combined(with: .opacity))
    }

    // MARK: Reply panel

    private func replyPanel(_ node: SceneNode) -> some View {
        let first = order == nil
        let distractor = first ? node.replies.first { $0.grade == .missed } : nil
        let options = first
            ? Array(node.naturals.prefix(1)) + [distractor].compactMap { $0 }
            : Array(node.naturals.prefix(2))

        return VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Circle().fill(Theme.sambalAction).frame(width: 7, height: 7)
                    .bob(2, period: 1.2)
                Text("Your turn: tap a reply")
                    .font(.system(.footnote, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.inkSoft)
            }
            ForEach(Array(options.enumerated()), id: \.element.id) { index, reply in
                let wrong = rejected?.id == reply.id
                Button {
                    choose(reply, at: node)
                } label: {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(reply.text)
                                .font(.system(.body, design: .rounded, weight: .bold))
                                .foregroundStyle(wrong ? Theme.inkSoft : Theme.ink)
                                .strikethrough(wrong, color: Theme.salah.opacity(0.6))
                            Text(reply.gloss)
                                .font(.footnote)
                                .foregroundStyle(Theme.inkSoft)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Image(systemName: wrong ? "xmark" : "paperplane.fill")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(wrong ? Theme.salah : Theme.sambalAction)
                            .frame(width: 30, height: 30)
                            .background((wrong ? Theme.salah : Theme.sambalAction).opacity(0.1), in: Circle())
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .frame(minHeight: 50)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(wrong ? Theme.salah.opacity(0.5) : Theme.line, lineWidth: 1.5))
                    .shadow(color: Theme.kopi.opacity(0.07), radius: 6, y: 3)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.squish)
                .disabled(wrong)
                .modifier(ShakeEffect(animatableData: wrong ? shakeTrigger : 0))
                .appearIn(index, offset: 14)
                .accessibilityValue(wrong ? "Try again" : "")
                .accessibilityIdentifier(first
                    ? (reply.grade.passes ? "onboarding.order.reply" : "onboarding.order.retry")
                    : (index == 0 ? "onboarding.spice.mild" : "onboarding.spice.none"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 10)
        .frame(maxWidth: 540)
        .frame(maxWidth: .infinity)
        .background(
            Theme.paper
                .shadow(color: Theme.ink.opacity(0.06), radius: 14, y: -4)
                .ignoresSafeArea()
        )
    }

    // MARK: Celebration

    private func celebration(order: ReplyOption, spice: ReplyOption) -> some View {
        VStack(spacing: 14) {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    ForEach(0..<3) { i in
                        Image(systemName: "star.fill")
                            .font(.system(size: i == 1 ? 30 : 22, weight: .bold))
                            .foregroundStyle(Theme.kunyit)
                            .bob(3, period: 1.8, phase: Double(i) * 0.7, tilt: 10)
                            .appearIn(i, offset: 20)
                    }
                }
                Text("Bagus sekali!")
                    .font(.system(.title, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($focus, equals: .result)
                Text("You just ordered lunch in Indonesian.\nEvery lesson here leads to a real chat like this one.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 18)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .background {
                ZStack {
                    LinearGradient(colors: [Theme.kunyit.lighter(0.7), Theme.sambal.lighter(0.78)],
                                   startPoint: .top, endPoint: .bottom)
                    DriftField(color: Theme.sambal, count: 8, seed: 3, opacity: 0.14)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }

            Menu {
                ForEach(LearnerLevel.allCases) { level in
                    Button {
                        Haptics.select()
                        selectedLevel = level
                    } label: {
                        if level == (selectedLevel ?? defaultLevel) {
                            Label(level.title, systemImage: "checkmark")
                        } else {
                            Text(level.title)
                        }
                    }
                }
            } label: {
                Label("Starting level · \((selectedLevel ?? defaultLevel).title)", systemImage: "slider.horizontal.3")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("onboarding.level")

            VStack(spacing: 4) {
                ChunkyButton(title: "Finish the chat with Ibu Wayan", color: Theme.sambalAction) {
                    finish(startChat: true)
                }
                .accessibilityIdentifier("onboarding.continue")
                Button("Go to Learn") { finish(startChat: false) }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("onboarding.learn")
            }
        }
        .transition(.scale(scale: 0.9).combined(with: .opacity))
    }

    // MARK: Flow

    private var defaultLevel: LearnerLevel { LearnerLevel(rawValue: progress.profile.level) ?? .new }

    private func play(_ text: String, voice: String) {
        lastAudio = text
        speaker.say(text, voice: voice)
    }

    /// Typing dots, then her line lands and plays.
    private func herTurn(_ nodeID: String, delay: Int) async {
        typing = true
        if !reduceMotion { try? await Task.sleep(for: .milliseconds(delay)) }
        guard let node = Self.scene.node(nodeID) else { return }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) { typing = false }
        Haptics.bubble()
        play(node.them.text, voice: character.id)
        focus = .prompt
    }

    private func choose(_ reply: ReplyOption, at node: SceneNode) {
        guard acceptedReply == nil, currentNode?.id == node.id else { return }
        guard reply.grade.passes else {
            Haptics.wrong()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { rejected = reply }
            withAnimation(.easeInOut(duration: 0.45)) { shakeTrigger += 1 }
            focus = .coach
            if let reaction = reply.reaction { play(reaction.text, voice: character.id) }
            return
        }
        Haptics.correct()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
            rejected = nil
            acceptedReply = reply
        }
        play(reply.text, voice: "learner")
        Task {
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 400 : 1500))
            await advance()
        }
    }

    @MainActor
    private func advance() async {
        guard let reply = acceptedReply else { return }
        if order == nil {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                acceptedReply = nil
                order = reply
                typing = true
            }
            if let next = reply.next { await herTurn(next, delay: 1000) }
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                acceptedReply = nil
                spice = reply
            }
            Haptics.celebrate()
            focus = .result
        }
    }

    private func finish(startChat: Bool) {
        if let selectedLevel {
            progress.mutateRehearsal { $0.profile.level = selectedLevel.rawValue }
        }
        if spice != nil, UserDefaults.standard.object(forKey: ChatPace.storageKey) == nil {
            UserDefaults.standard.set((selectedLevel ?? defaultLevel).pace.rawValue, forKey: ChatPace.storageKey)
        }
        onFinish(startChat)
    }
}
