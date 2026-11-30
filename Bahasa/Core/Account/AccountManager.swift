import AuthenticationServices
import Combine
import CryptoKit
import Foundation
import OSLog
import RevenueCat
import Supabase
import UIKit

/// Optional sign-in (Apple or Google) through Supabase, so progress follows the learner to
/// learnbahasa.app and to a new phone. Without sign-in the app works exactly as before.
///
/// Config: `SupabaseHost` (e.g. `abcd.supabase.co`) and `SupabaseAnonKey` in Info.plist, from the
/// `SUPABASE_HOST` / `SUPABASE_ANON_KEY` build settings. Empty = accounts are hidden.
@MainActor
final class AccountManager: ObservableObject {
    enum SyncState: Equatable {
        case idle, syncing
        case synced(Date)
        case failed(String)
    }

    struct Account: Equatable {
        let id: UUID
        let email: String?
        let provider: String
    }

    @Published private(set) var account: Account?
    @Published private(set) var syncState: SyncState = .idle
    @Published private(set) var busy = false
    @Published var error: String?

    let client: SupabaseClient?
    private weak var progress: ProgressStore?
    private weak var purchases: PurchaseManager?
    private var changes: AnyCancellable?
    private var applyingRemote = false
    private var appleNonce: String?

    static let callback = URL(string: "bahasa://auth-callback")!
    private static let logger = Logger(subsystem: "com.justinpoh.bahasa", category: "Account")

    var isAvailable: Bool { client != nil }

    init() {
        let host = (Bundle.main.object(forInfoDictionaryKey: "SupabaseHost") as? String ?? "").trimmingCharacters(in: .whitespaces)
        let key = (Bundle.main.object(forInfoDictionaryKey: "SupabaseAnonKey") as? String ?? "").trimmingCharacters(in: .whitespaces)
        // ACCOUNTS_ENABLED (build setting) switches sign-in on. Keep it NO until the Supabase project in
        // SUPABASE_HOST exists and Apple + Google sign-in have been tested on a device (docs/accounts-setup.md).
        let enabled = (Bundle.main.object(forInfoDictionaryKey: "AccountsEnabled") as? String ?? "").uppercased() == "YES"
        if enabled, !host.isEmpty, !key.isEmpty, !host.hasPrefix("$("), !key.hasPrefix("$("),
           let url = URL(string: "https://" + host), url.host == host {
            client = SupabaseClient(supabaseURL: url, supabaseKey: key)
        } else {
            client = nil
            if enabled { Self.logger.error("Account service build configuration is incomplete") }
        }
    }

    /// Call once at launch with the app's progress store.
    func start(progress: ProgressStore, purchases: PurchaseManager? = nil) {
        guard let client, self.progress == nil else { return }
        self.progress = progress
        self.purchases = purchases
        if let user = client.auth.currentUser { signedIn(user) }
        // Push local changes a few seconds after they settle.
        changes = progress.objectWillChange
            .filter { [weak self] _ in self?.applyingRemote == false && self?.account != nil }
            .debounce(for: .seconds(4), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                Task { await self?.sync() }
            }
        Task {
            for await (event, session) in client.auth.authStateChanges {
                switch event {
                case .signedIn, .initialSession, .tokenRefreshed, .userUpdated:
                    if let user = session?.user { signedIn(user) }
                case .signedOut, .userDeleted:
                    account = nil
                    syncState = .idle
                    purchases?.applyGrant(until: nil)
                default:
                    break
                }
            }
        }
        if account != nil { Task { await sync() } }
    }

    private func signedIn(_ user: User) {
        let provider = (user.appMetadata["provider"]?.stringValue) ?? "email"
        let new = Account(id: user.id, email: user.email, provider: provider)
        guard account != new else { return }
        account = new
        // Plus follows the account: RevenueCat links purchases to this user ID.
        if Purchases.isConfigured {
            let email = user.email
            Analytics.identify(userID: user.id.uuidString.lowercased(), email: email, provider: provider)
            Task {
                _ = try? await Purchases.shared.logIn(user.id.uuidString.lowercased())
                // Shows who the subscription belongs to in RevenueCat's customer view and lets support
                // find it by email. The App User ID (the account's ID) is what actually carries Plus.
                if let email, !email.isEmpty { Purchases.shared.attribution.setEmail(email) }
            }
        }
    }

