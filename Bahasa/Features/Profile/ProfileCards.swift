import SwiftUI

/// Settings-style row label with a little coloured tile behind the symbol.
struct TintedLabel: View {
    let title: String
    let symbol: String
    let tint: Color

    init(_ title: String, symbol: String, tint: Color) {
        self.title = title
        self.symbol = symbol
        self.tint = tint
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(tint, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityHidden(true)
            Text(title)
                .foregroundStyle(Theme.ink)
        }
    }
}

/// Top of Profile: your face on a warm card, your level, and three little stats.
struct ProfileHeroCard: View {
    let avatarID: String
    let name: String
    let level: LearnerLevel?

    @EnvironmentObject private var progress: ProgressStore

    private var chatsDone: Int { progress.rehearsal.scenes.values.filter { $0.stars > 0 }.count }

    var body: some View {
        VStack(spacing: 12) {
            CharacterPortrait(characterID: avatarID, tint: Cast.avatarTint(avatarID), size: 96, expression: .happy)
                .id(avatarID)
                .transition(.scale(scale: 0.8).combined(with: .opacity))
                .bob(3, period: 2.8)
            VStack(spacing: 4) {
                Text(name.isEmpty ? "Hai, kamu!" : "Hai, \(name)!")
                    .font(.rounded(24, .heavy))
                    .foregroundStyle(Theme.ink)
                if let level {
                    Text(level.title)
                        .font(.system(.caption, design: .rounded, weight: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(level.color, in: Capsule())
                }
            }
            HStack(spacing: 10) {
                stat(value: progress.streak, label: "day streak", symbol: "flame.fill", tint: Theme.sambal, index: 0)
                stat(value: chatsDone, label: "chats", symbol: "bubble.left.and.bubble.right.fill", tint: Theme.laut, index: 1)
                stat(value: progress.lessonsDone, label: "lessons", symbol: "book.fill", tint: Theme.sawah, index: 2)
            }
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                LinearGradient(colors: [Cast.avatarTint(avatarID).lighter(0.7), Theme.kunyit.lighter(0.75)],
                               startPoint: .top, endPoint: .bottom)
                DriftField(color: Cast.avatarTint(avatarID), count: 9, seed: 11, opacity: 0.14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
    }

    private func stat(value: Int, label: String, symbol: String, tint: Color, index: Int) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(tint)
                .bob(2, period: 2.2, phase: Double(index) * 1.1)
            Text("\(value)")
                .font(.rounded(20, .heavy))
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(.system(.caption2, design: .rounded, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// The Plus card on Profile. Free: neighbours peek out with lock badges and a shiny button.
/// Plus: a happy "you're in" card with the renewal note.
struct PlusProfileCard: View {
    /// e.g. "7-day free trial", when this Apple Account can still get one.
    let trial: String?
    let open: () -> Void

    @EnvironmentObject private var purchases: PurchaseManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var lockedScenes: [RehearsalScene] {
        var seen = Set<String>()
        return SceneLibrary.scenes.filter { scene in
            guard !Access.scene(scene.id, plan: .free), !seen.contains(scene.character.id) else { return false }
            seen.insert(scene.character.id)
            return true
        }
    }

    var body: some View {
        if purchases.isPlus { member } else { pitch }
    }

    // MARK: Free

    private var pitch: some View {
        let faces = Array(lockedScenes.prefix(5))
        return Button(action: open) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Bahasa Plus", systemImage: "sparkles")
                            .font(.system(.subheadline, design: .rounded, weight: .heavy))
                            .foregroundStyle(.white.opacity(0.95))
                        Text("Meet the whole neighbourhood")
                            .font(.rounded(22, .heavy))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if let trial {
                        Text(trial)
                            .font(.system(.caption, design: .rounded, weight: .heavy))
                            .foregroundStyle(Theme.sambalAction)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(.white, in: Capsule())
                            .rotationEffect(.degrees(4))
                            .bob(1.5, period: 2)
                    }
                }
                HStack(spacing: -10) {
                    ForEach(Array(faces.enumerated()), id: \.element.id) { index, scene in
                        CharacterPortrait(characterID: scene.character.id, tint: .white, size: 48,
                                          expression: .happy, animated: !reduceMotion)
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 8, weight: .heavy))
                                    .foregroundStyle(Theme.sambalAction)
                                    .frame(width: 17, height: 17)
                                    .background(.white, in: Circle())
                            }
                            .bob(3, period: 2.4, phase: Double(index) * 0.8)
                    }
                    Spacer(minLength: 0)
                }
                HStack {
                    Text(faces.isEmpty ? "Every chat, every lesson" : "\(faces.count) neighbours are waiting to chat")
                        .font(.system(.footnote, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                    Spacer(minLength: 8)
                    HStack(spacing: 5) {
                        Text("Take a look")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(.subheadline, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.sambalAction)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(.white, in: Capsule())
                    .overlay(Shine(running: !reduceMotion).clipShape(Capsule()))
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(HeroSurface(color: Theme.sambal, radius: 26, seed: 21))
            .shadow(color: Theme.sambal.opacity(0.3), radius: 14, y: 6)
        }
        .buttonStyle(.squish)
        .accessibilityLabel("Bahasa Plus. Meet the whole neighbourhood." + (trial.map { " \($0)." } ?? ""))
        .accessibilityHint("Opens the plans")
    }

    // MARK: Plus

    private var member: some View {
        HStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(.white.opacity(0.2), in: Circle())
                .bob(3, period: 2, tilt: 8)
            VStack(alignment: .leading, spacing: 3) {
                Text("Plus is on")
                    .font(.rounded(20, .heavy))
                    .foregroundStyle(.white)
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.9))
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .background(HeroSurface(color: Theme.sawah, radius: 26, seed: 22))
        .accessibilityElement(children: .combine)
    }

    private var note: String {
        guard let status = purchases.subscription else {
            return purchases.hasGrant ? "A gift from Learn Bahasa: every neighbour, every lesson" : "Every neighbour, every lesson."
        }
        let kind = status.productID == ProductIDs.annual ? "Yearly" : "Monthly"
        guard let date = status.expirationDate else { return kind }
        let when = date.formatted(date: .abbreviated, time: .omitted)
        return status.isInTrial ? "\(kind) · free trial until \(when)" : "\(kind) · renews \(when)"
    }
}

/// A soft light that sweeps across a button now and then.
struct Shine: View {
    var running: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !running)) { frame in
            GeometryReader { geo in
                let cycle = 3.2
                let t = running ? frame.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle) / cycle : 1
                let x = (t * 2.2 - 0.6) * geo.size.width
                LinearGradient(colors: [.clear, Theme.kunyit.opacity(0.35), .clear],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: geo.size.width * 0.45)
                    .rotationEffect(.degrees(18))
                    .offset(x: x)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
