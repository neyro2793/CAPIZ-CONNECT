# Project Architecture

## Status and implemented foundation

**Assessment date:** 2026-12-11. **Current scope:** Phase 0/1 remain historically complete. Version `0.3.0-beta.1+3` includes the controlled local content expansion and a **hosted development Phase 2 foundation** for optional Supabase authentication, identity, scoped roles, audit, authoritative geography, moderated suggestions, and published content. Four migrations are applied to the authorized `capiz-connect-dev` project; 85 pgTAP assertions passed, including 20 suggestion/publication assertions. Production Phase 2 acceptance and later public-service work remain gated.

The workspace began with only `promt.md`. It now contains an Android/web Flutter application whose entry point is `CapizConnectApp` in `lib/main.dart`. The implemented client includes:

- Ocean Blue/Civic Green Material 3 palettes plus persisted system/light/dark and English/Filipino preferences through `AppPreferences` and `SharedPreferences`.
- Branded web/Android launch surfaces and an asynchronous Flutter startup screen before the main app.
- `AppShell` with five main tabs, bottom navigation below 840 pixels, and a rail at wider widths, extended from 1180 pixels.
- Home search/area navigation into Directory results, Transport Guide, Jobs and Barangay named routes, and shared Ligtas/Explore/Community/Jobs/Barangay official-resource content.
- Seventeen LGUs and 473 unique barangays with codes and parentage from the official PSA PSGC 3Q 2026 register.
- One hundred thirty-eight immutable, source-backed public Directory contacts across eight populated categories, 16 transport route options, and 93 source-backed Explore places (including 5 Shopping, 11 Food & Dining, and 8 Stays & Resorts records), with local search/filter/details, source/check-date display, textual Google Maps route handoffs, and explicit external actions. An additive, free OpenStreetMap live search (`Photon`, no API key or billing) lists nearby community-mapped hotels/stays and restaurants/cafes within 15 km of a town center, with OSM attribution and mapped-coordinate directions; only bundled town-center coordinates are sent and no booking/availability/price is claimed.
- Persistent guest favorite IDs and unified local suggestion drafts. Guests can validate/save/delete/share suggestions; invited signed-in users can transmit Directory, Transport, Explore, or general suggestions for review. Legacy local Directory corrections migrate once into the new outbox. `AppUsageStore` separately persists non-identifying, device-local app-open and Explore-direction-request counters without remote analytics.
- Eleven curated official resource links with check dates and honest non-live module states.
- Guest Profile, detailed About/mission/seafood identity/Neyro credit, optional invited/existing-account email OTP sign-in when configured, suggestion outbox access, a backend-authorized global-super-admin review inbox, and reusable loading/empty/offline/error `AppStatusView` presentation.
- Reviewed full-record JSON publication and rejection with audit records. Approved published content overlays bundled Directory/Transport/Explore records by stable string ID after refresh; invalid remote rows are skipped and fetch failure retains bundled content. No remote offline cache is claimed.

Recorded environment and validation findings:

- Flutter 3.50.1 stable; Dart 3.14.0; package version `0.3.0-beta.1+3`.
- Chrome available. Android SDK 36.1.0 present; cmdline-tools/license diagnostics still require fresh setup review.
- Direct dependencies now include `supabase_flutter`, `flutter_secure_storage`, and `http` alongside Flutter, localization, UI, preferences, URL, and share packages; test/lint tooling is present. The Android main manifest declares `INTERNET` (release networking and the free OSM live search both require it) and coarse location only.
- Final local checks on 2026-12-11 found no analysis issues and passed all **84 tests**. Real-network browser verification of the OSM live hotel and food search, build results, and development hosted migration/RLS results are recorded in `CHANGELOG.md`.
- Android Kotlin incremental compilation is disabled in `android/gradle.properties` to avoid a confirmed cross-drive cache failure between Pub Cache on `C:` and this project on `D:`; normal compilation remains enabled.
- Local auth, public-client configuration, migrations, suggestion/published-content repositories, and test scripts exist. The development identity/geography/suggestion database is hosted, but there is still no hosted end-to-end OTP/admin UI result, production Directory service, live synchronization, deployment configuration, remote backup verification, monitoring, or production module. Custom launcher/web branding is installed; production signing remains absent.

### Implemented Phase 2 development foundation — not production

