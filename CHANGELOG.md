# Changelog

Notable project changes are recorded here. There is no production release; package version `0.3.0-beta.1+3` identifies the current controlled local test build, not a launched service.

## [Unreleased]

### Release 0.3.0-beta.2 — first public beta on GitHub — 2026-12-11

#### Added

- First public beta release published on **GitHub Releases** (`neyro2793/CAPIZ-CONNECT`) as a signed universal APK (`CAPIZ-CONNECT-v0.3.0-beta.2.apk`), downloadable without a GitHub account.
- **Release signing:** a private upload keystore now signs release builds via `android/key.properties`; both files are git-ignored. A fresh clone without the keystore falls back to debug signing so it still builds.
- This release packages the recent milestone batch: Community and Jobs hubs, transportation mode filters + facilities strip, and the local Saved & recent directory feature.
- README rewritten as a full project page: real screenshots from the release build (`docs/screenshots/`), brand banner and social images (`docs/brand/`), badges, feature breakdown, data-honesty section, install steps, build/test instructions, roadmap, and disclaimers.
- Facebook/social share kit at `marketing/SHARE_KIT.md`: ready captions in Taglish, English, and Filipino, short-form captions, hashtags, posting checklist, reply templates, and honesty rules; square Facebook post image plus a 1280×640 social preview.

#### Changed

- Version metadata bumped to `0.3.0-beta.2+4` (About screen EN/FIL, OpenStreetMap User-Agent, pubspec).
- README status updated from the stale `0.2.0+2` local-test wording to the public beta and GitHub hosting.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **94 tests** passed.
- Release APK installed on a clean emulator state (debug-signed build uninstalled first), launched, and showed version `0.3.0-beta.2` with the BETA badge.

### Saved & recent contacts — 2026-12-11

#### Added

- The directory now remembers **recently viewed contacts** (`directory.recent`, capped at 12, most recent first) and records a view when a contact detail page opens.
- New **Saved & recent** screen accessible from the Directory app bar (bookmark icon) and the Profile tab's *Saved on this device* card with a live count. Favorite contacts appear in a **Saved contacts** section; other viewed contacts appear under **Recently viewed**. Favoriting from this screen moves the contact between sections immediately.
- A notice states that saved and recent items stay on this device — no account sync yet.
- New store getters `favoriteContacts`, `recentContacts`, `savedContactCount`; persistence round-trips across restarts.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **94 tests** passed, including new store persistence/cap tests and a widget test covering the recent → favorite flow.
- Emulator: viewing Bailan District Hospital added it to **Recently viewed (1)**; hearting it moved it to **Saved contacts (1)**; the Profile card showed **Saved & recent (1)**.

### Transportation filters and facilities — 2026-12-11

#### Added

- Mode filter chips on the Transportation guide (**Bus, Van/UV Express, Jeepney, Ferry/boat, Flight**) showing live counts for the current search and area, plus a **Clear filters** action. Modes not present in the loaded routes are hidden.
- **Terminals & transport offices** strip sourced from the verified public directory: Culasi port (PPA), Roxas Airport, Roxas City Integrated Transport Terminal, Mambusao jeepney terminal, Coast Guard Station Capiz, and the listed transport offices. Each chip opens the full contact detail with contacts, notes, and directions.
- `TransportScreen` now receives the `DirectoryStore` through its route; the transport test covers mode filtering and the facilities strip.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **91 tests** passed.
- Emulator: Ferry/boat chip filtered the guide to **6 transport options found** with the clear-filters action; tapping a facility chip opened the source-checked contact detail page.

### Community and Jobs hubs, version 0.3.0-beta.1 — 2026-12-11

#### Added