    // MARK: Sign in with Apple (native sheet)

    /// Fills the Apple request with scopes and a hashed nonce.
    func prepare(_ request: ASAuthorizationAppleIDRequest) {
        error = nil
        let nonce = Self.randomNonce()
        appleNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = Self.sha256(nonce)
    }

    func finishApple(_ result: Result<ASAuthorization, Error>) async {
        let nonce = appleNonce
        appleNonce = nil
        guard let client, !busy else { return }
        switch result {
        case .failure(let e):
            guard (e as? ASAuthorizationError)?.code != .canceled else { return }
            Self.logFailure(e, stage: "Apple authorization")
            error = "Apple couldn't complete sign-in. Check your Apple Account in Settings and try again. You can keep learning on this phone."
        case .success(let auth):
            guard let nonce, let credential = auth.credential as? ASAuthorizationAppleIDCredential,
                  let tokenData = credential.identityToken, let token = String(data: tokenData, encoding: .utf8) else {
                Self.logger.error("Apple sign-in returned without an identity token or an active request")
                error = "Apple sign-in didn't finish. Open Sign in with Apple and try again."
                return
            }
            busy = true
            defer { busy = false }
            do {
                let session = try await client.auth.signInWithIdToken(
                    credentials: .init(provider: .apple, idToken: token, nonce: nonce))
                signedIn(session.user)
                if let given = credential.fullName?.givenName, let progress, progress.profile.name.isEmpty {
                    progress.mutateRehearsal { $0.profile.name = given }
                }
                await sync()
            } catch {
                Self.logFailure(error, stage: "Apple token exchange")
                self.error = Self.friendly(error, provider: "Apple")
            }
        }
    }

    /// Plain-language sign-in errors. Network and server problems never show raw codes.
    static func friendly(_ error: Error, provider: String) -> String {
        let ns = error as NSError
        let offline: Set<Int> = [NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorTimedOut]
        let unreachable: Set<Int> = [NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost, NSURLErrorDNSLookupFailed,
                                     NSURLErrorSecureConnectionFailed, NSURLErrorBadServerResponse]
        if ns.domain == NSURLErrorDomain, offline.contains(ns.code) {
            return "You're offline. Sign in when you're connected; your progress stays safe on this phone."
        }
        if ns.domain == NSURLErrorDomain, unreachable.contains(ns.code) {
            return "Sign-in isn't available right now. Please try again later; your progress stays safe on this phone."
        }
        if let issue = error as? GoogleAuthenticationPresentation.Failure {
            if issue == .callback {
                return "Google couldn't return to Learn Bahasa. Restart sign-in or keep learning on this phone."
            }
            return "Couldn't open Google sign-in. Try again from Profile or keep learning on this phone."
        }
        if let auth = error as? AuthError {
            switch auth {
            case .pkceGrantCodeExchange:
                return "\(provider) sign-in didn't finish. Start again from Profile. Your progress stays on this phone."
            case .api(_, let code, _, let response) where response.statusCode >= 500
                || [.unexpectedAudience, .oauthProviderNotSupported, .signupDisabled, .unexpectedFailure].contains(code):
                return "Account sync with \(provider) is unavailable right now. Please try again later. You can keep learning here."
            default:
                break
            }
        }
        return "Couldn't sign in with \(provider). Try again or keep learning on this phone."
    }

    /// Keep callback URLs, provider payloads and credentials out of device logs.
    private static func logFailure(_ error: Error, stage: String) {
        switch error {
        case let issue as GoogleAuthenticationPresentation.Failure:
            logger.error("\(stage, privacy: .public): \(issue.rawValue, privacy: .public)")
        case let AuthError.api(_, code, _, response):
            logger.error("\(stage, privacy: .public): HTTP \(response.statusCode, privacy: .public), Auth code \(code.rawValue, privacy: .private)")
        case AuthError.pkceGrantCodeExchange:
            logger.error("\(stage, privacy: .public): PKCE callback or code exchange failed")
        default:
            let system = error as NSError
            logger.error("\(stage, privacy: .public): \(system.domain, privacy: .public) (\(system.code, privacy: .public))")
        }
    }