- `AuthController` and `SupabaseAuthGateway` manage guest/busy/authenticated/unavailable states, email OTP request/verification, session changes, and sign-out. `signInWithOtp` uses `shouldCreateUser: false`: only invited or existing accounts can authenticate; there is no public sign-up.
- `main.dart` initializes Supabase only when `SUPABASE_URL` and a client key are present. Missing configuration leaves auth unconfigured and guest browsing/local data available; initialization failure produces an unavailable auth state without disabling the local app.
- `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are compiled into the client and are public configuration, not secrets. Legacy `SUPABASE_ANON_KEY` is accepted as a fallback; `sb_secret_` values and service-role JWTs are rejected. The git-ignored `env/supabase.local.json` contains only the development project's public URL/publishable key.
- Native auth sessions use `flutter_secure_storage` through `SecureAuthStorage`. Web uses Supabase `SharedPreferencesLocalStorage`; this is browser-local persistence, **not XSS protection**. Signing in does not synchronize favorites or suggestion drafts.
- The first three migrations define and seed PSGC parentage, `super_admin`/scoped `directory_admin` roles, RLS/grants, guarded grant/revoke behavior, and restricted role-transition audit events. Development pgTAP passed **23/23 RLS** and **42/42 scope/audit** assertions after seeding.
- `20261210000004_content_suggestions.sql` adds `content_suggestions`, `published_content`, and `content_review_events`; trusted fixed-search-path submit/reject/publish functions; owner/admin/public-feed RLS; direct-write revocation; and a five-submission-per-account/hour limit. Its rollback-only pgTAP script passed **20/20** assertions, and a later read-only query returned zero rows in all three tables.

There is no public sign-up, hosted OTP/admin UI result, production privileged workflow, live sync, community/jobs/advisory feed, emergency-response service, or payments. The development suggestion inbox and full-record publisher are implemented and SQL-tested, but fake-repository UI tests do not establish real invited-account publication, production RLS acceptance, backups, monitoring, restore testing, or production readiness.

## Current client structure and data flow

`lib/core/` contains localization, route constants, Supabase public configuration, preferences, local usage storage, branded startup, external actions, theme, and shared status UI. `lib/features/` contains `auth`, `directory`, `explore`, `geography`, `home`, `modules`, `navigation`, `profile`, `suggestions`, and `transport`. State uses `ChangeNotifier`, `StatefulWidget`, and constructor callbacks; no external state-management or routing package is used.

The root loads and owns `AppPreferences`, `DirectoryStore`, `AppUsageStore`, `AuthController`, `SuggestionStore`, and `PublishedContentStore`. `AppShell` owns the selected tab and passes dependencies to relevant screens. Directory owns its query/filter state; its store filters bundled plus valid published contacts and persists favorites locally. `SuggestionStore` persists local drafts/status snapshots and migrates legacy corrections once. Home search opens `/directory` with a `DirectorySearchRequest`. Settings, guest data, and non-identifying local usage counters survive restart on the current browser/device, while search/filter/navigation state remains in memory. The counters are not transmitted and cannot measure total installs, unique users, or active users.

External actions build `tel:`, `mailto:`, HTTPS map-search/route/source/site URIs, or an intentional system share. Explore route destinations use source-listed place names/locations without invented coordinates or an origin. No call, email, or share is sent automatically. `SuggestionRepository` isolates development RPC/feed access from UI tests. Published content refreshes through strict DTO/domain validation and overlays bundled records by stable ID; invalid rows are skipped and fetch failure retains bundled content. There is no remote offline cache, background synchronization, or remote analytics service.

## Phase 2+ direction and local preparation

Use a **modular Flutter application with a managed PostgreSQL backend**, beginning as a modular monolith rather than microservices. Local Phase 2 auth and SQL files target Supabase/PostgreSQL, and the founder selected and authorized the hosted `capiz-connect-dev` project. Current pricing, quotas, regional suitability, backup features, support, and export procedures still require review before production activation.

### Proposed client layers

```text
Screen/widget (presentation)
        |
Controller/notifier (UI state and validation feedback)
        |
Domain model/use case (business rules independent of provider)
        |
Repository interface
        |
Remote/local data source (future API, database client, cache)
        |
