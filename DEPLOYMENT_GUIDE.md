# Deployment Guide

## Current status

There is no production deployment, CI/CD workflow, production release signing configuration, custom domain, or production monitoring. Phase 0 and Phase 1 are historically complete; version `0.3.0-beta.1+3` now includes all 17 Capiz LGUs/473 barangays, 138 bundled source-checked public contacts, 16 bundled transport route options, 48 bundled source-backed places with route directions and Roxas City Shopping/Food & Dining, LIGTAS CAPIZ, Ocean/Civic palettes, branded startup, detailed About/Neyro credit, local-only usage counters, persistent guest data, intentional external actions, custom branding, unified suggestions, and invited-account OTP. The authorized `capiz-connect-dev` Supabase project in `ap-northeast-1` contains four development migrations for identity/role/audit/geography and moderated suggestions/publication. It is not a production or emergency-response service.

Hosted verification passed **23/23 RLS**, **42/42 scope/audit**, and **20/20 suggestion/publication** pgTAP assertions. The seed contains 1 province, 17 LGUs, and 473 barangays with zero orphan municipalities/barangays. No hosted OTP sign-in, real invited-user/admin UI workflow, controlled privileged grant/revoke workflow, backup, monitoring, or observed restore result is claimed.

Latest local checks succeeded on 2026-12-11: analysis found no issues, all **70 tests** passed, and both latest artifacts were built with the public development dart-define file: `flutter build web --release --dart-define-from-file=env/supabase.local.json` generated `build/web/`, while `flutter build apk --debug --dart-define-from-file=env/supabase.local.json` generated `build/app/outputs/flutter-apk/app-debug.apk` (194 MB). Only the authorized development project's public HTTPS URL/publishable key are compiled; no service secret is bundled. The web build completed its Wasm dry run and icon tree-shaking. The final suggestion/business/copy-fix artifacts were browser-smoke-tested as recorded below. Kotlin incremental compilation is disabled in `android/gradle.properties` to avoid the confirmed cross-drive Pub Cache/project build failure; normal compilation and tests remain enabled.

The static release can be served locally at `http://127.0.0.1:8080/` using the command below. Do not distribute the current debug APK or localhost preview as a public CAPIZ CONNECT release. These local artifacts are not signed production releases, deployment evidence, security approval, a guarantee of source freshness, or physical-device validation. Production Phase 2+ remains separately gated.

## Local prerequisites on Windows

Use Git Bash and the recorded Flutter 3.50.1 stable/Dart 3.14.0 toolchain. Android SDK 36.1.0 is present, but cmdline-tools are missing and Android license status is unknown. Chrome is available.

1. In Android Studio SDK Manager, install the missing Android cmdline-tools using the SDK's supported package flow.
2. Review Android SDK licenses and accept only those the developer is authorized to accept. `flutter doctor --android-licenses` is a setup command to run when authorized, not a command recorded as executed. The recorded warning remains even though the debug APK build succeeded.
3. Configure an emulator or connect a physical Android device with an approved development setup.
4. Confirm diagnostics before troubleshooting application code:

```bash
(cd "D:/capizconnectapp" && flutter doctor -v)
(cd "D:/capizconnectapp" && flutter pub get)
(cd "D:/capizconnectapp" && flutter devices)
```

Known environment warnings must be recorded as resolved only after a fresh diagnostic shows the actual result; do not erase the cmdline-tools/license warning merely because the debug build passed.

## Development runs

```bash
(cd "D:/capizconnectapp" && flutter run -d chrome)
```

Replace `DEVICE_ID` with an actual ID from `flutter devices`:

```bash
(cd "D:/capizconnectapp" && flutter run -d DEVICE_ID)
```

These commands run the `0.2.0+2` CAPIZ CONNECT local test build. No backend variables are required for guest browsing or local suggestions. The git-ignored `env/supabase.local.json` contains only the authorized development project's public URL/publishable key; bundled public contacts/geography/places/transport/resources and device-local preferences/drafts work without a backend. With public development configuration, the app can fetch the published-content feed and invited accounts can use remote suggestion workflows, but no live production Directory or hosted account/admin UI result is claimed.

For an authorized development account smoke test, copy `env/supabase.example.json` to `env/supabase.local.json`, fill the selected project's HTTPS URL and publishable key, then run:

```bash
(cd "D:/capizconnectapp" && flutter run -d chrome --dart-define-from-file=env/supabase.local.json)
```

Only public client configuration belongs in that file. `SUPABASE_ANON_KEY` remains a legacy alternative to `SUPABASE_PUBLISHABLE_KEY`; secret/service-role keys, database/SMTP passwords, and signing credentials are prohibited. The app uses invited/existing-account OTP (`shouldCreateUser: false`), so the development project must configure its email template and intended account independently. Native sessions use secure storage; web session persistence is not browser-XSS protection.

