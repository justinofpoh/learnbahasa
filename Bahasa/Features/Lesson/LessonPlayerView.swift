import SwiftUI

struct LessonPlayerView: View {
    let lesson: Lesson
    let unit: Unit
    /// Off when the lesson is a warm-up opened from a chat's own page.
    var offersChat: Bool = true

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var purchases: PurchaseManager
    @EnvironmentObject private var events: EventRouter

    @State private var queue: [Step]
    @State private var index: Int = 0
    @State private var answer: String?
    @State private var feedback: Feedback?
    @State private var requeued: Set<String> = []
    @State private var graded: Int = 0
    @State private var wrong: Int = 0
    @State private var finished = false
    @State private var awarded = false

    init(lesson: Lesson, unit: Unit, offersChat: Bool = true) {
        self.lesson = lesson
        self.unit = unit
        self.offersChat = offersChat
        _queue = State(initialValue: lesson.steps)
        _finished = State(initialValue: LaunchArgs.lessonDone)
    }

    private struct Feedback {
        let correct: Bool
        let answer: String
        let why: String
    }

    private var step: Step? { index < queue.count ? queue[index] : nil }
    private var fraction: Double {
        queue.isEmpty ? 1 : Double(index) / Double(queue.count)
    }

    private var accuracy: Double {
        graded == 0 ? 1 : Double(graded - wrong) / Double(graded)
    }

    private var earnedXP: Int { 10 + Int((accuracy * 10).rounded()) }

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            if finished {
                CompletionView(
                    unit: unit,
                    xp: earnedXP,
                    accuracy: accuracy,
                    invite: chatInvite,
                    onChat: { scene in
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { events.openScene(scene.id) }
                    }
                ) {
                    dismiss()
                }
                .onAppear(perform: award)
            } else {
                VStack(spacing: 0) {
                    header
                    if let step { TutorLine(step: step, tint: unit.color, expression: feedback.map { $0.correct ? .happy : .neutral } ?? .neutral) }
                    stepContent
                }
            }

            if let feedback {
                FeedbackPanel(
                    correct: feedback.correct,
                    answer: feedback.answer,
                    why: feedback.why,
                    unit: unit
                ) {
                    advance(afterWrong: !feedback.correct)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(2)
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.84), value: feedback == nil)
        .onAppear { Haptics.prepare() }
        .onDisappear { Speaker.shared.stop() }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                Haptics.tap()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.inkSoft)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Theme.line.opacity(0.5)))
            }
            .buttonStyle(.plain)

            ProgressCapsule(fraction: fraction, tint: unit.color)

            Text("\(min(index + 1, queue.count))/\(queue.count)")
                .font(.rounded(14, .bold))
                .foregroundStyle(unit.color)
                .monospacedDigit()
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: Step

    @ViewBuilder
    private var stepContent: some View {
        if let step {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        switch step {
                        case .concept(let concept):
                            ConceptStepView(concept: concept, tint: unit.color)
                        case .choice(let choice):
                            ChoiceStepView(
                                choice: choice,
                                tint: unit.color,
                                locked: feedback != nil,
                                selection: $answer
                            )
                            .id(step.id)
                        case .build(let build):
                            BuildStepView(
                                build: build,
                                tint: unit.color,
                                locked: feedback != nil,
                                answer: $answer
                            )
                            .id(step.id)
                        case .listen(let listen):
                            ListenStepView(
                                listen: listen,
                                tint: unit.color,
                                locked: feedback != nil,
                                revealed: feedback != nil,
                                selection: $answer
                            )
                            .id(step.id)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 24)
                }

                if feedback == nil {
                    ChunkyButton(
                        title: step.isGraded ? "Periksa" : "Lanjut",
                        color: unit.color,
                        enabled: !step.isGraded || answer != nil
                    ) {
                        if step.isGraded {
                            check(step)
                        } else {
                            advance(afterWrong: false)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)
                }
            }
        }
    }

    // MARK: Grading

    private func check(_ step: Step) {
        guard let given = answer else { return }
        let correct: Bool
        let expected: String
        let why: String

        switch step {
        case .choice(let choice):
            correct = Answer.matches(given, choice.answer)
            expected = choice.answer
            why = choice.why
        case .build(let build):
            correct = Answer.matches(given, build.answer, alt: build.alt)
            expected = build.answer
            why = build.why
        case .listen(let listen):
            correct = Answer.matches(given, listen.answer)
            expected = listen.answer
            why = listen.why
        case .concept:
            return
        }

        graded += 1
        if correct {
            Haptics.correct()
        } else {
            wrong += 1
            Haptics.wrong()
        }
        feedback = Feedback(correct: correct, answer: expected, why: why)
    }

    /// Wrong steps come back once at the end of the queue.
    private func advance(afterWrong: Bool) {
        if afterWrong, let step, !requeued.contains(step.id) {
            requeued.insert(step.id)
            queue.append(step)
        }
        feedback = nil
        answer = nil
        if index + 1 >= queue.count {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { finished = true }
            Haptics.celebrate()
        } else {
            index += 1
        }
    }

    /// The chat to try next: one this lesson warms up for, else the suggested neighbour.
    private var chatInvite: (scene: RehearsalScene, linked: Bool)? {
        guard offersChat else { return nil }
        let plan = purchases.plan
        if let linked = SceneLibrary.scenes.first(where: { scene in
            scene.warmUps.contains { $0.lessonID == lesson.id } && Access.scene(scene.id, plan: plan)
        }) {
            return (linked, true)
        }
        return SceneLibrary.suggestedScene(in: progress.rehearsal, plan: plan).map { ($0, false) }
    }

    private func award() {
        guard !awarded else { return }
        awarded = true
        progress.complete(lesson: lesson.id, xp: earnedXP)
        Analytics.track("lesson_completed", ["lesson_id": lesson.id, "unit": unit.number,
                                             "accuracy": Int((accuracy * 100).rounded()), "xp": earnedXP])
    }
}

