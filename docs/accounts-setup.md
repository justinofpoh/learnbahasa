# Accounts setup: Sign in with Apple and Google (Supabase)

The iOS app and website share optional progress sync through Supabase. Lessons, conversations and purchases work without a Learn Bahasa account. Use these steps to configure or diagnose sign-in in a Release build.

## 1. Supabase project (free)
1. supabase.com → New project → name `learn-bahasa`, region **Southeast Asia (Singapore)**. Save the database password somewhere safe.
2. **SQL Editor** → paste all of `supabase/schema.sql` → Run.
3. **Project Settings › API**: copy the **Project URL** (`https://xxxx.supabase.co`) and the **anon public** key.
4. **Authentication › URL Configuration**:
   - Site URL: `https://learnbahasa.app/learn/`
   - Redirect URLs: add `https://learnbahasa.app/learn/`, `bahasa://auth-callback`, and `http://127.0.0.1:8765/learn/` (local testing).

## 2. Google
1. console.cloud.google.com → create project `Learn Bahasa` (no billing needed for sign-in).
2. **APIs & Services › OAuth consent screen**: External, app name "Learn Bahasa", support email hello@learnbahasa.app, authorised domain `learnbahasa.app`, privacy https://learnbahasa.app/privacy. Publish it (Testing mode only lets test users in).
3. **Credentials › Create credentials › OAuth client ID** → type **Web application**:
   - Authorised JavaScript origins: `https://learnbahasa.app`
   - Authorised redirect URIs: `https://xxxx.supabase.co/auth/v1/callback` (your project URL + `/auth/v1/callback`)
4. Copy the Client ID and Client secret → Supabase **Authentication › Providers › Google** → enable, paste both, save.
5. **iPhone app (so Google says "Learn Bahasa", not the Supabase address):** Credentials › Create credentials › OAuth client ID → type **iOS** → bundle ID `com.justinpoh.bahasa`. Copy its Client ID (`1234-abcd.apps.googleusercontent.com`).
   - Xcode › target › Build Settings: add a user-defined setting `GOOGLE_IOS_CLIENT_ID` = that Client ID (Debug and Release).
   - Supabase **Authentication › Providers › Google › Client IDs**: add the iOS Client ID after the Web one, comma-separated (`web-id,ios-id`). Leave "Skip nonce checks" off: the app sends a nonce.
   - The app then runs Google's own sign-in (PKCE, no secret) and hands Google's ID token to Supabase, like native Apple sign-in. With `GOOGLE_IOS_CLIENT_ID` empty it falls back to the Supabase web flow, which shows the supabase.co address.
   - The consent screen shows the app name and logo from **Branding**. Google shows them in full once the brand is verified (Branding › Verification); add a logo there.
   - The website still uses the Supabase web flow. Hiding the address there needs a Supabase custom domain (paid add-on, e.g. `auth.learnbahasa.app`).