## Local validation and static web preview

The `0.2.0+2` local test build used these commands successfully:

```bash
(cd "D:/capizconnectapp" && dart format lib test)
(cd "D:/capizconnectapp" && flutter analyze)
(cd "D:/capizconnectapp" && flutter test)
(cd "D:/capizconnectapp" && flutter build web --release)
(cd "D:/capizconnectapp" && flutter build apk --debug)
```

The built web release is previewed without Flutter's debug web server:

```bash
python -m http.server 8080 --bind 127.0.0.1 --directory "D:/capizconnectapp/build/web"
```

The final suggestion/business/copy-fix static release was reloaded at `http://127.0.0.1:8080/` on 2026-12-11 in a 509x617 CSS-pixel mobile viewport. Actual checks covered the 17-area/473-barangay/138-contact/48-place Home metrics, 5 Shopping and 8 Food & Dining filters, Ninos search with `1 place found`, the corrected suggestion-drafts guest and local-data descriptions, Ocean Blue/System/English retention, My suggestions (0), disabled Share suggestions, No suggestions yet, and guest Admin access required with the active global `super_admin` explanation. The current-page console had zero errors/warnings and no failed requests; `main.dart.js` and the asset manifest returned HTTP 200 in the browser, while explicit local HTTP checks returned 200 for the app and asset manifest. The final pass created no test suggestion, remote submission, publication, phone call, or email. The earlier synthetic draft was deleted, and a separate read-only development query returned zero suggestions, published rows, and review events.

An earlier rebuilt static release was inspected at `http://127.0.0.1:8080/` in a 509x617 CSS-pixel mobile viewport. Actual checks covered branded loading, the palette-aware Ocean Home, LIGTAS CAPIZ navigation/disclaimer, Explore seafood/coastal content and directions disclaimer, Plan your trip opening all 16 Transport Guide options, a real Google Maps route handoff for Capiz Ecology Park and Cultural Village/Cuartero/Capiz, About mission/version/Neyro/local-only usage, persisted app-open and direction-request counts, Civic/Ocean changes, Dark mode and preference feedback SnackBars, and preference persistence after reload. Ocean Blue, System, and English were restored afterward. The final current-page console had zero errors or warnings; the app and served `main.dart.js` matched the rebuilt output and returned HTTP 200. On web, the tested map handoff navigated the same tab; returning reloaded the app, so the widget test separately verifies the in-app success SnackBar and the browser verifies the persisted direction-request counter.

The earlier content-expansion release was also reopened at the same local address. Browser checks covered the 17/473/138/35 Home metrics, all seven quick-access controls, every Directory category with exact totals, Dao area/filter-aware category counts, the Transportation guide shortcut, 16 routes, `Batangas` search reducing to one result, `Pontevedra` filtering to two UV Express options, and the official RCPUVTC source handoff/return. Flutter accessibility semantics were enabled before interaction. A later preserved-console review found historical resource-loading entries from the interrupted preview server and unrelated external-page scripts; the fresh local-page reload returned HTTP 200 for the app and asset manifest and had no current-page console errors or warnings.

Earlier static localhost browser checks covered:

- Home keyboard search `water` opening Directory with exactly one Metro Roxas Water District result; the full unfiltered Directory contained 11 records.
- Category/filter clearing, favorite toggling and persistence after reload, real contact details, and source/check-date presentation.
- Blank correction rejection, non-HTTPS source rejection, valid HTTPS local draft saving, local-only outbox display, confirmed deletion of both test drafts, and disabled empty-outbox sharing. No test draft/favorite remained afterward.
- Dark theme and Filipino selection, both surviving reload; System/English were restored afterward.
- Tabang, Explore, Community, Jobs, and Barangay official resources, the emergency disclaimer, and Barangay government-contact navigation into Directory details.
- An intentional official Roxas City website handoff and return to the local app. No phone call, email, map navigation, or system share was sent.

A fresh local-page reload showed no console errors or warnings. One earlier preserved-history warning (`Unrecognized feature: 'web-share'`) was attributable to the external Roxas City page's YouTube script, not the local app. Wide `NavigationRail` remains widget-tested: the embedded browser stayed 509 CSS pixels wide even when its outer window resized, so no manual wide-desktop result is claimed. No physical Android device/emulator test was performed. This local HTTP preview is not a hosting deployment, production HTTPS/security validation, or deployed deep-link test.

Repeat relevant checks after changes and record the exact command, date, source revision if version control is later introduced, tool versions, output, and tester. Add authorization, accessibility, offline, migration, backup/restore, and device/browser coverage as features arrive. A release candidate may later use `flutter build appbundle --release`; production signing and store requirements must be completed first.

## Environment plan — Phase 2+

Plan separate **development**, **staging**, and **production** projects with separate databases, auth users, storage, credentials, quotas/alerts, and administrator membership. Staging should use synthetic or carefully approved data, not copied production personal data.