    // MARK: Google

    /// The **iOS** OAuth client ID from Google Cloud (bundle `com.justinpoh.bahasa`), from the
    /// `GOOGLE_IOS_CLIENT_ID` build setting. When set, the app talks to Google directly, so Google's
    /// sheet says "continue to Learn Bahasa" instead of showing the Supabase project address.
    /// Empty = the older Supabase web flow.
    private static let googleIOSClientID: String? = {
        let id = (Bundle.main.object(forInfoDictionaryKey: "GoogleIOSClientID") as? String ?? "")
            .trimmingCharacters(in: .whitespaces)
        return id.isEmpty || id.hasPrefix("$(") ? nil : id
    }()

    func signInWithGoogle() async {
        guard let client, !busy else { return }
        error = nil
        busy = true
        defer { busy = false }
        do {
            let session: Session
            if let clientID = Self.googleIOSClientID {
                let nonce = Self.randomNonce()
                let tokens = try await Self.googleTokens(clientID: clientID, nonceHash: Self.sha256(nonce))
                session = try await client.auth.signInWithIdToken(
                    credentials: .init(provider: .google, idToken: tokens.idToken, accessToken: tokens.accessToken, nonce: nonce))
            } else {
                let presentation = try GoogleAuthenticationPresentation(in: .shared)
                let callback = Self.callback
                session = try await client.auth.signInWithOAuth(provider: .google, redirectTo: callback, launchFlow: { url in
                    try await presentation.open(url, callback: callback)
                })
            }
            signedIn(session.user)
            await sync()
        } catch {
            if error is CancellationError || (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin { return }
            Self.logFailure(error, stage: "Google sign-in")
            self.error = Self.friendly(error, provider: "Google")
        }
    }

    /// Google's own OAuth for installed apps: authorization code + PKCE, no client secret.
    /// Returns Google's ID token, which Supabase then verifies (nonce included).
    private static func googleTokens(clientID: String, nonceHash: String) async throws -> (idToken: String, accessToken: String?) {
        let prefix = clientID.replacingOccurrences(of: ".apps.googleusercontent.com", with: "")
        guard let redirect = URL(string: "com.googleusercontent.apps.\(prefix):/oauth2redirect") else {
            throw GoogleAuthenticationPresentation.Failure.start
        }
        let verifier = randomNonce(length: 64)
        let challenge = Data(SHA256.hash(data: Data(verifier.utf8))).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        let state = randomNonce()

        var authorize = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        authorize.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirect.absoluteString),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "openid email profile"),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "nonce", value: nonceHash),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "prompt", value: "select_account")
        ]
        guard let authorizeURL = authorize.url else { throw GoogleAuthenticationPresentation.Failure.start }

        let presentation = try await GoogleAuthenticationPresentation(in: .shared)
        let result = try await presentation.open(authorizeURL, callback: redirect)
        let items = URLComponents(url: result, resolvingAgainstBaseURL: false)?.queryItems ?? []
        guard items.first(where: { $0.name == "state" })?.value == state,
              let code = items.first(where: { $0.name == "code" })?.value else {
            throw GoogleAuthenticationPresentation.Failure.callback
        }

        var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let form: [(String, String)] = [
            ("code", code), ("client_id", clientID), ("redirect_uri", redirect.absoluteString),
            ("grant_type", "authorization_code"), ("code_verifier", verifier)
        ]
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        request.httpBody = form
            .map { "\($0)=\($1.addingPercentEncoding(withAllowedCharacters: allowed) ?? $1)" }
            .joined(separator: "&")
            .data(using: .utf8)

        struct TokenResponse: Decodable {
            let id_token: String?
            let access_token: String?
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let tokens = try? JSONDecoder().decode(TokenResponse.self, from: data),
              let idToken = tokens.id_token else {
            throw GoogleAuthenticationPresentation.Failure.token
        }
        return (idToken, tokens.access_token)
    }

    // MARK: Sync

    private struct Row: Codable {
        let user_id: UUID
        let data: SyncDocument
    }

    /// Pulls the account's progress, merges it into this phone, and pushes the merged result back.
    /// Reads this account's Plus grant (giveaway or comp) and hands it to PurchaseManager.
    func refreshGrant() async {
        guard let client, let account else {
            purchases?.applyGrant(until: nil)
            return
        }
        struct GrantRow: Decodable { let plus_until: Date }
        do {
            let rows: [GrantRow] = try await client.from("plus_grants").select("plus_until")
                .eq("user_id", value: account.id).execute().value
            guard self.account?.id == account.id else { return }
            purchases?.applyGrant(until: rows.first?.plus_until)
        } catch {
            Self.logFailure(error, stage: "Plus grant")
        }
    }

    func sync() async {
        await refreshGrant()
        guard let client, let progress, let account, syncState != .syncing else { return }
        syncState = .syncing
        do {
            let rows: [Row] = try await client.from("progress").select().eq("user_id", value: account.id).execute().value
            guard self.account?.id == account.id else { return }
            if let remote = rows.first?.data {
                let merged = SyncMerge.merge(local: (progress.state, progress.rehearsal), remote: remote)
                applyingRemote = true
                progress.adopt(merged)
                applyingRemote = false
            }
            var doc = SyncMerge.document(progress: progress.state, rehearsal: progress.rehearsal)
            doc.web = rows.first?.data.web   // the website's streak and review state: kept, never dropped
            try await client.from("progress").upsert(Row(user_id: account.id, data: doc)).execute()
            guard self.account?.id == account.id else { return }
            syncState = .synced(Date())
        } catch {
            guard self.account?.id == account.id else { return }
            syncState = .failed(error.localizedDescription)
        }
    }

    // MARK: Sign out and delete

    func signOut() async {
        guard let client else { return }
        try? await client.auth.signOut()
        account = nil
        syncState = .idle
        purchases?.applyGrant(until: nil)
        if Purchases.isConfigured, !(Purchases.shared.isAnonymous) { _ = try? await Purchases.shared.logOut() }
        Analytics.reset()
    }

    /// Deletes the account and its saved progress (this phone keeps its own copy).
    func deleteAccount() async -> Bool {
        guard let client, account != nil else { return false }
        busy = true
        defer { busy = false }
        do {
            try await client.rpc("delete_my_account").execute()
            await signOut()
            return true
        } catch {
            self.error = "Couldn't delete the account: \(error.localizedDescription)"
            return false
        }
    }

    // MARK: Nonce helpers

    private static func randomNonce(length: Int = 32) -> String {
        let chars = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var out = ""
        var generator = SystemRandomNumberGenerator()
        for _ in 0..<length { out.append(chars[Int(generator.next() % UInt64(chars.count))]) }
        return out
    }

    private static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}

