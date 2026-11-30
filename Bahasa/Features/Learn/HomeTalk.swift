import SwiftUI

struct HomePractice: View {
    @EnvironmentObject private var events: EventRouter
    @Environment(\.dynamicTypeSize) private var textSize

    let scene: RehearsalScene?
    let lesson: Lesson?
    let recall: (scene: RehearsalScene, count: Int)?
    let openLesson: (Lesson) -> Void
    var openCourse: () -> Void = {}

    private struct Tile: Identifiable {
        let id: String
        let title: String
        let note: String
        let symbol: String
        let tint: Color
        let action: () -> Void
    }

    private var tiles: [Tile] {
        var out: [Tile] = []
        if let recall {
            out.append(Tile(id: "recall", title: "Review", note: "\(recall.count) \(recall.count == 1 ? "line" : "lines") due",
                            symbol: "arrow.triangle.2.circlepath", tint: Theme.indigo) {
                events.openScene(recall.scene.id, stage: .recall)
            })
        }
        if let lesson {
            out.append(Tile(id: "lesson", title: lesson.title, note: "Next lesson", symbol: "book.closed.fill",
                            tint: Theme.sambal) { openLesson(lesson) })
        }
        out.append(Tile(id: "talk", title: "Chats", note: "Every neighbour", symbol: AppTab.talk.symbol,
                        tint: Theme.laut) { events.tabRequest = .talk })
        out.append(Tile(id: "patterns", title: "Patterns", note: "How it works", symbol: AppTab.patterns.symbol,
                        tint: Theme.indigo) { events.tabRequest = .patterns })
        out.append(Tile(id: "phrases", title: "Phrases", note: "Handy lines", symbol: AppTab.phrases.symbol,
                        tint: Theme.jambu) { events.tabRequest = .phrases })
        return out
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Keep going")
                .font(.system(.title3, design: .rounded, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: textSize.isAccessibilitySize ? 1 : 2)
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Array(tiles.enumerated()), id: \.element.id) { index, tile in
                    Button {
                        Haptics.select()
                        tile.action()
                    } label: {
                        CuteTile(title: tile.title, note: tile.note, symbol: tile.symbol, tint: tile.tint, index: index)
                    }
                    .buttonStyle(.squish)
                    .accessibilityIdentifier("learn.tile.\(tile.id)")
                }
            }
            courseTile
        }
    }

    /// Full-width tile with a little row of unit badges marching along.
    private var courseTile: some View {
        Button {
            Haptics.select()
            openCourse()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "books.vertical.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(LinearGradient(colors: [Theme.kopi.lighter(0.15), Theme.kopi],
                                                             startPoint: .top, endPoint: .bottom)))
                    .shadow(color: Theme.kopi.opacity(0.3), radius: 5, y: 3)
                    .bob(2.5, period: 2.2, tilt: 5)
                VStack(alignment: .leading, spacing: 2) {
                    Text("The whole course")
                        .font(.system(.headline, design: .rounded, weight: .heavy))
                        .foregroundStyle(Theme.ink)
                    Text("\(Curriculum.units.count) units, greetings to Bali life")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(Theme.kopi)
                }
                Spacer(minLength: 4)
                HStack(spacing: -8) {
                    ForEach(Array(Curriculum.units.prefix(4).enumerated()), id: \.element.id) { i, unit in
                        UnitBadge(number: unit.number, tint: unit.color, size: 28)
                            .bob(2, period: 2, phase: Double(i) * 0.7)
                    }
                }
                .accessibilityHidden(true)
            }
            .padding(14)
            .background(Theme.kopi.opacity(0.10), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.kopi.opacity(0.18)))
        }
        .buttonStyle(.squish)
        .accessibilityIdentifier("learn.course")
    }
}