For each environment, record:

- Provider/project and selected region, after founder approval.
- Public API/backend URL and explicitly safe client configuration.
- Server-only secrets in a managed secret store; no secrets in `lib/`, web assets, Android resources, logs, or committed files.
- Signing credentials and store ownership, held by designated operators.
- Expected configuration schema and validation errors for missing values.
- Current prices, quotas, backup tier, support path, and data-export method, verified by the founder before production reliance.

Flutter `--dart-define` values are compiled into the client and must therefore contain only non-secret client configuration. They are not a safe place for service-role keys, database passwords, payment secrets, or private signing material. The implemented public variables are `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`; `SUPABASE_ANON_KEY` is accepted only for compatibility. Remote HTTP is rejected, with localhost/127.0.0.1 HTTP allowed only for local development. The authorized development target is configured locally; staging and production targets are not selected.

## Hosted backend deployment — development foundation applied

Three Phase 2 files exist at `supabase/migrations/20261210000001_phase2_identity.sql`, `20261210000002_phase2_audit.sql`, and `20261210000003_phase2_geography_seed.sql`, with transactional pgTAP scripts under `supabase/tests/`. They are applied to `capiz-connect-dev` and cover PSGC parentage, the official 1/17/473 seed, scoped role assignments, restrictive RLS/grants, guarded role changes, and safe audit metadata. Post-seed verification passed 23/23 RLS and 42/42 scope/audit assertions, with zero orphan geography rows.

Next, configure an invited/existing test account and email OTP template, then perform a safe hosted sign-in smoke test. Role bootstrap and grant/revoke need a controlled privileged operator workflow; client UI visibility is not authorization. Backups, monitoring, quota alerts, and an observed isolated restore remain required before production reliance.

Apply later reviewed changes first to development/staging, verify application compatibility, and use an expand/migrate/contract rollout for breaking changes. Never paste production service credentials into the Flutter app. Do not enable real public submissions until validation, rate limiting, moderation, privacy notices, and access-control tests are operational. Phase 3 and later modules remain separately gated.

## Android release plan — future

1. Confirm application ID, display name, permissions, version name/code, supported SDK/device range, custom launcher/web artwork, and license notices with the founder. CAPIZ CONNECT display metadata and custom icons are present; production signing and organizational identity are not finalized.
2. Create or obtain an authorized release signing key/store through a controlled owner. Back it up securely with an access/recovery plan; never commit it or disclose its passwords.
3. Configure signing outside committed source using the selected secure release process. Do not claim signing is configured now.
4. Build the release artifact, verify its signature/package/version, and install it on representative lower-end and small-screen Android devices.
5. Test fresh install and upgrade behavior, offline/error states, intentional dialer/email/map handoffs, accessibility, and absence of demo/real-looking fake records.
6. If an app store is chosen, complete its actual listing, privacy/data-safety declarations, content rating, review requirements, and rollout using verified organizational details.
7. Begin with a controlled rollout only when operational monitoring and rollback/escalation ownership exist.

The Android cmdline-tools/license findings must be resolved and freshly observed before production toolchain sign-off. Their presence does not negate the recorded successful debug APK build.

## Web release plan — future

1. Confirm browser support, responsive/accessibility behavior, app title/icons/manifest, and any required base href for the selected host. Branding text, theme colors, and custom icons are present; wide navigation still needs manual browser coverage.
2. Build release web assets and serve them over HTTPS with appropriate MIME types, compression, cache rules, security headers, and SPA fallback where the chosen router requires it.
3. Ensure hashed assets can be cached while the HTML/update strategy does not leave users indefinitely on incompatible old code.
4. Do not place server secrets in web files; review third-party scripts, maps, storage/cookies, and legal notices.
5. Test current supported browsers, poor connectivity, direct/deep-link behavior for the named routes, upgrades, and rollback. Existing route widget tests and localhost smoke checks do not establish deployed deep-link behavior.
6. Select a host only after checking current price, quota, region, bandwidth, build support, export, and operational terms. No host is currently selected.

## Release, rollback, and records

A future release checklist should include approved scope, reviewed migrations, observed test/build results, legal drafts replaced by approved policies, verified contacts/content, backup and restore evidence, security review, accessibility checks, quota alerts, support ownership, and founder sign-off.

Before release, preserve the prior known-good artifact/configuration and a compatible data-migration path. Roll back client artifacts/configuration when safe; do not blindly reverse a database migration after new data is written. Use a reviewed forward fix or restore procedure with explicit data-loss assessment. Record incidents and notify affected parties according to reviewed obligations.

Production deployment remains pending. The controlled local expansion and applied/tested Phase 2 development foundation are ready for founder testing/review. Production hosting, auth acceptance, controlled privileged operations, recovery controls, release signing, and later production modules still require separate authorization and operating decisions.
