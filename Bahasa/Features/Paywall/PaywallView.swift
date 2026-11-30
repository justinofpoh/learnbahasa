import RevenueCat
import StoreKit
import SwiftUI

enum PaywallContext: Identifiable {
    case scene(RehearsalScene)
    case unit(Unit)
    case general
    case firstChat(RehearsalScene)

    var id: String {
        switch self {
        case .firstChat(let scene): return "first." + scene.id
        case .scene(let scene): return "scene." + scene.id
        case .unit(let unit): return "unit." + unit.id
        case .general: return "general"
        }
    }

    var headline: String {
        switch self {
        case .scene(let scene): return "Talk with \(scene.character.name)"
        case .unit(let unit): return unit.title
        case .firstChat: return "Ready for the next conversation?"
        case .general: return "Speak Indonesian with confidence"
        }
    }

    var subtitle: String {
        switch self {
        case .scene: return "Hear how the conversation starts, then practise your own replies with Plus."
        case .unit(let unit): return "Continue to Unit \(unit.number) and unlock the full course."
        case .firstChat: return "Keep going with conversations for more everyday moments."
        case .general: return "Rehearse everyday conversations before you have them in real life."
        }
    }

    /// The neighbour who greets first in the paywall's parade.
    var leadScene: RehearsalScene? {
        switch self {
        case .scene(let scene): return scene
        default: return nil
        }
    }
}

private struct PlanOption: Identifiable {
    let id: String
    let title: String
    let price: String
    let period: String
    let trial: String?
    let product: StoreProduct?
    /// "$1.67" — the yearly price spread over 12 months. Annual plans only, shown small.
    var perMonth: String? = nil
    /// Percent saved against paying monthly for a year. Annual plans only.
    var savings: Int? = nil

    var billedAmount: String { "\(price) per \(period)" }
}

struct PaywallView: View {
    var context: PaywallContext = .general

    @EnvironmentObject private var purchases: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var textSize

    @State private var options: [PlanOption] = []
    @State private var selectedID = ProductIDs.annual
    @State private var busy = false
    @State private var alert: AlertInfo?
    @State private var showManage = false

    private struct AlertInfo: Identifiable {
        let id = UUID()
        let title: String
        let message: String
        var closesPaywall = false
    }

    private var preview: Bool { LaunchArgs.paywallPreview }
    private var active: Bool { purchases.isPlus && !preview }
    private var selected: PlanOption? { options.first { $0.id == selectedID } ?? options.first }

