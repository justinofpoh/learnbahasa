import AuthenticationServices
import SwiftUI

/// The learner's face in the top-right corner of every tab. Opens Profile.
struct ProfileButton: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var purchases: PurchaseManager
    @EnvironmentObject private var account: AccountManager
    @State private var open = false

    var body: some View {
        Button {
            Haptics.select()
            open = true
        } label: {
            let id = progress.profile.avatar.isEmpty ? Cast.defaultAvatar : progress.profile.avatar
            CharacterPortrait(characterID: id, tint: Cast.avatarTint(id), size: 46, animated: false)
                .overlay(alignment: .bottomTrailing) {
                    if purchases.isPlus {
                        Image(systemName: "sparkles")
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(.white)
                            .frame(width: 18, height: 18)
                            .background(Circle().fill(Theme.sambal))
                            .overlay(Circle().stroke(.white, lineWidth: 1.5))
                            .offset(x: 3, y: 3)
                    }
                }
        }
        .buttonStyle(.squish)
        .accessibilityLabel("Profile")
        .sheet(isPresented: $open) {
            ProfileSheet()
                .environmentObject(progress)
                .environmentObject(purchases)
                .environmentObject(account)
                .presentationDragIndicator(.visible)
        }
    }
}

/// Everything about you in one sheet: your look, details, level, chat speed, Plus and help.
struct ProfileSheet: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var purchases: PurchaseManager
    @EnvironmentObject private var account: AccountManager
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss
    @AppStorage("bahasa.onboarded") private var onboarded = true
    @AppStorage(ChatPace.storageKey) private var pace: ChatPace = .normal
    @AppStorage(ChatPace.waitKey) private var waitForMe = false
    @AppStorage(Reminders.enabledKey) private var reminderOn = false
    @AppStorage(Haptics.enabledKey) private var hapticsOn = true
    @AppStorage(SoundFX.enabledKey) private var sfxOn = true
    @State private var reminderTime: Date = {
        let t = Reminders.shared.time
        return Calendar.current.date(bySettingHour: t.hour ?? 19, minute: t.minute ?? 0, second: 0, of: Date()) ?? Date()
    }()
    @State private var draft = LearnerProfile()
    @State private var initialProfile = LearnerProfile()
    @State private var paywall: PaywallContext?
    @State private var restoring = false
    @State private var restoreNote: String?
    @State private var plusTrial: String?

    private var avatarID: String { draft.avatar.isEmpty ? Cast.defaultAvatar : draft.avatar }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 16) {
                        ProfileHeroCard(avatarID: avatarID, name: draft.name, level: LearnerLevel(rawValue: draft.level))
                        Text("Pick your look")
                            .font(.system(.subheadline, design: .rounded, weight: .bold))
                            .foregroundStyle(Theme.inkSoft)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                            ForEach(Cast.avatars, id: \.id) { a in
                                Button {
                                    Haptics.select()
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { draft.avatar = a.id }
                                } label: {
                                    CharacterPortrait(characterID: a.id, tint: a.tint, size: 58, animated: false)
                                        .overlay(Circle().stroke(a.id == avatarID ? Theme.sambal : .clear, lineWidth: 3).padding(-4))
                                }
                                .buttonStyle(.squish)
                                .accessibilityLabel("Look \(a.id.replacingOccurrences(of: "you-", with: ""))")
                                .accessibilityAddTraits(a.id == avatarID ? .isSelected : [])
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .listRowBackground(Color.clear)
                }

                Section {
                    PlusProfileCard(trial: plusTrial) {
                        Haptics.select()
                        paywall = .general
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section {
                    if purchases.isPlus {
                        Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                            TintedLabel("Manage subscription", symbol: "creditcard.fill", tint: Theme.indigo)
                        }
                        .foregroundStyle(Theme.ink)
                    }
                    Button {
                        Task { await restore() }
                    } label: {
                        HStack {
                            TintedLabel("Restore purchases", symbol: "arrow.clockwise", tint: Theme.laut)
                            Spacer()
                            if restoring { ProgressView() }
                        }
                    }
                    .foregroundStyle(Theme.ink)
                    .disabled(restoring)
                } footer: {
                    if let restoreNote { Text(restoreNote) }
                }

                if account.isAvailable { accountSection }

                Section {
                    TextField("Your name", text: $draft.name)
                        .textInputAutocapitalization(.words)
                    Picker("From", selection: $draft.country) {
                        Text("Not set").tag("")
                        ForEach(SceneLibrary.pack.countries, id: \.local) { c in
                            Text(c.local == c.en ? c.en : "\(c.en) · \(c.local)").tag(c.local)
                        }
                    }
                    TextField("Where you live (e.g. Canggu)", text: $draft.city)
                } header: {
                    Text("About you")
                } footer: {
                    Text("Your details fill the lines you say: \"Saya dari \(draft.country.isEmpty ? "…" : draft.country)\".")
                }

                Section {
                    Picker("Level", selection: $draft.level) {
                        if draft.level < 0 { Text("Not set").tag(-1) }
                        ForEach(LearnerLevel.allCases) { l in
                            Text(l.title).tag(l.rawValue)
                        }
                    }
                    Picker("Chat speed", selection: $pace) {
                        ForEach(ChatPace.allCases) { p in
                            Label(p.title, systemImage: p.symbol).tag(p)
                        }
                    }
                    Toggle(isOn: $waitForMe) { TintedLabel("Wait for me", symbol: "hand.raised.fill", tint: Theme.laut) }
                        .tint(Theme.sambal)
                    Toggle(isOn: Binding(
                        get: { hapticsOn },
                        set: { on in
                            hapticsOn = on
                            if on { Haptics.correct() }
                        })) { TintedLabel("Haptics", symbol: "iphone.radiowaves.left.and.right", tint: Theme.jambu) }
                        .tint(Theme.sambal)
                    Toggle(isOn: Binding(
                        get: { sfxOn },
                        set: { on in
                            sfxOn = on
                            if on { SoundFX.correct.play() }
                        })) { TintedLabel("Sound effects", symbol: "music.note", tint: Theme.kunyit) }
                        .tint(Theme.sambal)
                    Toggle(isOn: Binding(
                        get: { reminderOn },
                        set: { on in
                            reminderOn = on
                            Task { if on { reminderOn = await Reminders.shared.enable() } else { Reminders.shared.disable() } }
                        })) { TintedLabel("Daily reminder", symbol: "bell.fill", tint: Theme.sambal) }
                        .tint(Theme.sambal)
                    if reminderOn {
                        DatePicker("Remind me at", selection: Binding(
                            get: { reminderTime },
                            set: { date in
                                reminderTime = date
                                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                                Reminders.shared.setTime(hour: c.hour ?? 19, minute: c.minute ?? 0)
                            }), displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Learning")
                } footer: {
                    Text("\(pace.note). With \"Wait for me\", listening chats stop after each line until you tap Next. Haptics are the small taps you feel on answers and buttons. Sound effects are soft and follow your silent switch.")
                }

                Section {
                    Link(destination: URL(string: "mailto:\(LegalLinks.email)")!) {
                        TintedLabel("Email us", symbol: "envelope.fill", tint: Theme.laut)
                    }
                    Link(destination: LegalLinks.support) {
                        TintedLabel("Help", symbol: "questionmark", tint: Theme.sawah)
                    }
                    Link(destination: LegalLinks.privacy) {
                        TintedLabel("Privacy", symbol: "hand.raised.fill", tint: Theme.indigo)
                    }
                    Button {
                        save()
                        onboarded = false
                        dismiss()
                    } label: {
                        TintedLabel("Show the welcome again", symbol: "sparkles", tint: Theme.kunyit)
                    }
                }
                .foregroundStyle(Theme.ink)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        save()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .tint(Theme.sambal)
        .onAppear {
            initialProfile = progress.profile
            draft = initialProfile
        }
        .onChange(of: progress.profile) { _, profile in
            // Incorporate changes from sign-in or sync for fields the learner has not edited.
            if draft.name == initialProfile.name { draft.name = profile.name }
            if draft.country == initialProfile.country { draft.country = profile.country }
            if draft.city == initialProfile.city { draft.city = profile.city }
            if draft.avatar == initialProfile.avatar { draft.avatar = profile.avatar }
            if draft.level == initialProfile.level { draft.level = profile.level }
            initialProfile = profile
        }
        .paywall($paywall)
        .task {
            guard !purchases.isPlus else { return }
            if purchases.products.isEmpty { await purchases.loadProducts() }
            if let annual = purchases.annualProduct { plusTrial = await purchases.trialDescription(for: annual) }
        }
    }

    @ViewBuilder
    private var accountSection: some View {
        Section {
            if let user = account.account {
                HStack(spacing: 12) {
                    GlossyIcon(symbol: user.provider == "apple" ? "apple.logo" : "person.crop.circle.badge.checkmark",
                               tint: user.provider == "apple" ? Theme.ink : Theme.laut, size: 38, floats: false)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Signed in with \(user.provider == "google" ? "Google" : user.provider == "apple" ? "Apple" : "email")")
                            .font(.rounded(16, .bold))
                            .foregroundStyle(Theme.ink)
                        if let email = displayEmail(user.email) {
                            Text(email)
                                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                .foregroundStyle(Theme.laut)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .textSelection(.enabled)
                                .accessibilityLabel("Email, \(email)")
                        }
                        Label(syncNote, systemImage: "arrow.triangle.2.circlepath")
                            .font(.ui(12))
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
                .padding(.vertical, 2)
                Button {
                    Task { await account.sync() }
                } label: {
                    Label("Sync now", systemImage: "arrow.triangle.2.circlepath")
                }
                .foregroundStyle(Theme.ink)
                .disabled(account.syncState == .syncing)
                Button("Sign out") { Task { await account.signOut() } }
                    .foregroundStyle(Theme.ink)
                Button("Delete account", role: .destructive) { confirmDelete = true }
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    SignInWithAppleButton(.signIn) { request in
                        account.prepare(request)
                    } onCompletion: { result in
                        Task { await account.finishApple(result) }
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Button {
                        Task { await account.signInWithGoogle() }
                    } label: {
                        HStack(spacing: 8) {
                            Text("G").font(.system(size: 18, weight: .heavy)).foregroundStyle(Color(hex: 0x4285F4))
                            Text("Continue with Google").font(.system(size: 17, weight: .semibold))
                        }
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(.white))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 4)
                .disabled(account.busy)
                if account.busy {
                    ProgressView("Signing in…")
                        .tint(Theme.sambal)
                }
            }
        } header: {
            Text("Account")
        } footer: {
            Text(account.account == nil
                 ? "Optional. Save your progress and pick it up on learnbahasa.app or a new phone."
                 : "Your lessons, chats and saved lines are backed up to your account.")
        }
        .alert("Delete your account?", isPresented: $confirmDelete) {
            Button("Delete", role: .destructive) { Task { _ = await account.deleteAccount() } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your saved progress online is deleted for good. This phone keeps its own copy. Bahasa Plus isn't cancelled; manage it in your Apple subscriptions.")
        }
        .alert("Account", isPresented: Binding(get: { account.error != nil }, set: { if !$0 { account.error = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(account.error ?? "")
        }
    }

    /// The account's email. Apple's "Hide My Email" relay addresses are shown as such, not as gibberish.
    private func displayEmail(_ email: String?) -> String? {
        guard let email, !email.isEmpty else { return nil }
        if email.hasSuffix("@privaterelay.appleid.com") { return "Private email (Hide My Email)" }
        return email
    }

    private var syncNote: String {
        switch account.syncState {
        case .idle: return "Progress syncs automatically"
        case .syncing: return "Syncing…"
        case .synced(let date): return "Synced \(date.formatted(date: .omitted, time: .shortened))"
        case .failed: return "Couldn't sync. Check your connection."
        }
    }

    private func save() {
        let profile = draft
        guard profile != initialProfile else { return }
        progress.mutateRehearsal { state in
            if profile.name != initialProfile.name { state.profile.name = profile.name }
            if profile.country != initialProfile.country { state.profile.country = profile.country }
            if profile.city != initialProfile.city { state.profile.city = profile.city }
            if profile.avatar != initialProfile.avatar { state.profile.avatar = profile.avatar }
            if profile.level != initialProfile.level { state.profile.level = profile.level }
        }
    }

    private func restore() async {
        restoring = true
        restoreNote = nil
        let result = await purchases.restore()
        restoring = false
        switch result {
        case .success(let plan):
            restoreNote = plan == .plus ? "Plus is back on." : "No subscription found for this Apple ID."
            if plan == .plus { Haptics.correct() }
        case .failure:
            restoreNote = "Couldn't reach the App Store. Check your connection and try again."
        }
    }
}

/// The four starting levels picked in onboarding.
enum LearnerLevel: Int, CaseIterable, Identifiable {
    case new = 0, fewWords, getBy, chat

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .new: return "Brand new"
        case .fewWords: return "A few words"
        case .getBy: return "I can get by"
        case .chat: return "I can chat"
        }
    }

    var note: String {
        switch self {
        case .new: return "Halo is all I've got"
        case .fewWords: return "Terima kasih, satu, dua…"
        case .getBy: return "I can order food and ask prices"
        case .chat: return "Small talk, past and future"
        }
    }

    var color: Color {
        switch self {
        case .new: return Theme.sawah
        case .fewWords: return Theme.kunyit
        case .getBy: return Theme.laut
        case .chat: return Theme.indigo
        }
    }

    /// The first Learn unit that's still worth doing at this level.
    var startUnit: Int {
        switch self {
        case .new, .fewWords: return 1
        case .getBy: return 3
        case .chat: return 5
        }
    }

    /// A sensible chat speed to start with.
    var pace: ChatPace {
        switch self {
        case .new, .fewWords: return .relaxed
        case .getBy: return .normal
        case .chat: return .local
        }
    }
}