Supabase/PostgreSQL or another approved backend
```

- **Presentation:** responsive Material Design 3 UI, accessible labels, light/dark themes, localization-ready strings, and explicit loading/empty/error/offline states.
- **Domain:** plain models and rules for verification labels, permissions, listing expiry, and moderation. UI visibility must never be the authorization boundary.
- **Data:** repository interfaces, DTO-to-domain mapping, pagination, retry policy, and cache timestamp handling.
- **Backend:** server-side validation and authorization, PostgreSQL constraints/RLS where appropriate, audited privileged operations, and controlled public submissions.

The current feature directories are listed in `README.md`. Keep the local client simple; introduce repository/domain/data boundaries with real backend use cases rather than adding empty layers preemptively. Re-evaluate state-management and routing packages only when authorized requirements justify them.

## Planned module boundaries

| Module | Responsibility | Important boundary |
|---|---|---|
| Home | Search entry, area selection, shortcuts, verified highlights | Aggregates published data; does not own source records |
| CAPIZ DIRECTORY | Public office/service contacts, sources, corrections, verification | Official records remain separate from user corrections |
| LIGTAS CAPIZ | Advisories, preparedness, emergency resources, moderated reports | No implied emergency response or automatic calls |
| EXPLORE CAPIZ | Destinations, food, accommodation, events, visitor discovery | Verified facts remain distinct from reviews and sponsorship |
| Community | User posts, comments/reactions if supportable, reports | Never relabel user content as official |
| Businesses | Public profiles, owner claims, corrections | Owners cannot publish government advisories |
| Jobs | Expiring opportunities and employer checks | No employment guarantee |
| Barangay Connect | Scoped barangay profiles and official announcements | Only authorized, scoped barangay administrators publish |
| Profile/accounts | Sign-in, preferences, favorites, deletion requests | Private account data is not public profile data |
| Admin | Permission-specific review and audit workflows | Server-side authorization on every privileged action |
| Funding | Later donation/sponsorship records if legally approved | Core public features do not depend on funding features |

The local client implements Home, geography, Directory, Explore places, official-resource screens, guest Profile/settings, optional auth, and the development suggestion/review workflow. Other production responsibilities in this table remain future behavior; an official link, bundled place/contact, source summary, contact shortcut, authenticated session, local draft, or development published row is not a live production community/advisory module.

## Backend option comparison

| Option | Advantages for CAPIZ CONNECT | Costs, lock-in, and operational trade-offs |
|---|---|---|
| **Supabase/PostgreSQL (selected for development)** | Relational SQL fits LGU geography, verification history, roles, and audit records. Managed auth/storage are available if selected. PostgreSQL exports and repository abstractions support migration. | Direct client access requires carefully tested RLS; privileged actions still need trusted server functions. Auth, storage, realtime, and functions have provider-specific behavior. Managed operations reduce but do not remove monitoring and recovery duties. Current prices, usage quotas, egress, regions, backup/PITR tier, and support require founder verification before production activation. |
| **Firebase (Auth/Firestore and related services)** | Mature client tooling, authentication and notification ecosystem, realtime document synchronization, and managed operations can accelerate simple apps. | Firestore's document/query model is less natural for highly relational directory, scoped-role, verification, and audit workflows. Data denormalization, query limitations, usage billing, export design, and migration effort need early review. Security Rules are mandatory. Mixing Firebase Auth with PostgreSQL is possible but adds operational complexity and is not the initial recommendation. Current pricing and quotas require verification. |
| **Self-hosted PostgreSQL** | Maximum database portability, infrastructure/provider choice, direct control over extensions, backups, region, and data residency. Standard SQL minimizes application database lock-in. | The team owns patching, hardening, TLS, monitoring, high availability, backups, restore drills, capacity, and incident response. A low server fee is not the full operating cost. Auth, media storage, admin APIs, and rate limiting need separate components. Not recommended initially without a capable, accountable operator. |

**Decision gate:** the founder authorized `capiz-connect-dev` in `ap-northeast-1` for development, and its identity/geography foundation is applied and tested. Before production activation, compare current official provider documentation and founder-approved requirements again; record the production region, budget, data export, recovery objectives, and responsible operator. Do not rely on an assumed permanent free tier.

## Security and trust architecture (local definitions and future controls)

- Public clients receive only publishable records and non-secret client configuration. Service-role keys, database passwords, signing keys, and admin credentials stay server-side.
- The applied development SQL defines only global `super_admin` and global/municipality/barangay-scoped `directory_admin` assignments. It prevents self-approval, makes active scopes unique, supports revocation, and guards grant/revoke transitions. Controlled privileged grant/revoke UI remains future work; suggestion publication/rejection is a separate implemented global-super-admin workflow.
- Development RLS/grants permit public geography/published-feed reads, owner-only assignment/suggestion reads, and global-super-admin audit/inbox reads while denying direct client writes. Denial paths passed 23/23 RLS, 42/42 scope/audit, and 20/20 suggestion/publication assertions. Hide navigation only as a usability measure.
- Role grant/revoke audit records use allow-listed actor/operator references, action, target, scope, timestamps, approval/revocation metadata, and correlation identifiers; they exclude credentials and arbitrary before/after records. Suggestion review events similarly use allow-listed module/action/content-key metadata. Both are access-restricted, not tamper-proof against database owners.
- Official advisories and Verified directory records require future authorized actors, evidence, timestamps, and audit events. Development suggestions enter a separate review queue and never update bundled or published data directly; only reviewed full-record publication changes the feed.
- Validate and rate-limit submissions, restrict uploads, and keep sensitive assistance/incident records restricted. The current per-account hourly suggestion limit is a development control, not a claim of complete production abuse prevention.
- Use provider-neutral domain models and regular exports to reduce lock-in.

See `SECURITY_POLICY.md` and `DATABASE_SCHEMA.md`.

## Data flow and offline behavior (future)

1. A screen requests a page through a repository with area/category filters.
2. A remote data source obtains only authorized, publishable rows; the backend validates filters and limits.
3. DTOs map to domain objects; public read-heavy records may be cached with their source and last-updated timestamps.
4. The UI renders verification and sponsorship labels and handles stale cache, no results, retry, and offline states.
5. A correction or submission is sent separately for validation, rate limiting, moderation, and audit. It never becomes official automatically.

The current build bundles its geography, public contacts, places, and resources with the application and stores guest preferences, favorites, and suggestion drafts locally. Optional auth changes account/session state only; it does not sync that guest data. The development published-content feed can be fetched at startup/refresh and valid records overlay bundled content by stable ID. The app has no remote content cache, background synchronization, or freshness guarantee; feed failure retains bundled content and does not claim offline availability of previously fetched remote rows. A future backend may add remotely refreshed offline data, but stale cached content must be identified and no connectivity or emergency-availability guarantee made.

## External services and performance

Maps, media, push notifications, email, and monitoring remain unselected. Evaluate licensing, attribution, caching/tile policies, regions, quotas, exports, and failure behavior before adoption. Do not use public OpenStreetMap tiles as an assumed unlimited production service. Critical safety information must not depend solely on push delivery.

Design targets for later testing include entry-level Android devices, small screens, scalable text, screen readers, slow connections, compressed thumbnails, lazy lists, cursor pagination, and indexed database queries. No performance measurements have been taken.

## Testing and delivery gates

Phase 0 and Phase 1 are historically complete. Final local checks on 2026-12-11 covered 70 passing tests, clean analysis, successful release-web/debug-Android builds, and mobile-browser Shopping/Dining/business/suggestion/admin-denial/persistence checks in addition to the earlier startup/LIGTAS/Explore/About/palette/dark checks. Browser observations remain scoped local smoke checks rather than hosted integration or production validation. Wide `NavigationRail` behavior was widget-tested rather than manually browser-resized; phone/email/share handoffs were not all manually invoked, and no physical Android device/emulator test was performed.

The pgTAP scripts passed 23/23 RLS, 42/42 scope/audit, and 20/20 suggestion/publication assertions against the development project. A subsequent read-only query returned zero suggestions, published rows, and review events. No hosted OTP sign-in, real invited-user/admin UI workflow, controlled privileged grant/revoke workflow, backup, monitoring, or restore has been tested. Real-device, full accessibility, security, production-release, and hosted content integration testing also remain outstanding. The local build is suitable for founder review, not a production-readiness attestation.

Hosted development setup, migrations, geography seeding, suggestion/publication service, and database policy tests are complete. Production auth configuration, controlled privileged grant/revoke workflow, production RLS acceptance, backups, and monitoring still require the relevant approvals. Module production behavior begins only in its authorized later phase. Deployment and recovery are planned in `DEPLOYMENT_GUIDE.md` and `BACKUP_AND_RECOVERY.md`; no public deployment, backup, or restore has been performed.