    var body: some View {
        GeometryReader { geometry in
            page(compact: geometry.size.height < 670)
        }
        .background(Theme.paper.ignoresSafeArea())
        .task { await loadPlans() }
        .onAppear { Analytics.track("paywall_viewed", ["context": context.id]) }
        .alert(item: $alert) { info in
            Alert(title: Text(info.title), message: Text(info.message), dismissButton: .default(Text("OK")) {
                if info.closesPaywall { dismiss() }
            })
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
    }

    private func page(compact: Bool) -> some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: compact ? 14 : 20) {
                    if active {
                        heading(compact: compact)
                        membership
                    } else {
                        NeighbourParade(lead: context.leadScene, compact: compact)
                        heading(compact: compact)
                        if !compact { perks }
                        plans
                        if let selected, let trial = selected.trial {
                            trialTimeline(trial: trial, plan: selected)
                        }
                    }
                    if active || selected == nil || textSize.isAccessibilitySize {
                        if !active, let selected { checkout(for: selected, compact: compact) }
                        legalLinks
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 18)
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
            }
            if !active, let selected, !textSize.isAccessibilitySize {
                Divider().overlay(Theme.line)
                VStack(spacing: 0) {
                    checkout(for: selected, compact: compact)
                    legalLinks
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
                .background(Theme.card)
            }
        }
    }

    private var topBar: some View {
        HStack {
            Label("Bahasa Plus", systemImage: "sparkles")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(Theme.sambalAction)
            Spacer()
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: 44, height: 44)
                .background {
                    Circle().fill(Theme.line.opacity(0.65)).frame(width: 32, height: 32)
                }
                .contentShape(Rectangle())
                .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 12)
        .padding(.top, 6)
    }

    private func heading(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(active ? "You have Plus" : context.headline)
                .font(.system(compact ? .title : .largeTitle, design: .rounded, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(active ? "The full course and every conversation are open." : context.subtitle)
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var perks: some View {
        VStack(alignment: .leading, spacing: 11) {
            perk("bubble.left.and.bubble.right.fill", tint: Theme.laut, "Chat with every neighbour", index: 0)
            perk("book.fill", tint: Theme.sawah, "The whole course, start to finish", index: 1)
            perk("hand.thumbsup.fill", tint: Theme.kunyit, "Cancel anytime in Settings", index: 2)
        }
    }

    private func perk(_ symbol: String, tint: Color, _ text: String, index: Int) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(tint, in: Circle())
                .accessibilityHidden(true)
            Text(text)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Theme.ink)
        }
        .appearIn(index + 1, offset: 10)
    }

    /// Today → when the trial ends. Only shown for a plan with a free trial.
    private func trialTimeline(trial: String, plan: PlanOption) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(spacing: 0) {
                Image(systemName: "gift.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(Theme.sawah, in: Circle())
                Rectangle()
                    .fill(Theme.line)
                    .frame(width: 2, height: 22)
                Image(systemName: "calendar")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.inkSoft)
                    .frame(width: 26, height: 26)
                    .background(Theme.line, in: Circle())
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Today").font(.system(.subheadline, design: .rounded, weight: .bold)).foregroundStyle(Theme.ink)
                    Text("Your \(trial) starts. Everything opens.").font(.footnote).foregroundStyle(Theme.inkSoft)
                }
                .frame(minHeight: 40, alignment: .top)
                VStack(alignment: .leading, spacing: 1) {
                    Text("When the trial ends").font(.system(.subheadline, design: .rounded, weight: .bold)).foregroundStyle(Theme.ink)
                    Text("\(plan.billedAmount), unless you cancel before.").font(.footnote).foregroundStyle(Theme.inkSoft)
                }
                .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.sawah.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var plans: some View {
        if options.isEmpty {
            switch purchases.loadState {
            case .failed(let message):
                VStack(alignment: .leading, spacing: 8) {
                    Text(message).font(.subheadline).foregroundStyle(Theme.inkSoft)
                    Button("Try again") { Task { await loadPlans(retry: true) } }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.sambalAction)
                        .frame(minHeight: 44, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            default:
                ProgressView("Loading plans…")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, minHeight: 60)
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Choose a plan")
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(options) { option in
                    planRow(option)
                }
                Text("Subscriptions renew automatically. Manage or cancel in Apple Account settings at least 24 hours before the current period ends.")
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
            }
        }
    }

    private func planRow(_ option: PlanOption) -> some View {
        let chosen = option.id == selected?.id
        return Button {
            Haptics.select()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { selectedID = option.id }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                let layout = textSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                    : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
                layout {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle().strokeBorder(chosen ? Theme.sambalAction : Theme.line, lineWidth: 2)
                            if chosen {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .heavy))
                                    .foregroundStyle(.white)
                                    .frame(width: 24, height: 24)
                                    .background(Theme.sambalAction, in: Circle())
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(width: 24, height: 24)
                        .accessibilityHidden(true)
                        Text(option.title)
                            .font(.system(.headline, design: .rounded, weight: .heavy))
                            .foregroundStyle(Theme.ink)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: textSize.isAccessibilitySize ? .leading : .trailing, spacing: 0) {
                        Text(option.price)
                            .font(.system(.title2, design: .rounded, weight: .heavy))
                            .foregroundStyle(Theme.ink)
                        Text("per \(option.period)")
                            .font(.footnote)
                            .foregroundStyle(Theme.inkSoft)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                if option.trial != nil || option.perMonth != nil {
                    HStack(spacing: 8) {
                        if let trial = option.trial {
                            Label(trial, systemImage: "gift.fill")
                                .font(.system(.caption, design: .rounded, weight: .bold))
                                .foregroundStyle(Theme.sawah)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Theme.sawah.opacity(0.12), in: Capsule())
                        }
                        Spacer(minLength: 0)
                        if let perMonth = option.perMonth {
                            Text("Just \(perMonth) a month")
                                .font(.caption)
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    .padding(.leading, textSize.isAccessibilitySize ? 0 : 34)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .frame(minHeight: 66)
            .background(chosen ? Theme.sambalAction.opacity(0.06) : Theme.card, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(chosen ? Theme.sambalAction : Theme.line,
                                                                   lineWidth: chosen ? 2 : 1))
            .overlay(alignment: .topTrailing) {
                if let savings = option.savings {
                    Text("Save \(savings)%")
                        .font(.system(.caption, design: .rounded, weight: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.kunyit.darker(0.12), in: Capsule())
                        .rotationEffect(.degrees(-4))
                        .offset(x: -14, y: -11)
                        .bob(1.5, period: 2.2)
                }
            }
            .scaleEffect(chosen ? 1 : 0.98)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(busy)
        .padding(.top, option.savings == nil ? 0 : 6)
        .accessibilityLabel([option.title, option.billedAmount, option.trial, option.savings.map { "save \($0) percent" }]
            .compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(chosen ? .isSelected : [])
        .accessibilityIdentifier("paywall.plan.\(option.id)")
    }

    private func checkout(for plan: PlanOption, compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    checkoutAmount(plan, compact: compact).fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 0)
                    subscribeButton.fixedSize(horizontal: true, vertical: false)
                }
                VStack(alignment: .leading, spacing: 8) {
                    checkoutAmount(plan, compact: compact)
                    subscribeButton.frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            Text(plan.trial.map { "Includes a \($0). Cancel at least 24 hours before it ends to avoid being charged." }
                 ?? "Billed through your Apple Account. Auto-renews until cancelled.")
                .font(.footnote)
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func checkoutAmount(_ plan: PlanOption, compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(compact ? plan.price : plan.billedAmount)
                .font(.system(.title3, design: .rounded, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .accessibilityLabel(plan.billedAmount)
                .accessibilityIdentifier("paywall.billing")
            let timing = plan.trial == nil ? "Total billed" : "Billed after trial"
            Text(compact ? "Per \(plan.period) · \(timing)" : timing)
                .font(.caption)
                .foregroundStyle(Theme.inkSoft)
        }
    }

    private var subscribeButton: some View {
        Button {
            Task { await buy() }
        } label: {
            Group {
                if busy { ProgressView().tint(.white) }
                else { Text("Subscribe").font(.system(.headline, design: .rounded, weight: .bold)) }
            }
            .padding(.horizontal, 20)
            .frame(minWidth: 130, minHeight: 48)
            .foregroundStyle(.white)
        }
        .buttonStyle(ChunkyButtonStyle(color: Theme.sambalAction))
        .fixedSize()
        .disabled(busy)
        .accessibilityIdentifier("paywall.subscribe")
    }

    private var legalLinks: some View {
        let layout = textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(FlowLayout(spacing: 16, lineSpacing: 0))
        return layout {
            Button("Restore Purchases") { Task { await restore() } }
                .disabled(busy)
                .accessibilityIdentifier("paywall.restore")
            Link("Terms of Use", destination: LegalLinks.terms)
                .accessibilityIdentifier("paywall.terms")
            Link("Privacy Policy", destination: LegalLinks.privacy)
                .accessibilityIdentifier("paywall.privacy")
        }
        .buttonStyle(PaywallLinkStyle())
    }

    private var membership: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Active subscription", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(Theme.sawah)
            if let status = purchases.subscription, let expiration = status.expirationDate {
                let label = status.isInTrial ? "Trial ends" : (status.willRenew ? "Renews" : "Ends")
                Text("\(label) \(expiration.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
            }
            Button("Manage subscription") { showManage = true }
                .buttonStyle(PaywallLinkStyle())
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line))
    }

    private func loadPlans(retry: Bool = false) async {
        #if DEBUG
        if preview {
            options = Self.sampleOptions
            return
        }
        #endif
        guard !active else { return }
        if retry || purchases.products.isEmpty { await purchases.loadProducts() }
        var built: [PlanOption] = []
        for product in purchases.products {
            guard let period = product.subscriptionPeriod else { continue }
            let duration = PurchaseManager.periodDescription(period)
            let title: String
            switch (period.unit, period.value) {
            case (.year, 1): title = "Annual"
            case (.month, 1): title = "Monthly"
            case (.week, 1): title = "Weekly"
            default: title = duration.capitalized
            }
            let trial = await purchases.trialDescription(for: product)
            let yearly = period.unit == .year && period.value == 1
            built.append(PlanOption(id: product.productIdentifier, title: title,
                                    price: product.localizedPriceString, period: duration,
                                    trial: trial, product: product,
                                    perMonth: yearly ? product.localizedPricePerMonth : nil,
                                    savings: yearly ? purchases.annualSavingsPercent() : nil))
        }
        options = built
        if !built.contains(where: { $0.id == selectedID }), let first = built.first { selectedID = first.id }
    }

    private func buy() async {
        guard !busy, let product = selected?.product else { return }
        busy = true
        defer { busy = false }
        switch await purchases.purchase(product) {
        case .success:
            Haptics.correct()
            Analytics.track("plus_purchased", ["product": product.productIdentifier])
            alert = AlertInfo(title: "Bahasa Plus is on", message: "Every conversation and lesson is open.",
                              closesPaywall: true)
        case .pending:
            alert = AlertInfo(title: "Waiting for approval", message: "Plus opens once Apple approves the purchase.")
        case .processing:
            alert = AlertInfo(title: "Purchase is processing",
                              message: "We’re checking your Plus access. If it doesn’t appear shortly, tap Restore Purchases.")
        case .cancelled:
            break
        case .failed(let message):
            Haptics.wrong()
            alert = AlertInfo(title: "Purchase didn’t go through", message: message)
        }
    }

    private func restore() async {
        guard !busy, !preview else { return }
        busy = true
        defer { busy = false }
        switch await purchases.restore() {
        case .success(.plus):
            Haptics.correct()
            alert = AlertInfo(title: "Purchases restored", message: "Bahasa Plus is back on.", closesPaywall: true)
        case .success:
            alert = AlertInfo(title: "Nothing to restore", message: "This Apple Account has no active Bahasa Plus subscription.")
        case .failure(let error):
            let message = PurchaseManager.recoveryMessage(for: error, fallback: "Check that you’re using the Apple Account you subscribed with, then try again.")
            alert = AlertInfo(title: "Couldn’t restore purchases", message: message)
        }
    }

    #if DEBUG
    private static var sampleOptions: [PlanOption] {
        let prices: (annual: String, monthly: String, perMonth: String)
        switch LaunchArgs.string("paywallCurrency") {
        case "IDR": prices = ("Rp399.000", "Rp69.000", "Rp33.250")
        case "EUR": prices = ("22,99 €", "3,99 €", "1,92 €")
        default: prices = ("$19.99", "$3.49", "$1.67")
        }
        return [
            PlanOption(id: ProductIDs.annual, title: "Annual", price: prices.annual, period: "year",
                       trial: LaunchArgs.flag("paywallNoTrial") ? nil : "7-day free trial", product: nil,
                       perMonth: prices.perMonth, savings: PurchaseManager.savingsPercent(monthlyPrice: 3.49, annualPrice: 19.99)),
            PlanOption(id: ProductIDs.monthly, title: "Monthly", price: prices.monthly, period: "month",
                       trial: nil, product: nil)
        ]
    }
    #endif
}

private struct PaywallLinkStyle: ButtonStyle {
    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.inkSoft)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

extension View {
    func paywall(_ context: Binding<PaywallContext?>) -> some View {
        sheet(item: context) { ctx in
            PaywallView(context: ctx)
        }
    }
}

struct PlusBadge: View {
    var size: CGFloat = 22

    var body: some View {
        Image(systemName: "sparkles")
            .font(.system(size: size * 0.5, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(Theme.sambal))
            .overlay(Circle().stroke(.white, lineWidth: 2))
            .accessibilityLabel("Bahasa Plus")
    }
}

/// A row of neighbours bobbing on a warm card; they take turns saying hello.
private struct NeighbourParade: View {
    let lead: RehearsalScene?
    var compact: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var progress: ProgressStore
    @State private var talker = 0

    private var profile: LearnerProfile { progress.rehearsal.profile }

    private struct Face: Identifiable {
        let id: String
        let tint: Color
        let line: String
    }

    private var faces: [Face] {
        let filler = SlotFiller(profile: profile, pack: .indonesian)
        var seen = Set<String>()
        var out: [Face] = []
        for scene in (lead.map { [$0] } ?? []) + SceneLibrary.scenes where !seen.contains(scene.character.id) {
            seen.insert(scene.character.id)
            let opener = scene.node(scene.entry)?.them.text ?? "Halo!"
            out.append(Face(id: scene.character.id, tint: scene.color,
                            line: Self.firstSentence(filler.fill(opener))))
        }
        return Array(out.prefix(compact ? 5 : 6))
    }

    /// "Silakan, Kak, lihat-lihat dulu!" → kept; long openers are cut at the first ! ? or .
    private static func firstSentence(_ text: String) -> String {
        guard let end = text.firstIndex(where: { "!?.".contains($0) }) else { return text }
        return String(text[...end])
    }

    var body: some View {
        let faces = faces
        VStack(spacing: 8) {
            if faces.indices.contains(talker) {
                Text(faces[talker].line)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(.white, in: ChatShape(mine: false))
                    .shadow(color: Theme.kopi.opacity(0.12), radius: 6, y: 3)
                    .id(talker)
                    .transition(.scale(scale: 0.6, anchor: .bottom).combined(with: .opacity))
            }
            HStack(spacing: -8) {
                ForEach(Array(faces.enumerated()), id: \.element.id) { index, face in
                    let on = index == talker
                    CharacterPortrait(characterID: face.id, tint: face.tint, size: on ? 60 : 48,
                                      speaking: on, expression: .happy, animated: !reduceMotion)
                        .bob(on ? 5 : 3, period: 2.4, phase: Double(index) * 0.9)
                        .zIndex(on ? 1 : 0)
                }
            }
        }
        .padding(.vertical, compact ? 14 : 20)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                LinearGradient(colors: [Theme.kunyit.lighter(0.55), Theme.sambal.lighter(0.62)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                DriftField(color: Theme.sambal, count: 10, seed: 4, opacity: 0.16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your neighbours saying hello")
        .task(id: reduceMotion) {
            guard !reduceMotion, faces.count > 1 else { return }
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(2300)) } catch { return }
                withAnimation(.spring(response: 0.45, dampingFraction: 0.68)) {
                    talker = (talker + 1) % faces.count
                }
            }
        }
    }
}