## 3. Apple
In developer.apple.com › Certificates, Identifiers & Profiles:
1. **Identifiers › App IDs › com.justinpoh.bahasa** → enable **Sign in with Apple** (Xcode's automatic signing may already have done this from the entitlement).
2. **Identifiers › + › Services IDs** → `com.justinpoh.bahasa.web`, description "Learn Bahasa web" → enable Sign in with Apple → Configure:
   - Primary App ID: com.justinpoh.bahasa
   - Domains: `xxxx.supabase.co` and `learnbahasa.app`
   - Return URLs: `https://xxxx.supabase.co/auth/v1/callback`
3. **Keys › +** → name "Learn Bahasa Sign in with Apple" → enable Sign in with Apple (primary App ID com.justinpoh.bahasa) → download the `.p8` once. Note the **Key ID** and your **Team ID** (Y4648M7S2X).
4. Supabase **Authentication › Providers › Apple** → enable:
   - Client IDs: `com.justinpoh.bahasa.web,com.justinpoh.bahasa` (web Services ID first, then the app's bundle ID for native sign-in)
   - Secret key: generate it from the .p8 with Supabase's tool on that page (Team ID, Key ID, Services ID, .p8). Apple secrets expire after 6 months; set a reminder to renew.

## 4. Put the two public values in
- App: in Xcode › target › Build Settings, set `SUPABASE_HOST` to `xxxx.supabase.co` (no https://) and `SUPABASE_ANON_KEY` to the anon key, for both Debug and Release.
- Set `ACCOUNTS_ENABLED` to `YES` in the Release build used for TestFlight and review. Verify the resolved `AccountsEnabled`, `SupabaseHost`, `CFBundleIdentifier` and `CFBundleURLTypes` values in the archived app's `Info.plist`. Confirm the anon key is present without copying it into logs.
- Website: `site/learn/config.js` → `supabaseUrl: "https://xxxx.supabase.co"`, `supabaseAnonKey: "..."`, then redeploy.

## 5. App Store Connect privacy label
Add to the existing Purchases entry: Contact Info › Email Address, Identifiers › User ID, Contact Info › Name, User Content › Other User Content. All: App Functionality, **linked to the user**, not used for tracking.

## 6. Verify the production sign-in paths

1. In **Xcode Organizer**, locate the archive for the build submitted to App Review. Check the `Bahasa.app` signature with `codesign -d --entitlements - --xml /path/to/Bahasa.app`. The app identifier should be `Y4648M7S2X.com.justinpoh.bahasa` and `com.apple.developer.applesignin` should contain `Default`. If it is missing, enable Sign in with Apple for the App ID in Apple Developer, refresh the distribution provisioning profile and archive again. Inspect the profile as well as the signature.
2. In **Supabase › Authentication › URL Configuration**, confirm the exact app redirect is `bahasa://auth-callback`. In **Providers › Apple**, confirm the web Services ID `com.justinpoh.bahasa.web` is first and the native bundle ID `com.justinpoh.bahasa` is also listed. Native Apple sign-in exchanges an Apple ID token directly with Supabase. The expiring Apple client secret applies to the web OAuth flow.
3. In **Google Auth Platform › Audience**, verify the Google app is **External** and available to production users. In **Clients**, open the Web application OAuth client used by Supabase and verify the authorized redirect URI is `https://nwndbecvttzazmacrgfh.supabase.co/auth/v1/callback` for the current production project. In **Supabase › Authentication › Providers › Google**, verify the corresponding Web client ID and current client secret. The Google browser returns to Supabase first and then to the iOS app's custom scheme.
4. In **Supabase › Logs Explorer**, inspect Auth and API gateway events around the review timestamp and each provider test. Compare Apple `/auth/v1/token` with `grant_type=id_token` and Google's `/auth/v1/authorize`, `/auth/v1/callback` and `/auth/v1/token` with `grant_type=pkce`. Check database availability and compare the status and Auth error codes. A healthy `/auth/v1/health` today does not establish availability during review or successful token exchange. The iOS Console subsystem `com.justinpoh.bahasa` with category `Account` identifies the local authorization or exchange stage without logging credentials.
5. Install the intended TestFlight build on a signed-in physical iPhone and confirm guest access. In **Profile › Account**, use dedicated test identities for Apple and Google. Test cancellation, first authorization, return from Google's browser, sync status, app terminate and relaunch, sign-out, and repeat sign-in. Use a Google identity outside the project's OAuth test-user list and a fresh Apple authorization. Test an offline failure and check that the learner can return to learning. Remove any persisted test session before trying the other provider. Provide App Review the guest path and, if needed to exercise cloud sync, working review access in App Review Information.

References: [Apple entitlement diagnostics](https://developer.apple.com/documentation/bundleresources/diagnosing-issues-with-entitlements), [Supabase Apple setup](https://supabase.com/docs/guides/auth/social-sign-in/auth-apple), [Supabase Google setup](https://supabase.com/docs/guides/auth/social-sign-in/auth-google), [Supabase redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls), [Google OAuth audience settings](https://support.google.com/cloud/answer/15549945), [App Review information](https://developer.apple.com/help/app-review/before-submitting-for-review/complete-review/).