- Rebuilt the **Community** tab from a placeholder into a hub: Barangay Connect (473-barangay directory with map directions), participation actions (suggest an addition/update, my suggestions), a source-checked list of government offices and utilities, and official Roxas City/Capiz provincial information links with "last checked" dates.
- Rebuilt the **Jobs & Opportunities** route into an honest career hub using only reachable official sources: Roxas City HR Corner, Metro Roxas Water District careers, the CSC official job portal (`csc.gov.ph/career/index.php`), and the CSC advisory warning against unofficial vacancy websites (published 2026-12-11). Each entry states that the issuing office controls vacancy status, deadlines, and requirements.
- Added an **Apply safely** checklist (official portal only, no application fees, verify deadlines, never send IDs/money/bank details to chat offers) plus a participation card routing career-source suggestions to admin review. EN/FIL strings added.
- `philjobnet.gov.ph` returned **HTTP 403 Site Disabled** during verification, so it was not linked; no dead or unverified portal is presented as a live vacancy source.
- Removed the now-unused `ModuleRouteScreen` wrapper; the Jobs route opens the new screen directly.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **90 tests** passed, including new Community hub and Jobs screen widget tests.
- Emulator (debug APK against the dev Supabase project): Community hub sections, offices list, official resources, and Barangay directory verified on-device; Jobs screen verified on-device with all four career sources, the CSC advisory, safety checklist, and participation buttons.

### Offline-ready published content, version 0.3.0-beta.1 — 2026-12-11

#### Added

- Admin-published directory/transport/explore updates are now saved on the device (`published_content.snapshot.v1` in `SharedPreferences`) after every successful fetch, together with the fetch time.
- `PublishedContentStore` preloads the saved snapshot at startup; when the remote fetch fails or times out, the app keeps showing the last saved published updates instead of reverting to bundled base data.
- Home shows a data-status banner: **Content updated YYYY-MM-DD** when the last fetch succeeded, or **Offline — showing saved content from YYYY-MM-DD** with a **Retry** action when it failed. EN/FIL strings added; the previous placeholder offline text was replaced.
- Version metadata set to `0.3.0-beta.1+3` (Android `versionName` 0.3.0-beta.1) and the About screen now shows a **BETA** badge. The OpenStreetMap request User-Agent now identifies the new version.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **88 tests** passed, including new snapshot round-trip/restore tests and widget tests for both banner states.
- Emulator (debug APK against the dev Supabase project): online start showed **Content updated 2026-12-11** with a synthetic published record visible; after airplane mode and a cold restart, the app showed **Offline — showing saved content from 2026-12-11**, kept the cached contact count, and the published record was still searchable; back online, the synthetic record was deleted from the database and the app returned to 138 bundled contacts.
- The cache is best-effort: a device that never completed an online fetch only has bundled data. Live OpenStreetMap hotel/food search still requires a connection.

### Free OpenStreetMap live hotel/food search — 2026-12-11

#### Added