// MARK: - Feedback panel

private struct FeedbackPanel: View {
    let correct: Bool
    let answer: String
    let why: String
    let unit: Unit
    let onContinue: () -> Void

    private var tint: Color { correct ? Theme.benar : Theme.salah }

    var body: some View {
        VStack {
            Spacer()
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    CharacterPortrait(characterID: Cast.tutorID, tint: tint, size: 48, expression: correct ? .happy : .neutral)
                        .overlay(alignment: .topTrailing) {
                            if correct {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(Theme.kunyit)
                                    .bob(3, period: 1.4, tilt: 12)
                                    .offset(x: 8, y: -6)
                            }
                        }
                        .bob(correct ? 3 : 1, period: correct ? 0.9 : 2.4)
                    Text(correct ? "Benar!" : "Belum tepat")
                        .font(.display(24, .semibold))
                        .foregroundStyle(tint)
                    Spacer()
                    SpeakerButton(text: answer, tint: tint)
                }
                if !correct {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Jawaban:")
                            .font(.rounded(12, .heavy))
                            .foregroundStyle(tint)
                        Text(answer)
                            .font(.display(19))
                            .foregroundStyle(Theme.ink)
                    }
                    .pastelCard(tint, padding: 12, radius: 16)
                }
                Text(why)
                    .font(.ui(14))
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)

                ChunkyButton(title: "Lanjut", color: correct ? Theme.benar : unit.color) {
                    onContinue()
                }
            }
            .padding(22)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Theme.card)
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(LinearGradient(colors: [tint.opacity(0.14), tint.opacity(0.03)], startPoint: .top, endPoint: .bottom))
                    DriftField(color: tint, count: 6, seed: correct ? 5 : 6, maxSize: 30, opacity: 0.12)
                        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                }
                .shadow(color: Theme.ink.opacity(0.12), radius: 22, y: -6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(tint.opacity(0.3), lineWidth: 2)
            )
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Completion

private struct CompletionView: View {
    let unit: Unit
    let xp: Int
    let accuracy: Double
    let invite: (scene: RehearsalScene, linked: Bool)?
    let onChat: (RehearsalScene) -> Void
    let onDone: () -> Void