/// Presents the OAuth browser from the app's live window and returns only the app's auth callback.
@MainActor
private final class GoogleAuthenticationPresentation: NSObject, ASWebAuthenticationPresentationContextProviding {
    enum Failure: String, Error {
        case window, start, callback, token
    }

    private let window: UIWindow

    init(in application: UIApplication) throws {
        guard let window = application.connectedScenes.compactMap({ scene -> UIWindow? in
            guard let scene = scene as? UIWindowScene, scene.activationState == .foregroundActive else { return nil }
            return scene.keyWindow
        }).first else { throw Failure.window }
        self.window = window
        super.init()
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor { window }

    func open(_ url: URL, callback: URL) async throws -> URL {
        let (responses, continuation) = AsyncThrowingStream<URL, Error>.makeStream()
        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: callback.scheme) { result, error in
            if let error { continuation.finish(throwing: error) }
            else if let result {
                continuation.yield(result)
                continuation.finish()
            } else { continuation.finish(throwing: Failure.callback) }
        }
        session.presentationContextProvider = self
        // Keep Google sign-in separate from Safari's browsing data so iOS can open it directly.
        session.prefersEphemeralWebBrowserSession = true
        guard session.start() else { throw Failure.start }
        defer { session.cancel() }

        var iterator = responses.makeAsyncIterator()
        let result = try await iterator.next()
        try Task.checkCancellation()
        guard let result, result.scheme == callback.scheme, result.host == callback.host, result.path == callback.path else {
            throw Failure.callback
        }
        return result
    }
}