- Added an additive **Live community listings (OpenStreetMap)** card to every area page's Places tab. Tapping **Hotels & stays** (`hotel`, `resort`) or **Where to eat** (`restaurant`, `cafe`) queries the free Photon geocoder at `photon.komoot.io` with two single-term searches, merges them, keeps only matching `tourism`/`leisure`/`amenity` tags within 15 km of the bundled town center, deduplicates by OSM type/id, sorts by distance, and caps at 20 results. Requests are spaced 1.1 s and cached in memory for 10 minutes.
- Each live row shows the mapped name, distance in km, mapped address when present, an **Open in OpenStreetMap** link, and **Get directions** using the actual mapped coordinates. The card shows a community-data notice and a `© OpenStreetMap contributors` copyright link, and makes no booking, availability, or price claim.
- The 93 bundled source-checked places remain unchanged below the live card; a failed or empty live search never hides them.
- Only the bundled town-center coordinate is sent to Photon — never the user's location, account, or device data. No API key or billing is involved.
- Added `http: ^1.6.0` as a direct dependency and `android.permission.INTERNET` to the main Android manifest (previously debug-only), which release-style networking also requires.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **84 tests** passed, including new Photon response-parsing tests (tag filtering, duplicate/far/unnamed/building exclusion, address and distance) and area-page widget tests (hotel/food chips, results, OSM link, directions handoff, unavailable error with retry, preserved source-checked list).
- The release web build was served locally and observed in the in-app browser: Roxas City → Places → **Hotels & stays** returned real community data (Midtown Hotel 0.7 km, Crowne Heritage Hotel 0.9 km, Residencia de Capiz Hotel 1.0 km, Wallabies Hotel 1.0 km, Sky Garden Hotel 1.1 km), and **Where to eat** returned real restaurants (Z Grill Korean Restaurant 0.2 km, Swiss Tavern Bar and Restaurant 0.7 km), with working attribution and the unchanged source-checked list below.
- The rebuilt debug APK on the Android emulator reproduced both live searches against the real network: hotels (Midtown Hotel, Crowne Heritage Hotel, Residencia de Capiz Hotel) and food (Z Grill Korean Restaurant, Swiss Tavern Bar and Restaurant, Max's Restaurant) with mapped addresses and distances, and the source-checked list preserved.
- Emulator testing exposed that Photon returns **HTTP 403** for the default `Dart/... (dart:io)` user agent while allowing a custom app agent; requests now send `CapizConnect/0.2.0 (Flutter; local public-service guide)`. A loading state and the graceful unavailable/retry state were also observed on-device.
- Photon is a free community service without an uptime guarantee; results can be incomplete or stale. No production deployment or release signing is claimed.

### Place expansion, barangay directions, and Places API scaffold — 2026-12-11

#### Added

- Expanded Explore from 48 to **93 source-backed places** across all 17 LGUs: nature 32, heritage 19, beach 11, dining 11, stays 8, culture 7, shopping 5. New records include People's Park (Trip.com attraction listing), Roxas City heritage/beach/island entries, PTCAO-listed waterfalls, caves, springs, and islands in Ivisan, Pilar, Dumalag, Sapian, President Roxas, Jamindan, and Panay, plus DOT-accredited resorts and restaurants.
- Added the **Stays & resorts** Explore category with a hotel icon in Explore and global search, and EN/FIL labels.
- Added a **Get directions** action to every barangay row on area pages. It opens a Google Maps search for the barangay, municipality, and province (text query only, no guessed coordinates) and shows a notice to confirm the destination pin.
- Added an undeployed Supabase Edge Function scaffold at `supabase/functions/places-search/index.ts` for optional live Places API (New) hotel/restaurant search: environment-only key, input validation, restricted field mask, CORS, per-IP best-effort rate limit, and a short in-memory cache.
- Added `GOOGLE_PLACES_SETUP_GUIDE.md` covering Google Cloud project/billing, enabling Places API (New), key restrictions, quotas, budgets, Supabase secrets/deploy, guest-vs-signed-in JWT trade-offs, curl testing, client wiring, attribution/caching review, and rollback.

#### Verification

- `flutter analyze`: no issues found.
- `flutter test`: all **79 tests** passed, including a new widget test that taps a barangay directions button and asserts the Google Maps search URL.
- Updated stale counts in nearby and suggestion widget tests (Roxas City 38 places, dining 11) and Explore/stay data tests (93 total, 8 stays).
- The Edge Function is **not deployed or tested**; there is no Google key, no Supabase CLI login, and the client is not wired to it. No live Places feed is claimed.

### Unified suggestions, development admin publication, and Roxas City business discovery — 2026-12-11

#### Added

- Added one **Suggest an addition/update** workflow for Directory, Transport, Explore, and general information. Every user can validate, save, delete, and share local suggestions; invited signed-in users can submit them remotely. Existing local Directory correction drafts migrate once into the unified outbox without deleting their legacy preference data.
- Added a development admin suggestion inbox with owner/admin read boundaries, rejection notes, reviewed full-record JSON publication, stable content keys, and audit records. Only a backend-authorized global `super_admin` can publish/reject; ordinary users and UI-only role claims cannot do so.
- Added a public read-only development published-content feed. Approved Directory, Transport, and Explore records merge with bundled content by stable ID after refresh. Strict client/server validation rejects malformed content and non-HTTPS evidence, Shopping/Dining publication remains Roxas City-only, invalid remote rows are skipped, and feed failure retains bundled content without claiming a remote offline cache.
- Expanded Explore from 35 to **48 places**: **5 Shopping and 8 Food & Dining** establishments, all in Roxas City. Added source-backed identity/location/channel details where supported, including **Carol Square Plaza & Superstar Bazar** with the official “Superstar Bazar” spelling. Conflicting or incomplete hours, phone numbers, prices, and claims were omitted rather than guessed.
- Added suggestion status/persistence/codec/merge unit tests and guest/invited/admin/business widget coverage, including remote-failure local retention, non-admin denial, reviewed publication, invalid JSON, rejection, small-screen layout, and pre-filled update forms.
- Applied `supabase/migrations/20261210000004_content_suggestions.sql` to the authorized `capiz-connect-dev` project. It adds `content_suggestions`, `published_content`, and `content_review_events`, trusted fixed-search-path functions, direct-write revocation, owner/admin/public-feed RLS, atomic review actions, and a five-submission-per-account/hour limit.

#### Fixed

- Replaced the suggestion form's lazy offscreen layout with a finite scroll form so Save/Submit controls are built and keyboard/scroll access remains predictable.
- Fixed a real publish/reject dialog lifecycle crash by using framework-managed `TextFormField`s instead of disposing controllers during dialog exit animations.
- Corrected singular/plural Explore result text, suggestion sharing/deletion labels, and remaining generic guest/local-data/account copy to say suggestion drafts; correction wording remains only in the legacy correction interface.

#### Verification

- `dart format lib test`: completed.
- `flutter analyze`: no issues found.
- `flutter test`: all **70 tests** passed.
- Development suggestion pgTAP: **20 passed, 0 failed**, using rollback-only synthetic fixtures. Together with the earlier 23 RLS and 42 scope/audit assertions, **85 development pgTAP assertions** have passed.
- `flutter build web --release --dart-define-from-file=env/supabase.local.json`: succeeded, including Wasm dry run and icon tree-shaking. `flutter build apk --debug --dart-define-from-file=env/supabase.local.json`: succeeded. Only the authorized development project's public URL/publishable key were compiled; no service secret was bundled.
- The final rebuilt static release was reloaded in a 509x617 CSS-pixel mobile viewport. Observed checks covered the 17-area/473-barangay/138-contact/48-place Home metrics, 5 Shopping and 8 Food & Dining filters, Ninos search with the corrected `1 place found` label, suggestion-drafts guest and local-data copy, Ocean Blue/System/English, My suggestions (0), disabled Share suggestions, No suggestions yet, and guest Admin access required. The current-page console had zero errors/warnings, no failed requests were reported, and the app, `main.dart.js`, and asset manifest returned HTTP 200.
- The earlier synthetic browser draft was deleted; the final pass created no local or remote test content. A separate read-only development query returned zero `content_suggestions`, `published_content`, and `content_review_events` rows. No hosted OTP sign-in, real invited-user remote submission, real admin UI publication, physical Android device/emulator test, production deployment, or release signing is claimed. Wide `NavigationRail` remains widget-tested rather than manually browser-resized.

### LIGTAS CAPIZ, ocean identity, startup, About, and Explore actions — 2026-12-10

#### Added

- Renamed the visible **TABANG CAPIZ** safety tab and headings to **LIGTAS CAPIZ** in English and Filipino while retaining internal identifiers for a minimal compatibility-safe UI rename.
- Added selectable, persisted **Ocean Blue — seafood & coast** and **Civic Green — original** palettes, both with light/dark/system support. Ocean is the default; Home and feature surfaces now follow the selected palette.
- Added branded web pre-Flutter loading, Android launch artwork and Android 12+ splash resources, and a real asynchronous Flutter startup screen tied to preferences/store/account initialization with a minimum visible duration. The Flutter and web splash screens credit **Developed by Neyro**.
- Added a full About route and screen with the universal public-information/tourism mission, feature summaries, official Roxas City seafood-capital attribution, safety limits, version, and **Product creator & developer — Developed by Neyro**.
- Added private device-local app-open and Explore-direction-request counters, displayed in Profile/About with an explicit statement that they are not total installs, active users, unique users, or province-wide analytics. No remote analytics service was added.
- Added a seafood/coastal Explore banner, practical Transport Guide and public-contact shortcuts, and a primary **Get directions** action on every place card. Google Maps receives a textual place/area destination without an origin, API key, or invented coordinates; users are reminded to confirm the map pin and route.
- Added widget/unit coverage for palette persistence, startup, usage storage, route URLs, LIGTAS navigation, About/Neyro/local usage, small-screen layout, trip planning, and a mocked successful directions handoff/SnackBar.

#### Changed

- Added SnackBar feedback for theme, palette, and language changes and for Explore directions; existing authentication, correction, notification, and failure feedback remains intact.
- Updated current-product documentation and the draft privacy notice to distinguish local-only counters from remote analytics. Historical changelog/report entries retain the original TABANG name as history.

#### Verification

- `dart format lib test`: completed.
- `flutter analyze`: no issues found.
- `flutter test`: all **53 tests** passed. The directions widget test intercepts the URL-launcher method channel and verifies the HTTPS Google Maps route URL, destination, missing origin, counter increment, and success SnackBar; it does not open a real map or place a call.
- `flutter build web --release`: succeeded, including Wasm dry run and icon tree-shaking; `build/web/` contains the new startup and UI. `flutter build apk --debug`: succeeded after removing an unsupported Android `postSplashScreenTheme` attribute; `build/app/outputs/flutter-apk/app-debug.apk` is about 194 MB. These latest builds used no backend dart-defines and ran in guest mode.
- Actual 509x617 mobile-browser checks covered branded loading, Ocean Home, LIGTAS CAPIZ, Explore seafood/trip tools, Plan your trip to 16 Transport Guide options, About/Neyro/local-only usage, Civic/Ocean changes, Dark mode, SnackBars, and persistence after reload. A real Google Maps route handoff opened `Capiz Ecology Park and Cultural Village, Cuartero, Capiz` without origin/coordinates, and the local direction-request counter persisted. The map used the same browser tab; the separate widget test verifies the success SnackBar. Ocean Blue/System/English were restored afterward, and the final current-page console had zero errors or warnings.
- Wide `NavigationRail` remains widget-tested. No physical Android device/emulator test, production deployment, release signing, or hosted OTP request was performed.

### Capiz coverage, Directory/Transport expansion, and hosted Phase 2 development — 2026-12-10

#### Added

- Imported the official PSA PSGC 3Q 2026 geography: Roxas City, all 16 municipalities, and 473 unique barangays with official codes, names, parentage assertions, and a repeatable `tool/import_psgc.py` generator.
- Added searchable area/Barangay directories and area detail tabs for barangays, public contacts, and places; province-wide emergency contacts remain available within area results.
- Expanded Directory from 11 to **138** source-backed records across all eight categories: 48 medical, 18 police, 19 emergency, 16 fire, 16 government, 11 utilities, 8 transportation, and 2 other public services. Every LGU has at least one medical facility; private hospitals, Dao services, dialysis, animal-bite providers, selected GAMOT providers, municipal stations, utility offices, SWAD, DTI, and DILG are included.
- Added a searchable/filterable **Transport Guide with 16 route options**, boarding points, operators, explicit known/unknown fares and schedules, service notes, sources, and check dates. It does not claim live arrivals or booking.
- Added 35 source-backed Explore places across 16 areas with text/area/category filters, source/check-date display, and honest empty states. Sapi-An has no invented attraction.
- Added premium synchronized CAPIZ CONNECT branding across Android launcher and web icons, plus civic Home coverage metrics and all-area navigation.
- Added optional Supabase email OTP for invited/existing accounts, guest-safe configuration, safe error mapping, secure native session storage, supported web persistence, account UI, and network-free controller/widget tests. Local data survives sign-in/sign-out and is not represented as synchronized.
- Applied three Phase 2 identity/role/geography/RLS/audit/seed migrations to the authorized development Supabase project. Verified 1 province, 17 LGUs, 473 barangays, zero orphan relationships, **23/23 RLS** pgTAP assertions, and **42/42 scope/audit** pgTAP assertions after seeding.

#### Changed

- Added live per-category counts that follow the active search, area, and favorites filters; selecting a category does not distort the other chips' counts.
- Replaced the unverified planning geography with the PSGC-derived register and expanded all-area filtering even where no area-specific public contact exists.
- Updated responsive layouts and English/Filipino account/area/Explore copy; corrected small-screen Home and Profile text overflow found by the full test suite.
- Added `supabase_flutter` and `flutter_secure_storage`; public compiled config supports `SUPABASE_URL`/`SUPABASE_PUBLISHABLE_KEY`, legacy anon compatibility, HTTPS validation, and client-side secret/service-role rejection.

#### Verification

- `dart format lib test`: completed.
- `flutter analyze`: no issues found.
- `flutter test`: all **48 tests** passed, including all-category population, 17-LGU medical coverage, transport production-data integrity, PSGC counts/parentage, Explore integrity, auth configuration/controller/local-data retention, email OTP UI, area/barangay search, Explore filters, responsive navigation, and Directory journeys.
- The rebuilt static release at `http://127.0.0.1:8080/` was inspected at a 509x617 CSS-pixel mobile viewport. Actual browser checks covered the 138-contact Home metric and seven quick-access controls, all eight category filters with exact totals, Dao area/filter-aware counts, Transportation's 8 contacts and guide shortcut, 16 route options, `Batangas` search reducing to one route, `Pontevedra` area filtering to two UV Express options, and the official RCPUVTC source handoff/return. A later preserved-console review found historical resource-loading entries from the interrupted preview server and unrelated external-page scripts; the fresh local-page reload returned HTTP 200 for the app and asset manifest and had a clean current-page error/warning console.
- Wide `NavigationRail` was verified by widget test; the embedded browser remained 509 CSS pixels wide even when its outer window was resized, so manual wide-desktop verification is not claimed. No physical Android device/emulator test or hosted OTP request was performed.
- `flutter build web --release`: succeeded, including Wasm dry run and icon tree-shaking; `build/web/` generated.
- `flutter build apk --debug`: succeeded at `build/app/outputs/flutter-apk/app-debug.apk` (about 194 MB as reported by `ls -lh`). This is unsigned local-test output, not a production release.

#### Current limits and next gate

- Development SQL/pgTAP and PSGC seeding are complete, but there is no hosted OTP sign-in result, controlled privileged grant/revoke dashboard, backup/monitoring verification, or observed restore. The audit trail is access-restricted, not tamper-proof against database owners.
- No public registration, live advisory/community/jobs feed, moderation, remote Directory/correction queue, account synchronization, emergency response, payments, production deployment, or release signing is claimed.
- Next gates are an invited-account OTP smoke test, controlled privileged grant/revoke review, backup/monitoring and observed-restore verification, and founder/operator security/legal/release decisions.

### Earlier local test expansion `0.2.0+2` — 2026-12-10

#### Added

- Added 11 immutable public Directory records sourced from reviewed official office websites/pages, with exact source links, source-check dates, documented omissions, and shared-number/extension caveats.
- Added 11 curated official resources across Tabang, Explore, Community, Jobs, and Barangay without presenting them as live feeds, current vacancies, or emergency monitoring.
- Added persistent system/light/dark theme, English/Filipino language, favorite IDs, and device-local correction drafts using `SharedPreferences`.
- Added functional Directory search/filter/details/favorites/share, source display, correction validation/outbox/deletion, and intentional phone/email/map/web/share URI actions.
- Added real-data integrity, persistence, external-action, localization, navigation, and responsive widget coverage.

#### Changed

- Set package metadata to `0.2.0+2` and added `shared_preferences`, `url_launcher`, and `share_plus`.
- Replaced preview-only Directory/module states with the authorized offline-ready local test behavior while leaving production accounts, backend content, payments, and administration unavailable.
- Clarified that **Source checked** is not government certification, guaranteed freshness, or emergency availability.

#### Fixed

- Disabled Kotlin incremental compilation in `android/gradle.properties` to avoid the confirmed Windows cross-drive cache failure between Pub Cache on `C:` and the project on `D:`. Normal compilation and all checks remain enabled.

#### Verification

- `dart format lib test`: 28 files checked; 3 data/test files formatted.
- `flutter analyze`: no issues found.
- `flutter test`: all 25 tests passed.
- `flutter build web --release`: succeeded, including Wasm dry run and icon tree-shaking; `build/web/` generated.
- `flutter build apk --debug`: succeeded at `build/app/outputs/flutter-apk/app-debug.apk` (about 161 MB as reported by `ls -lh`).
- Actual browser checks used the static release at `http://127.0.0.1:8080/` and a 509x617 CSS-pixel viewport. They covered 11 Directory records, Home keyboard search `water` producing exactly one result, filter clearing, favorites and favorite persistence, contact details, blank/HTTP correction rejection, HTTPS local draft saving, outbox deletion/cleanup, Dark/Filipino persistence after reload, all five modules' official resources, Barangay-to-contact navigation, and an official Roxas City website handoff/return. Test drafts/favorites were removed and System/English preferences restored.
- A fresh final local reload showed no console errors or warnings. A preserved-history warning came from the external Roxas City page's YouTube script (`Unrecognized feature: 'web-share'`), not from the local app.
- Wide `NavigationRail` was verified by widget test, not manual browser resizing. No phone call, email, map navigation, or system share was sent, and no physical Android device/emulator test was performed.

#### Current limitations and next gate

- The records were source-checked on 2026-12-10 and still require an authorized freshness/review operation. No live advisory, event, job, or community feed is connected.
- No backend, authentication, server-side authorization, remote audit log, public moderation queue, backups, monitoring, payments, production deployment, release signing, or approved production legal documents exists.
- Default Flutter icons and non-production signing remain. Android cmdline-tools/license diagnostics still require fresh setup review.
- This local test expansion is ready for founder testing/review. Production Phase 2+ remains separately gated on provider, security, legal, budget, and operating-ownership decisions.

### Historical Phase 0 / Phase 1 foundation — 2026-12-10

#### Added

- Replaced the counter entry point with `CapizConnectApp`, Material 3 brand light/dark themes, English/Filipino localization, and system/light/dark plus language controls held in memory.
- Added responsive Home/Tabang/Explore/Community/Profile navigation and named routes `/`, `/directory`, `/jobs`, and `/barangay-connect`.
- Added Home branding, demo safety notice, search/area previews, prominent Directory and other module shortcuts, and truthful empty advisory/event/featured cards.
- Added Directory category-name filtering for eight in-code categories, preview-only location selectors, category dialogs, and explicit no-contact states.
- Added phase-labeled module foundations, a Tabang emergency disclaimer, guest Profile with disabled sign-in, and reusable loading/empty/offline/error UI.
- Added product widget/localization tests, the 15 required architecture, data/API, security/legal, operations, planning, verification, and roadmap documents, and a consolidated Phase 0/1 report with the project file inventory.

#### Changed

- Set package metadata to `0.1.0+1` and added `flutter_localizations`; direct UI dependency is `material_ui ^1.1.0`.
- Updated Android and web display metadata to CAPIZ CONNECT. Default Flutter launcher/web icons and non-production signing configuration remain.
- Corrected all required documents to describe the implemented Phase 1 preview, recorded verification, and remaining limitations. Future backend/security/data/funding plans remain proposals, not active capabilities.

#### Verification

- `dart format lib test`: 13 files, 0 changed.
- `flutter analyze`: no issues found.
- `flutter test`: all 12 tests passed, including 360x640 layout, Directory filtering, Jobs/Barangay routes, wide `NavigationRail`, locale, and theme coverage.
- `flutter build web --release`: succeeded, including Wasm dry run and icon tree-shaking; `build/web/` generated.
- `flutter build apk --debug`: succeeded at `build/app/outputs/flutter-apk/app-debug.apk`.
- Browser smoke checks against the locally served web release passed for mobile Home, Directory navigation/filter/dialog, Filipino/dark settings, and Tabang/disclaimer, with no console errors or warnings. Debug web-server attachment was unavailable, so static release preview was used. Wide navigation was verified by widget test, not manual browser resizing.
- These results predate and were not rerun during the documentation-only correction. The workspace is not a git repository.

#### Current limitations and next gate

- No backend, database, API, authentication, live global search, real contacts/advisories, official datasets, user content, payments, maps, notifications, persistent settings, production modules, public deployment, backups, or production release signing exists.
- Android doctor still reports missing cmdline-tools and unknown license status despite the successful debug build.
- At that checkpoint, Phase 0 and Phase 1 were complete and work stopped pending founder approval. The later `0.2.0+2` local test expansion above does not authorize production Phase 2 provider setup, which still requires current founder-verified pricing, quotas, regions, backup capabilities, and operating ownership.
