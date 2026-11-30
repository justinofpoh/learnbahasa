import SwiftUI

struct LearnView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var purchases: PurchaseManager
    @EnvironmentObject private var events: EventRouter
    @State private var openLesson: Lesson?
    @State private var paywall: PaywallContext?
    @State private var didOpenLaunchLesson = false
    @State private var showCourse = false
    @AppStorage(Reminders.askedKey) private var reminderAsked = false

    private var greeting: (indo: String, en: String) {
        switch Calendar.current.component(.hour, from: Date()) {
        case ..<11: return ("Selamat pagi", "Good morning")
        case ..<15: return ("Selamat siang", "Good day")
        case ..<18: return ("Selamat sore", "Good afternoon")
        default: return ("Selamat malam", "Good evening")
        }
    }

    private var timeSymbol: (name: String, tint: Color) {
        switch Calendar.current.component(.hour, from: Date()) {
        case ..<11: return ("sun.horizon.fill", Theme.kunyit)
        case ..<15: return ("sun.max.fill", Theme.kunyit)
        case ..<18: return ("sunset.fill", Theme.sambal)
        default: return ("moon.stars.fill", Theme.indigo)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    header
                    let plan = purchases.plan
                    let next = progress.nextLesson(availableTo: plan)
                    let scene = SceneLibrary.suggestedScene(in: progress.rehearsal, plan: plan)
                    let placementUsesPlus = progress.nextLesson.map { !Access.lesson($0.lesson.id, plan: plan) } ?? false
                    let hasUnfinishedChat = scene.map { progress.rehearsal.record($0.id).stars == 0 } ?? false
                    let leadWithChat = next == nil || (placementUsesPlus && hasUnfinishedChat)

                    if let scene {
                        let stage = nextStage(for: scene)
                        ConversationHero(
                            scene: scene,
                            profile: progress.rehearsal.profile,
                            lesson: leadWithChat ? nil : next?.lesson,
                            chatActionTitle: stage == nil ? "Start chatting" : "Chat again",
                            startChat: { events.openScene(scene.id, stage: stage) },
                            startLesson: { if let next { open(next.lesson) } }
                        )
                        .appearIn(0)
                    } else if let next {
                        NextActivity(title: next.lesson.title, detail: "Unit \(next.unit.number) · \(next.unit.title)",
                                     actionTitle: progress.lessonsDone == 0 ? "Start lesson" : "Continue learning",
                                     symbol: "play.fill") {
                            open(next.lesson)
                        }
                    }

                    TimelineView(.everyMinute) { _ in
                        CuteGoalCard()
                    }
                    .appearIn(1)

                    HomePractice(
                        scene: nil,
                        lesson: leadWithChat ? next?.lesson : nil,
                        recall: SceneLibrary.nextRecall(in: progress.rehearsal, plan: plan),
                        openLesson: open,
                        openCourse: { showCourse = true }
                    )
                    .appearIn(2)
                    if !reminderAsked && (progress.lessonsDone > 0 || progress.rehearsal.scenes.values.contains { $0.stars > 0 }) {
                        Nudge(symbol: "bell.fill", tint: Theme.kopi, title: "Set a daily reminder",
                              note: "Practise at 7 pm. Change the time in Profile.") {
                            Task { await Reminders.shared.enable() }
                            reminderAsked = true
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showCourse) { CourseView(open: open) }
        }
        .fullScreenCover(item: $openLesson) { lesson in
            LessonPlayerView(lesson: lesson, unit: Curriculum.unit(for: lesson.id) ?? Curriculum.unit1)
        }
        .paywall($paywall)
        .onAppear {
            guard !didOpenLaunchLesson, let id = LaunchArgs.lesson, let lesson = Curriculum.lesson(id) else { return }
            didOpenLaunchLesson = true
            open(lesson)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(greeting.en)
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
                HStack(spacing: 10) {
                    Text(greeting.indo)
                        .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Image(systemName: timeSymbol.name)
                        .symbolRenderingMode(.multicolor)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(timeSymbol.tint)
                        .bob(3, period: 2.6, tilt: 8)
                        .accessibilityHidden(true)
                }
            }
            Spacer(minLength: 0)
            ProfileButton()
        }
        .padding(.bottom, 1)
    }

    private func nextStage(for scene: RehearsalScene) -> Stage? {
        progress.rehearsal.isUnlocked(.rehearse, scene: scene.id) ? .rehearse : nil
    }

    private func open(_ lesson: Lesson) {
        if Access.lesson(lesson.id, plan: purchases.plan) {
            openLesson = lesson
        } else if let unit = Curriculum.unit(for: lesson.id) {
            paywall = .unit(unit)
        }
    }
}

private struct NextActivity: View {
    let title: String
    let detail: String
    let actionTitle: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.pop()
            action()
        } label: {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Up next")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                    Text(title)
                        .font(.system(.title, design: .rounded, weight: .heavy))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(actionTitle)
                        .font(.subheadline.weight(.bold))
                        .padding(.top, 5)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .semibold))
                    .frame(width: 48, height: 48)
                    .background(.white.opacity(0.16), in: Circle())
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.white)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(Theme.sambalAction, in: RoundedRectangle(cornerRadius: 21))
        }
        .buttonStyle(.squish)
        .accessibilityLabel("\(actionTitle), \(title)")
        .accessibilityHint(detail)
        .accessibilityIdentifier("learn.next")
    }
}

private struct CourseView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var purchases: PurchaseManager

    let open: (Lesson) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                let nextID = progress.nextLesson(availableTo: purchases.plan)?.lesson.id
                ForEach(Curriculum.units) { unit in
                    UnitSection(unit: unit, nextLessonID: nextID,
                                plus: purchases.plan == .free && !Access.freeUnitNumbers.contains(unit.number),
                                open: open)
                }
            }
            .padding(20)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationTitle("Course")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

private struct UnitSection: View {
    @EnvironmentObject private var progress: ProgressStore

    let unit: Unit
    let nextLessonID: String?
    let plus: Bool
    let open: (Lesson) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                UnitBadge(number: unit.number, tint: unit.color, size: 40)
                    .bob(2, period: 2.4, phase: Double(unit.number) * 0.6, tilt: 4)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(unit.indoTitle)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text(unit.title)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 4)
                if plus {
                    Label("Plus", systemImage: "lock.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.sambalAction)
                } else {
                    let done = unit.lessons.filter { progress.isDone(lesson: $0.id) }.count
                    Text("\(done)/\(unit.lessons.count)")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(unit.lessons) { lesson in
                    if lesson.id != unit.lessons.first?.id { Divider().padding(.leading, 42) }
                    let done = progress.isDone(lesson: lesson.id)
                    let next = lesson.id == nextLessonID
                    Button {
                        Haptics.select()
                        open(lesson)
                    } label: {
                        HStack(spacing: 10) {
                            if plus && !done {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(Theme.inkSoft)
                                    .frame(width: 34, height: 34)
                            } else {
                                StatusDot(state: done ? .done : (next ? .next : .open),
                                          tint: unit.color, symbol: next ? "play.fill" : nil)
                            }
                            Text(lesson.title)
                                .font(.body.weight(.medium))
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 4)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.inkSoft)
                        }
                        .padding(.vertical, 6)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(lesson.title)
                    .accessibilityValue(plus ? "Requires Plus" : (done ? "Completed" : (next ? "Up next" : "")))
                }
            }
            .padding(.horizontal, 12)
            .background(unit.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(unit.color.opacity(0.18)))
        }
    }
}