/// A soft pastel tile with a bobbing icon bubble.
struct CuteTile: View {
    let title: String
    let note: String
    let symbol: String
    let tint: Color
    var index: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(
                    Circle().fill(LinearGradient(colors: [tint.lighter(0.15), tint.darker(0.05)],
                                                 startPoint: .top, endPoint: .bottom))
                )
                .shadow(color: tint.opacity(0.3), radius: 5, y: 3)
                .bob(2.5, period: 2.4, phase: Double(index) * 0.9, tilt: 5)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(note)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(tint.darker(0.1))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 22, style: .continuous).fill(tint.opacity(0.11))
                SpinningFlower(color: tint.opacity(0.14), period: 18 + Double(index) * 3)
                    .frame(width: 64, height: 64)
                    .offset(x: 14, y: 14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(tint.opacity(0.18)))
        .accessibilityElement(children: .combine)
    }
}

/// Today's goal as a ring with a bouncing bolt, a cheery line, and streak and lesson chips.
struct CuteGoalCard: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        let goal = ProgressStore.dailyGoal
        let xp = progress.todayXP
        let met = xp >= goal
        let tint = met ? Theme.sawah : Theme.kunyit.darker(0.08)
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(tint.opacity(0.18), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: max(0.02, progress.goalFraction))
                    .stroke(tint, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress.goalFraction)
                Image(systemName: met ? "checkmark" : "bolt.fill")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundStyle(tint)
                    .bob(2.5, period: 1.6, tilt: 10)
            }
            .frame(width: 66, height: 66)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(met ? "Goal reached!" : "Today’s goal")
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .foregroundStyle(tint)
                Text("\(xp) / \(goal) XP")
                    .font(.system(.title2, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                HStack(spacing: 6) {
                    chip("\(progress.streak)", symbol: "flame.fill", tint: Theme.sambal)
                    chip("\(progress.lessonsDone)", symbol: "book.fill", tint: Theme.sawah)
                    if !met {
                        Text("\(goal - xp) to go")
                            .font(.system(.caption, design: .rounded, weight: .bold))
                            .foregroundStyle(Theme.inkSoft)
                            .lineLimit(1)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background {
            ZStack {
                LinearGradient(colors: [tint.opacity(0.14), Theme.card], startPoint: .topLeading, endPoint: .bottomTrailing)
                DriftField(color: tint, count: 6, seed: 9, maxSize: 30, opacity: 0.12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(tint.opacity(0.2)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today's goal: \(xp) of \(goal) XP. \(progress.streak) day streak. \(progress.lessonsDone) lessons done.")
    }

    private func chip(_ value: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol).font(.system(size: 11, weight: .bold))
            Text(value).font(.system(.caption, design: .rounded, weight: .heavy)).monospacedDigit()
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(tint.opacity(0.12), in: Capsule())
    }
}

struct HomeRow: View {
    let title: String
    var subtitle: String? = nil
    let symbol: String
    let tint: Color
    var characterID: String? = nil

    var body: some View {
        HStack(spacing: 8) {
            Group {
                if let characterID {
                    CharacterPortrait(characterID: characterID, tint: tint, size: 38, animated: false)
                } else {
                    Image(systemName: symbol)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(tint)
                        .frame(width: 30)
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(Theme.ink)
                if let subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 1)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.inkSoft)
                .accessibilityHidden(true)
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, subtitle == nil ? 5 : 9)
        .frame(minHeight: 46)
        .contentShape(Rectangle())
    }
}

extension SceneLibrary {
    static func suggestedScene(in progress: RehearsalState, plan: Plan) -> RehearsalScene? {
        let available = scenes.filter { Access.scene($0.id, plan: plan) }
        return available.min { progress.record($0.id).stars < progress.record($1.id).stars }
    }

    static func nextRecall(in progress: RehearsalState, plan: Plan) -> (scene: RehearsalScene, count: Int)? {
        let due = Dictionary(grouping: progress.due(), by: \.sceneID)
        return scenes.compactMap { scene -> (scene: RehearsalScene, count: Int)? in
            guard Access.scene(scene.id, plan: plan), let items = due[scene.id] else { return nil }
            return (scene, items.count)
        }.max { $0.count < $1.count }
    }
}
