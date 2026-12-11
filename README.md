# CAPIZ CONNECT

**Your Community. Your Destination. Your Capiz.**

CAPIZ CONNECT is a mobile-first community information and discovery project for Roxas City and Capiz. Its main pillars are **LIGTAS CAPIZ** for safety and preparedness information and **EXPLORE CAPIZ** for local discovery, with **CAPIZ DIRECTORY** as a core public-service feature.

> **Status: public beta — signed APK distributed via [GitHub Releases](https://github.com/neyro2793/CAPIZ-CONNECT/releases), version `0.3.0-beta.2+4`.** The app covers Roxas City and all 16 municipalities, 473 PSGC-listed barangays, 138 bundled source-backed public contacts, 16 bundled transport route options, and 93 bundled source-backed places—including 5 Shopping and 11 Food & Dining records limited to Roxas City. It includes an optional approximate-location "Near me" flow that suggests the nearest area and opens live Google Maps searches for hotels, restaurants, establishments, and essential services; persistent guest settings/favorites/suggestions; intentional external actions; and optional invited-account email OTP. Four reviewed development migrations cover identity/roles/audit/geography plus moderated suggestions and published content; 85 pgTAP assertions passed. Guests can save/share suggestions locally, while only invited signed-in users can transmit them and only an authorized global super admin can review/publish/reject through the backend. It is not a production or emergency-response service. No live advisory feed, anonymous remote submission, hosted end-to-end admin sign-in result, payment feature, or production deployment is claimed.

## Current workspace

- Flutter **3.50.1 stable** and Dart **3.14.0**; package `capiz_connect`, Dart SDK `^3.14.0`.
- Android and web targets exist. Other platform targets have not been generated.
- Direct dependencies include Flutter, `flutter_localizations`, `material_ui`, `shared_preferences`, `url_launcher`, `share_plus`, `supabase_flutter`, and `flutter_secure_storage`.
- Chrome is available. Android SDK **36.1.0** is present; the previously recorded missing cmdline-tools/license diagnostic remains a setup concern until rechecked.
- Hosted at `github.com/neyro2793/CAPIZ-CONNECT`. Custom CAPIZ CONNECT launcher/web icons are installed. Beta APKs are signed with a private release keystore; `android/key.properties` and the keystore are git-ignored and must never be committed.
- No credentials or environment file are required for guest browsing. `env/supabase.example.json` documents optional public client configuration; the git-ignored `env/supabase.local.json` contains only the authorized development project's public HTTPS URL and publishable key. No service secrets are embedded in the client.

## Implemented local test features

- Ocean Blue seafood/coastal and Civic Green Material 3 palettes, each supporting light/dark/system appearance with persisted selection. Home, startup, and feature banners follow the selected palette.
- Branded pre-Flutter web loading, Android launch artwork including Android 12+ splash configuration, and an asynchronous Flutter startup screen while preferences, local data, and optional account services initialize.
- Persisted English/Filipino UI selection and Material localization delegates, plus SnackBar feedback for preference changes and external directions.
- Responsive five-destination navigation: bottom `NavigationBar` below 840 logical pixels and `NavigationRail` at wider sizes, extended from 1180 pixels.
- Named routes `/`, `/directory`, `/transport`, `/about`, `/jobs`, and `/barangay-connect`.
- Home coverage metrics and area browser linking to a searchable **17-area directory**; every area page lists its PSGC barangays/codes, public contacts, and source-backed places. Every barangay row includes a **Get directions** action that opens a Google Maps search for the barangay, municipality, and province; the app does not guess coordinates.
- **138 source-checked public-office/service records** with exact official source URLs and check dates: 48 Hospitals & Medical, 18 Police, 19 Emergency & Disaster, 16 Fire, 16 Government, 11 Utilities, 8 Transportation, and 2 Other Public Services. Every LGU has at least one source-backed medical facility.
- **93 source-backed places** across all 17 LGUs, including **5 Shopping, 11 Food & Dining, and 8 Stays & Resorts** records, with Explore text/area/category filters, official-source actions, a seafood/coastal identity banner, Transport Guide/public-contact trip shortcuts, and per-place Google Maps route handoffs. Directions use listed place names and areas without invented coordinates; users must confirm the destination pin and route.
- **Near me** requests foreground, approximate location only after a tap, compares it on-device with bundled LGU town-center coordinates to suggest the nearest area, and never saves or transmits the coordinate. It always offers a manual area picker and opens live Google Maps searches for hotels, restaurants, tourist spots, hospitals, pharmacies, and banks.
- **Free live community listings (OpenStreetMap)** on every area page, additive to the bundled source-checked places: tapping **Hotels & stays** or **Where to eat** queries the free Photon geocoder (`photon.komoot.io`) for tourism/leisure stays and restaurant/cafe amenities within 15 km of that town center, deduplicated by OSM type/id, with distance, mapped address, an OSM link, and directions from the mapped coordinates. It requires only the Android `INTERNET` permission and no API key or billing. Only the bundled town-center coordinate is sent — never the user's location. Results are community-mapped and may be incomplete, outdated, or misplaced; the app shows an OpenStreetMap attribution/copyright link and claims no booking, availability, or price. An undeployed Google Places Edge Function scaffold and setup guide remain in `supabase/functions/places-search/` and `GOOGLE_PLACES_SETUP.md`; they are unused.
- Authoritative **PSA PSGC 3Q 2026** local geography: 16 municipalities, one city, and 473 unique barangays. `tool/import_psgc.py` validates source counts and parentage when regenerating data.
- Directory search across names, agencies, area, address, notes, phones, and emails; category, area, and favorites filters; live per-category counts under the active non-category filters; result counts and clear-filter controls. Province-wide emergency contacts remain available within area results.
- **Transport Guide with 16 source-backed route options**, searchable by text and area, with boarding points, route/mode/operator, explicit known or unknown fare/schedule states, service notes, official sources, and check dates. It is informational only—not live arrivals, ticketing, or booking.
- Contact details with public address/notes, favorites, sharing, and explicit phone/email/website/social/source/map actions. Phone actions open the dialer only after a tap; no automatic calling or `CALL_PHONE` permission is used.
- A unified **Suggest an addition/update** flow for Directory, Transport, Explore, and general information. Every user can validate, save, delete, and share a local suggestion; invited signed-in users can transmit it for review. Legacy local Directory corrections migrate once into the new outbox.
- A development admin inbox with reviewed full-record JSON publication and rejection notes. Only a backend-authorized global super admin can publish/reject. Approved records merge into Directory, Transport, or Explore by stable ID after a feed refresh; malformed rows are skipped and feed failure retains bundled content. No hosted admin sign-in or real remote UI publication has yet been observed.
- Optional invited/existing-account email OTP through Supabase when public configuration is supplied. Guest mode survives missing/failing account services; sign-in/sign-out does not clear device-local favorites, drafts, theme, palette, language, or usage counters.
- A substantive About screen describing the universal public-information/tourism mission, seafood identity with an official Roxas City source, feature scope, safety limits, and **Developed by Neyro** credit.
- Device-local app-open and Explore-direction-request counters in Profile/About. They measure activity only on the current browser/device, are not transmitted, and are explicitly not total installs, active users, or province-wide analytics. A future multi-device count requires a separately approved secure, privacy-reviewed aggregate service and owner dashboard.
- Four Phase 2 migrations applied to the authorized development project for PSGC parentage, scoped roles, RLS/grants, guarded role changes, audit metadata, the official geography seed, and suggestion/publication workflows. Hosted checks returned 1 province, 17 LGUs, 473 barangays, and zero orphan municipalities/barangays; pgTAP verification passed **23/23** RLS, **42/42** scope/audit, and **20/20** suggestion/publication assertions.
- **11 official resource links** across Ligtas, Explore, Community, Jobs, and Barangay. These link to official sources rather than fabricating live advisories, events, vacancies, or community posts.
- Reusable loading, empty, offline, and error presentation. These widgets do not claim network connectivity or remote synchronization.

See `CAPIZ_DIRECTORY_DATA_GUIDE.md` for the source register, field omissions, shared-number caveats, and the difference between **Source checked** and an authorized production **Verified** status.

## Prerequisites

1. Use the Flutter/Dart versions above, or review compatibility before upgrading.
2. On Windows, configure Android Studio/SDK Platform Tools and a device or emulator for Android. Install cmdline-tools through Android Studio SDK Manager and review Android licenses to clear the recorded doctor warning.
3. Install Chrome for the web target.
4. Use Git Bash for the commands below. Flutter and relevant platform tools must be on `PATH`.

`android/gradle.properties` disables Kotlin incremental compilation because this Windows setup keeps Pub Cache on `C:` while the project is on `D:`, which triggered a Kotlin cross-drive cache failure. Normal compilation and all application checks remain enabled.

## Local setup and run

```bash
(cd "D:/capizconnectapp" && flutter doctor -v)
(cd "D:/capizconnectapp" && flutter pub get)
(cd "D:/capizconnectapp" && flutter devices)
(cd "D:/capizconnectapp" && flutter run -d chrome)
```

For Android, replace `DEVICE_ID` with an ID printed by `flutter devices`:

```bash
(cd "D:/capizconnectapp" && flutter run -d DEVICE_ID)
```

The bundled Directory and official resources need no backend. Device/browser storage is used for settings, favorite IDs, local suggestion drafts, and local usage counters; clearing site data or uninstalling can remove them.

### Optional Phase 2 account configuration

Copy `env/supabase.example.json` to `env/supabase.local.json` only after selecting an authorized **development** Supabase project. Fill its project HTTPS URL and publishable key, then run:

```bash
(cd "D:/capizconnectapp" && flutter run -d chrome --dart-define-from-file=env/supabase.local.json)
```

For an Android build with account support compiled in:

```bash
(cd "D:/capizconnectapp" && flutter build apk --release --dart-define-from-file=env/supabase.local.json)
```

These two values are compiled into the client and are not secrets. Never place a service-role/secret key, database password, SMTP password, or signing credential in this file or any `--dart-define`. `SUPABASE_ANON_KEY` is accepted only for legacy compatibility. Remote HTTP is rejected; HTTP is allowed only for localhost/127.0.0.1 development.

The project must configure email OTP templates and create/invite the intended account separately; the client uses `shouldCreateUser: false` and does not offer public registration. Native session persistence uses `flutter_secure_storage`; supported web builds use Supabase's `SharedPreferencesLocalStorage`, which is not browser-XSS protection. The client OTP request path was verified against the hosted project on an emulator, including the friendly uninvited-email response; a successful code delivery still requires the founder's exact email to exist in the project and email delivery to be configured. Step-by-step invite, SMTP, role-grant, build, and troubleshooting instructions are in [ADMIN_SIGNIN_GUIDE.md](ADMIN_SIGNIN_GUIDE.md).

## Validation and local artifacts

```bash
(cd "D:/capizconnectapp" && dart format lib test)
(cd "D:/capizconnectapp" && flutter analyze)
(cd "D:/capizconnectapp" && flutter test)
(cd "D:/capizconnectapp" && flutter build web --release)
(cd "D:/capizconnectapp" && flutter build apk --debug)
```

The completed local-test analysis reported no issues, and all **84 tests** passed. Coverage includes OpenStreetMap/Photon response parsing (stay/food tag filtering, duplicate, far, unnamed, and building exclusion, address and distance), the live area places UI (hotel/food chips, results, OSM link, directions handoff, unavailable error with retry, preserved source-checked list), data integrity, all eight populated Directory categories, medical coverage across all 17 LGUs, valid production area references, transport data/search/filter behavior, localization, theme/palette/language and local usage persistence, URI construction without placing calls/sending email, favorite/suggestion storage and legacy migration, malformed local data, Directory search/filter/details, suggestion validation and guest/invited/admin workflows, published-content validation/merge/fallback, PSGC geography, Explore filtering including Roxas-only Shopping/Dining, nearest-area coordinate math, Nearby found/manual/permission states, trip planning and a mocked successful directions handoff, branded startup, About/Neyro/local-usage disclosure, auth configuration/controller/UI, local-data retention across account changes, small-screen and wide navigation, Jobs/Barangay resources, and preference feedback.

The release web build succeeded with its Wasm dry run, and the debug Android build succeeded. Web assets are at `build/web/`; the debug APK is at `build/app/outputs/flutter-apk/app-debug.apk` (about 194 MB as reported by `ls -lh`). A debug APK is for local testing only; it is not release-signed production output. Final build and browser observations are recorded in `CHANGELOG.md` and `DEPLOYMENT_GUIDE.md`.

To serve a built web release locally:

```bash
python -m http.server 8080 --bind 127.0.0.1 --directory "D:/capizconnectapp/build/web"
```

Localhost HTTP is a test preview, not public HTTPS deployment.

## Current source structure

```text
lib/
  main.dart
  core/
    config/supabase_config.dart
    localization/app_localizations.dart
    navigation/app_routes.dart
    services/app_preferences.dart
    services/app_usage_store.dart
    services/external_actions.dart
    splash_screen.dart
    theme/app_theme.dart
    widgets/app_status_view.dart
  features/
    auth/
      auth_controller.dart
      data/
      email_auth_screen.dart
    directory/
      data/directory_store.dart
      data/official_directory_data.dart
      models/directory_contact.dart
      directory_screen.dart
      directory_detail_screen.dart
      correction_drafts_screen.dart
    explore/
      data/explore_places_data.dart
      models/explore_place.dart
      explore_place_card.dart
      explore_screen.dart
    geography/
      data/capiz_areas_data.dart
      models/capiz_area.dart
      area_directory_screen.dart
      area_detail_screen.dart
    home/home_screen.dart
    modules/
      data/module_resources_data.dart
      models/module_resource.dart
      module_placeholder_screen.dart
    navigation/app_shell.dart
    profile/about_screen.dart
    profile/profile_screen.dart
    suggestions/
      data/published_content_codec.dart
      data/published_content_store.dart
      data/suggestion_repository.dart
      data/suggestion_store.dart
      models/content_suggestion.dart
      admin_suggestions_screen.dart
      suggestion_form_screen.dart
      suggestions_screen.dart
    transport/
      data/transport_data.dart
      models/transport_option.dart
      transport_screen.dart
supabase/
  migrations/
  tests/
tool/import_psgc.py
test/
  widget_test.dart
  test_app.dart
  core/
  features/
```

The root owns persistent preferences, `AppUsageStore`, `AuthController`, `SuggestionStore`, and `PublishedContentStore`; `DirectoryStore` owns bundled/fetched records and favorites, and `AppShell` owns the selected main tab. State uses `ChangeNotifier`, `StatefulWidget`, and constructor callbacks. Bundled public records/geography/transport options are immutable in-code data; settings, favorites, local suggestions, and device-local usage counters use `SharedPreferences`. The auth and suggestion gateways isolate Supabase from UI/controller tests. Development SQL has been applied and tested; approved feed rows can overlay bundled content after refresh, but there is no remote offline cache, production review operation, or hosted end-to-end admin UI result.

`module_placeholder_screen.dart` retains its historical filename, but its current UI provides curated official resources and relevant Directory contacts with honest limitations.

## Product and safety boundaries

- Public facts require source-backed review; unknown fields are omitted rather than guessed.
- Only appropriate public organization/office channels are bundled. Private or personal contact details are not collected for publication.
- **Source checked** is not government endorsement, admin certification, a freshness guarantee, or a promise of emergency response.
- Suggestions never overwrite current records directly. Local drafts remain untransmitted unless an invited signed-in user intentionally submits them; only a backend-authorized global super admin can reject or publish a reviewed full record in development.
- Essential information remains usable without an account. Signing in does not synchronize local favorites/drafts or usage counters. Local counters cannot identify unique users or measure total installs/active users. Donations, sponsorships, payments, and remote analytics remain legally, technically, and operationally gated future work.
- Three pgTAP files passed **23/23**, **42/42**, and **20/20** assertions against the development database using rollback-only verification. A subsequent read-only query returned zero suggestions, published rows, and review events. This confirms tested development behavior, not production security. Hosted OTP sign-in, real invited-user/admin UI workflows, privileged grant/revoke operations, backups, monitoring, and observed restore remain unverified.
- Transport information is not a live departure/arrival or booking service. Unknown fares/schedules remain explicit; historical or conflicting evidence is labeled rather than presented as current certainty.
- Production backend/auth/authorization/admin verification/live content/payments require the relevant founder decisions, provider accounts, security controls, operating ownership, and legal review. Local test progress does not silently authorize or complete those production phases.

## Documentation

- [Phase 0/1 historical report](PHASE_1_REPORT.md)
- [Architecture and backend recommendation](PROJECT_ARCHITECTURE.md)
- [Proposed database schema](DATABASE_SCHEMA.md)
- [Future API contracts](API_DOCUMENTATION.md)
- [Security policy](SECURITY_POLICY.md)
- [Privacy Policy draft](PRIVACY_POLICY_DRAFT.md)
- [Terms of Service draft](TERMS_OF_SERVICE_DRAFT.md)
- [Deployment guide](DEPLOYMENT_GUIDE.md)
- [Backup and recovery](BACKUP_AND_RECOVERY.md)
- [Cost and scalability plan](COST_AND_SCALABILITY_PLAN.md)
- [Funding and sponsorship plan](FUNDING_AND_SPONSORSHIP_PLAN.md)
- [Development roadmap](DEVELOPMENT_ROADMAP.md)
- [Changelog](CHANGELOG.md)
- [Data verification guide](DATA_VERIFICATION_GUIDE.md)
- [CAPIZ DIRECTORY data guide and source register](CAPIZ_DIRECTORY_DATA_GUIDE.md)

The legal drafts require qualified review before use. Provider pricing, quotas, regions, and backup capabilities must be checked against current official offerings and approved before production provisioning.
