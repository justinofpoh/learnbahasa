# Learn Bahasa product audit

Learn Bahasa’s clearest promise is practice for everyday conversations in Indonesia, especially Bali. Seventeen units teach how sentences work. Fifteen illustrated conversations let learners listen, choose and build replies, type or speak independently, and take useful phrases into a real situation. Word-by-word explanations, a record of the learner’s own lines, and spaced review make those conversations more than scripted roleplay.

## Baseline

The audit traced the native app from first launch through Learn, Talk, Patterns, Phrases, Profile, Plus, and the conversation stages. It covered content models and validators, lesson and reply matching, audio and speech, saved lines and Recall, local progress and account sync, reminders, widgets, and deep links. On an isolated iPhone 17 Pro simulator running iOS 26.3, the default Learn screen showed its illustration, greeting, and a static example dialogue before any lesson or daily goal. Talk’s catalog repeated its portrait strip in the illustrated cards below. The screenshots also showed how much art and compact chrome the player and reference tabs reserve above their content. Source findings about live services, microphone accuracy, notifications, and physical-device performance require separate verification.

## Priorities

Impact describes the effect on learners. Effort is relative to this release. Confidence reflects direct source or simulator evidence. Analytics and learner interviews were outside this audit.

| Priority | Opportunity | Impact | Effort | Confidence |
| --- | --- | --- | --- | --- |
| P0 | Open with a two-turn conversation where a learner can order lunch, choose the spice level, hear Indonesian, retry with guidance, and move into the full guided chat. The baseline asks for seven pages and then defaults to listening. | High | Medium | High |
| P0 | Put a free or entitled next step, actual daily XP, streak, and lesson count in the first Learn viewport. Placement can otherwise send a free learner directly to a Plus lesson. Give the course a dedicated browse screen and surface Recall separately from the catalog. | High | Medium | High |
| P0 | Verify both optional sign-ins and the localized total-first subscription flow in the actual candidate build. Signed entitlement, provider completion, introductory eligibility, and the storefront each require their own checks. | High | Medium | High |
| P0 | Preserve the website’s habit data during iOS sync. The existing account document declares `web` but the decoder and coding keys omitted it, so a whole-document sync could drop it. | High | Low | High |
| P1 | Make the selected Recall scene and the displayed line count agree. Incorrect or hinted answers currently count toward the same first-try score and schedule as unaided recall. | High | Low | High |
| P1 | Keep speech recognition editable until Send. The current Perform input sends the partial transcript when listening stops, including on some failures. Treat interruption, denied permission, and late results as recoverable states. | High | Medium | High |
| P1 | Improve exercise semantics and contrast. Word tiles use tap gestures with invisible layout copies, some icon buttons fall short of 44 points, and core font helpers use fixed sizes. White on the main orange is about 4.2:1, and white on gold about 2.2:1. Use darker functional accents, scalable typography, labeled controls, and native selection semantics. | High | Medium | High |
| P1 | Group Talk around first or next conversation, Recall, and real-world follow-up. Make beginner and free choices identifiable without scrolling through duplicate catalogs. Keep illustration and character audio where they establish the setting. | High | Medium | High |
| P1 | Refresh the daily goal and streak at calendar boundaries and on foreground. Respect the subscription when suggesting content in widgets, and send widget taps to the activity being shown. | Medium | Low | High |
| P2 | Make Patterns searchable by concept and example. Phrases should search saved replies, trim the query, explain the empty saved-lines state, and retain stable identity. | Medium | Medium | High |
| P2 | Recommend one relevant conversation after a lesson and surface the affix-aware word dictionary from Learn and reference. Learners already have contextual audio and explanations in Talk. | Medium | Medium | High |
| P2 | Give the Live pocket card and check-in a clearer place in the progression. A single “Not yet” suppresses subsequent prompts and repeated positive responses can repeatedly award XP. Agree on reward and reminder behavior before changing it. | Medium | Medium | High |
| P2 | Profile needs clear blocked-notification recovery and safer editing when account sync updates fields during the sheet. Plus needs native management, restoration feedback, and predictable return to locked content. | Medium | Medium | High |
| P2 | Profile the real conversation bottlenecks on device. Repeated animated portraits, first-use audio indexing, and playback waits are concrete candidates. Baseline inspection establishes the code paths, with no frame-time or latency benchmark. | Medium | Medium | Medium |

## Experience by surface

| Surface | Preserve | Improve |
| --- | --- | --- |
| First launch and Learn | Warm paper palette, Ibu Wayan, bilingual greetings, curriculum and level choice | A real exchange before any setup, optional placement after the first win, clear lesson or available conversation and visible daily progress |
| Lessons | Brief concepts, varied retrieval, audio, gentle retries and replay | Accessible tiles, correct pronunciation target in listening feedback, and a specific follow-on action |
| Talk and scene overview | Local settings, character-specific language and branching dialogue, cultural tips and warm-ups | Clear catalog access and difficulty, one useful immediate action, replay in the right voice, and copy that works for each character |
| Watch, Rehearse and Perform | Gradual shift from modelled language to independent production and typed fallback | Less vertical chrome at accessibility sizes, explicit audio fallback, editable speech, and consistent controls |
| Recall and Live | Spaced practice on personal weak points, portable lines for real situations | Accurate review count and score, an understandable offline follow-up, and a consistent reward policy |
| Patterns and Phrases | Sentence-role explanations, bilingual reference and bundled audio | Search, access to earned lines, useful empty states, and continuity from lesson and chat |
| Profile, reminders and widgets | Optional sign-in, local progress, control of pace, sound and reminders | Permission recovery, current day and plan in widget recommendations, and deep links through first launch |
| Plus | Real localized StoreKit pricing, contextual entry, and access to restoration | Total-first pricing, an honest eligible trial disclosure, recognisable premium examples, and a consistent retry path |

A release check should distinguish bundled first-run learning from production account and StoreKit behavior. Both can be tested independently because an account is optional for learning and purchasing.

## Implemented in this pass

- Learn opens with an available next activity, daily XP and streak, and a distinct course browser. Home and Talk both use the count for the scene they open in Recall.
- Onboarding uses two authored Warung exchanges, bundled audio, a retry hint, and optional placement. The learner can go directly to guided practice or use Learn as a guest.
- Conversation overviews use less space for artwork and cards. The goal and next-stage action appear before the opening-line replay, warm-ups and local tip.
- Bahasa Plus uses an audible premium scene preview, full localized billing amounts, confirmed trial eligibility, and clear purchase and restoration states.
- The account flow uses the foreground iOS window for Google authentication, offers understandable failure messages, and retains existing web habit data during sync.

Simulator coverage includes a wrong onboarding reply followed by successful guided practice, guest access to a lesson, the scene overview and Watch handoff, and annual/monthly selection with USD and no-trial IDR previews. RevenueCat Test Store coverage includes a successful purchase, failed purchase, cancellation, and restore with no active purchase. TestFlight is needed to verify successful provider sign-ins and Apple sandbox transactions for the intended distribution build.
