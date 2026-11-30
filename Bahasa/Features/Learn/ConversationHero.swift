import SwiftUI

/// The Learn home's lead card: a tiny looping chat with the next neighbour, so the
/// learner sees straight away that the course leads to a real conversation.
/// When a lesson comes first, a little path shows lesson → chat.
struct ConversationHero: View {
    let scene: RehearsalScene
    let profile: LearnerProfile
    /// The lesson to do first, or nil when the chat itself is next.
    let lesson: Lesson?
    let chatActionTitle: String
    let startChat: () -> Void
    let startLesson: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible = false
    /// 0 typing · 1 their line · 2 your reply · 3 both happy.
    @State private var beat = 2

    private var opening: SceneNode? { scene.node(scene.entry) }

    private var theirLine: String { opening?.them.text ?? "Halo!" }

    private var yourLine: String {
        let filler = SlotFiller(profile: profile, pack: .indonesian)
        let reply = opening?.naturals.first { !$0.text.contains("{") } ?? opening?.naturals.first
        return reply.map { filler.fill($0.text) } ?? "Halo!"
    }

    private var animating: Bool { visible && !reduceMotion && scenePhase == .active }

    var body: some View {
        Group {
            if #available(iOS 18, *) {
                card.onScrollVisibilityChange(threshold: 0.5) { visible = $0 }
            } else {
                card
                    .onAppear { visible = true }
                    .onDisappear { visible = false }
            }
        }
        .task(id: animating) { await loop() }
    }

    // MARK: Loop

    private func loop() async {
        guard animating else {
            beat = 2
            return
        }
        let steps: [(beat: Int, ms: Int)] = [(0, 1100), (1, 2100), (2, 1500), (3, 2300)]
        while !Task.isCancelled {
            for step in steps {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { beat = step.beat }
                do { try await Task.sleep(for: .milliseconds(step.ms)) } catch { return }
            }
        }
    }

    // MARK: Card

    private var card: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                PlaceIllustration(scene: scene, speaking: beat == 1,
                                  expression: beat == 3 ? .happy : .neutral, compact: true)
                    .frame(height: 150)
                    .clipped()
                Label("Your next chat", systemImage: "bubble.left.and.bubble.right.fill")
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .foregroundStyle(scene.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.92), in: Capsule())
                    .shadow(color: Theme.kopi.opacity(0.12), radius: 6, y: 2)
                    .padding(12)
            }

            VStack(alignment: .leading, spacing: 14) {
                miniChat
                titles
                if let lesson { path(to: lesson) }
                actions
            }
            .padding(16)
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Theme.line))
        .shadow(color: Theme.kopi.opacity(0.10), radius: 16, y: 6)
        .accessibilityIdentifier("learn.next")
    }

    // MARK: Mini chat

    private var miniChat: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 8) {
                CharacterPortrait(characterID: scene.character.id, tint: scene.color, size: 40,
                                  speaking: beat == 1, expression: beat == 3 ? .happy : .neutral,
                                  animated: animating)
                    .bob(beat == 3 ? 3 : 1.5, period: beat == 3 ? 0.9 : 2.6)
                ZStack(alignment: .leading) {
                    Text(theirLine)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .opacity(beat == 0 ? 0 : 1)
                    if beat == 0 { TypingDots(tint: scene.color).transition(.opacity) }
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(Theme.paper, in: ChatShape(mine: false))
                Spacer(minLength: 24)
            }

            HStack(alignment: .bottom, spacing: 6) {
                Spacer(minLength: 56)
                ZStack(alignment: .topLeading) {
                    Text(yourLine)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 9)
                        .background(scene.color, in: ChatShape(mine: true))
                    Image(systemName: "sparkles")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.kunyit)
                        .offset(x: -12, y: -10)
                        .scaleEffect(beat == 3 ? 1 : 0.2)
                        .opacity(beat == 3 ? 1 : 0)
                }
                .scaleEffect(beat >= 2 ? 1 : 0.6, anchor: .bottomTrailing)
                .opacity(beat >= 2 ? 1 : 0)
                Text("you")
                    .font(.system(.caption2, design: .rounded, weight: .heavy))
                    .foregroundStyle(scene.color)
                    .opacity(beat >= 2 ? 1 : 0)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(scene.character.name) says \(theirLine). You reply \(yourLine).")
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(scene.titleEn)
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("with \(scene.character.name)")
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft)
        }
    }

    // MARK: Lesson → chat path

    private func path(to lesson: Lesson) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Theme.sambalAction, in: Circle())
                .bob(2, period: 1.6)
            Text(lesson.title)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .layoutPriority(1)
            MarchingDots(tint: scene.color, running: animating)
                .frame(height: 6)
                .frame(minWidth: 24)
            CharacterPortrait(characterID: scene.character.id, tint: scene.color, size: 30, animated: false)
        }
        .padding(10)
        .background(scene.color.opacity(0.08), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(lesson.title), then chat with \(scene.character.name)")
    }

    // MARK: Actions

    @ViewBuilder
    private var actions: some View {
        if let lesson {
            VStack(spacing: 10) {
                ChunkyButton(title: "Start “\(lesson.title)”", color: Theme.sambalAction, action: startLesson)
                Button {
                    Haptics.select()
                    startChat()
                } label: {
                    Text("or jump into the chat")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(scene.color)
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.plain)
            }
        } else {
            ChunkyButton(title: chatActionTitle, color: scene.color.darker(0.08), action: startChat)
        }
    }
}

// MARK: - Bits

/// Three dots bouncing in turn, like someone typing.
struct TypingDots: View {
    var tint: Color

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30)) { frame in
            let time = frame.date.timeIntervalSinceReferenceDate
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    let rise = max(0, sin(time * 9 - Double(index) * 0.9))
                    Circle()
                        .fill(tint.opacity(0.4 + 0.5 * rise))
                        .frame(width: 7, height: 7)
                        .offset(y: -4 * rise)
                }
            }
        }
        .frame(width: 36, height: 20)
    }
}

/// A dotted line whose dots march toward the chat.
struct MarchingDots: View {
    var tint: Color
    var running: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !running)) { frame in
            let shift = running ? frame.date.timeIntervalSinceReferenceDate * 18 : 0
            Canvas { ctx, size in
                let gap: CGFloat = 10
                var x = CGFloat(shift.truncatingRemainder(dividingBy: Double(gap))) - gap
                while x < size.width {
                    if x > 0 {
                        let r: CGFloat = 2.4
                        ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: size.height / 2 - r, width: r * 2, height: r * 2)),
                                 with: .color(tint.opacity(0.55)))
                    }
                    x += gap
                }
            }
        }
    }
}