    var body: some View {
        ZStack {
            VStack(spacing: 18) {
                Spacer(minLength: 8)
                CharacterPortrait(characterID: Cast.tutorID, tint: unit.color, size: invite == nil ? 132 : 104, expression: .happy)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(Theme.kunyit)
                            .bob(4, period: 1.6, tilt: 12)
                            .offset(x: 10, y: -6)
                    }
                    .bob(3, period: 2.4)
                    .appearIn(0)
                VStack(spacing: 4) {
                    Text("Bagus sekali!")
                        .font(.display(32, .semibold))
                        .foregroundStyle(Theme.ink)
                    Text("Lesson done!")
                        .font(.ui(15))
                        .foregroundStyle(Theme.inkSoft)
                }
                .appearIn(1)
                HStack(spacing: 12) {
                    ScoreTile(value: "+\(xp)", label: "XP", symbol: "bolt.fill", tint: Theme.kunyit)
                    ScoreTile(value: "\(Int((accuracy * 100).rounded()))%", label: "accuracy", symbol: "target", tint: Theme.sawah)
                }
                .appearIn(2)
                if let invite {
                    ChatInviteCard(scene: invite.scene, linked: invite.linked)
                        .padding(.horizontal, 20)
                        .appearIn(4, offset: 30)
                }
                Spacer(minLength: 8)
                VStack(spacing: 6) {
                    if let invite {
                        ChunkyButton(title: "Chat with \(invite.scene.character.name)", color: invite.scene.color.darker(0.08)) {
                            onChat(invite.scene)
                        }
                        Button {
                            Haptics.select()
                            onDone()
                        } label: {
                            Text("Maybe later")
                                .font(.system(.subheadline, design: .rounded, weight: .bold))
                                .foregroundStyle(Theme.inkSoft)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.plain)
                    } else {
                        ChunkyButton(title: "Selesai", color: unit.color) { onDone() }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
            ConfettiBurst()
        }
    }
}

/// "Now use it": the neighbour's place, their face, and their first line typing in.
private struct ChatInviteCard: View {
    let scene: RehearsalScene
    let linked: Bool

    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var typing = true

    private var line: String {
        let text = scene.node(scene.entry)?.them.text ?? "Halo!"
        return SlotFiller(profile: progress.rehearsal.profile, pack: .indonesian).fill(text)
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                PlaceIllustration(scene: scene, speaking: !typing, expression: .happy, compact: true)
                    .frame(height: 112)
                    .clipped()
                Text(linked ? "Now use it for real" : "Ready to try it out?")
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .foregroundStyle(scene.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.white.opacity(0.92), in: Capsule())
                    .padding(10)
            }
            HStack(alignment: .bottom, spacing: 8) {
                CharacterPortrait(characterID: scene.character.id, tint: scene.color, size: 40,
                                  speaking: !typing, expression: .happy, animated: !reduceMotion)
                    .bob(2, period: 2.2)
                ZStack(alignment: .leading) {
                    Text(line)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .opacity(typing ? 0 : 1)
                    if typing { TypingDots(tint: scene.color).transition(.opacity) }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.paper, in: ChatShape(mine: false))
                Spacer(minLength: 0)
            }
            .padding(12)
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.line))
        .shadow(color: Theme.kopi.opacity(0.1), radius: 12, y: 5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(scene.character.name) says \(line)")
        .task {
            guard !reduceMotion else { typing = false; return }
            try? await Task.sleep(for: .milliseconds(1400))
            withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) { typing = false }
            Haptics.bubble()
        }
    }
}

private struct ScoreTile: View {
    let value: String
    let label: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(tint)
            Text(value)
                .font(.rounded(22))
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(.ui(12))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(width: 110)
        .cardStyle(radius: 18, padding: 16)
    }
}

/// Kak Dewi, the tutor, says what this step is about in one friendly line.
private struct TutorLine: View {
    let step: Step
    let tint: Color
    var expression: CharacterExpression = .neutral

    private var line: String {
        switch step {
        case .concept: return "Here's the trick ✨"
        case .choice: return "Which one sounds right?"
        case .build: return "Put it together, pelan-pelan."
        case .listen: return "Listen closely…"
        }
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            CharacterPortrait(characterID: Cast.tutorID, tint: tint, size: 40, expression: expression)
            Text(line)
                .font(.rounded(15, .semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(ChatShape(mine: false).fill(Theme.card).shadow(color: Theme.kopi.opacity(0.08), radius: 6, y: 3))
                .id(line)
                .transition(.scale(scale: 0.85, anchor: .bottomLeading).combined(with: .opacity))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 6)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: line)
    }
}
