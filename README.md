<div align="center">

<img src="assets/branding/capiz-connect-logo-v2.png" width="120" alt="CAPIZ CONNECT logo"/>

# CAPIZ CONNECT

**Your Community. Your Destination. Your Capiz.**

A free, source-backed community guide for Roxas City and all of Capiz — public services, places to visit, transportation, jobs, and community information in one practical app.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Version](https://img.shields.io/badge/version-0.3.0--beta.2-0B7285)](https://github.com/neyro2793/CAPIZ-CONNECT/releases/latest)
[![Android](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)](#install-the-beta)
[![Status](https://img.shields.io/badge/status-public%20beta-F59F00)](#disclaimer)
[![Price](https://img.shields.io/badge/price-free-2B8A3E)](#disclaimer)

[**Download the beta**](https://github.com/neyro2793/CAPIZ-CONNECT/releases/latest) · [Changelog](CHANGELOG.md) · [Share kit](marketing/SHARE_KIT.md) · [Report an issue](https://github.com/neyro2793/CAPIZ-CONNECT/issues)

</div>

![CAPIZ CONNECT — your community, your destination, your Capiz](docs/brand/banner.png)

---

## What is CAPIZ CONNECT?

CAPIZ CONNECT is a mobile-first community information and discovery app for **Roxas City and the 16 municipalities of Capiz**. It combines three pillars:

- **CAPIZ DIRECTORY** — public offices and essential services with official sources
- **EXPLORE CAPIZ** — places to visit, eat, and stay, plus free live community listings
- **LIGTAS CAPIZ** — safety, emergency, and preparedness information

Everything is designed around one rule: **no invented data**. Contacts, places, routes, and resources are bundled from official or reviewable sources, each row showing where it came from and when it was last checked. Unknown details are left out rather than guessed.

> **Beta:** this is an early public beta distributed as a signed Android APK via [GitHub Releases](https://github.com/neyro2793/CAPIZ-CONNECT/releases). It is not a production system, not an emergency-response service, and not an official government app.

---

## Screenshots

<p align="center"><em>Real screens captured from the 0.3.0-beta.2 release build.</em></p>

| | | |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240"><br><sub>**Home** — coverage, search & content status</sub> | <img src="docs/screenshots/quick-access.png" width="240"><br><sub>**Quick access** — every service one tap away</sub> | <img src="docs/screenshots/directory.png" width="240"><br><sub>**CAPIZ Directory** — 138 source-checked contacts</sub> |
| <img src="docs/screenshots/contact-detail.png" width="240"><br><sub>**Contact details** — source, phones, email, directions</sub> | <img src="docs/screenshots/directory-filtered.png" width="240"><br><sub>**Filters** — category, area & favorites</sub> | <img src="docs/screenshots/transport.png" width="240"><br><sub>**Transportation** — mode filters & facilities</sub> |
| <img src="docs/screenshots/transport-card.png" width="240"><br><sub>**Route details** — boarding, fare & schedule notes</sub> | <img src="docs/screenshots/explore.png" width="240"><br><sub>**Explore** — 93 source-backed places</sub> | <img src="docs/screenshots/community.png" width="240"><br><sub>**Community hub** — barangays, offices & participation</sub> |
| <img src="docs/screenshots/jobs.png" width="240"><br><sub>**Jobs & Opportunities** — official career sources only</sub> | <img src="docs/screenshots/saved-recent.png" width="240"><br><sub>**Saved & recent** — favorites stay on your device</sub> | <img src="docs/screenshots/about-beta.png" width="240"><br><sub>**About** — mission, version & BETA badge</sub> |

---

## Features

### CAPIZ Directory
- **138 source-checked public contacts** across all 17 LGUs — hospitals & medical (48), police (18), emergency & disaster (19), fire (16), government (16), utilities (11), transportation (8), and other public services (2). Every LGU has at least one source-backed medical facility.
- Search across names, agencies, areas, addresses, phones, and emails; filter by category, area, and favorites, with live counts.
- Detail pages show public address, service notes, phone numbers, emails, website/social links, the official source, and the last-checked date.
- Phone, email, website, and map actions open only after an intentional tap. The app never calls automatically and does not request `CALL_PHONE`.

### Saved & recent
- Heart any contact to keep it in **Saved contacts**; viewed contacts appear under **Recently viewed** (up to 12, most recent first).
- Everything stays on the device — no account needed, nothing uploaded.
- Reachable from the Directory app bar and from Profile → *Saved on this device*.

### Explore Capiz
- **93 source-backed places** across all 17 LGUs, including 5 Shopping, 11 Food & Dining, and 8 Stays & Resorts records limited to Roxas City.
- Text, area, and category filters; official-source actions; a seafood/coastal identity banner; and Google Maps route handoffs based on listed place names — the app never guesses coordinates.
- **Near me** asks for approximate location only after a tap, matches it on-device against LGU town-center coordinates, and never saves or transmits the coordinate.
- **Free live community listings (OpenStreetMap):** on each area page, *Hotels & stays* and *Where to eat* query the free Photon geocoder (`photon.komoot.io`) within 15 km of the town center — no API key, no billing, attribution shown, and results are clearly community-mapped and possibly incomplete. Only the bundled town-center coordinate is sent.

### Transportation guide
- **16 source-backed route options** searchable by text and area, with boarding points, route/mode/operator, and explicit *known* or *unknown* fare and schedule states.
- Mode filters — **Bus, Van/UV Express, Jeepney, Ferry/boat, Flight** — with live counts and a clear-filters action.
- **Terminals & transport offices** strip built from the verified directory (port, airport, terminals, Coast Guard station).
- Informational only: not live arrivals, ticketing, or booking. Conflicting or missing evidence is labeled rather than presented as current.

### Community hub
- **Barangay Connect** for all **473 PSGC-listed barangays** (PSA PSGC 3Q 2026), each with a *Get directions* action.
- Source-checked government offices and utilities, plus official Roxas City and Capiz provincial links with last-checked dates.
- Participation: *Suggest an addition/update* and *My suggestions* — drafts stay on the device until submitted.

### Jobs & Opportunities
- Built only on reachable official career sources: Roxas City HR Corner, Metro Roxas Water District careers, the CSC official job portal, and the CSC advisory against unofficial vacancy websites.
- **Apply safely** checklist: official portal only, no application fees, verify deadlines, never send IDs or money to chat offers.
- Each entry states that the issuing office controls vacancy status, deadlines, and requirements. No fabricated or scraped vacancies.

### Profile & settings
- **Ocean Blue** (seafood & coast) and **Civic Green** Material 3 palettes, each with light/dark/system appearance — persisted.
- **English and Filipino** UI, persisted.
- Offline-ready published content: the last successfully fetched updates are saved on the device and shown with an *Offline — showing saved content* banner when the network fails.
- Optional invited-account email OTP (6-digit) for suggestion submission; guest browsing needs no account.

---

## Source-backed by design

| Data | Count | Notes |
|:--|--:|:--|
| Barangays | 473 | PSA PSGC 3Q 2026, all 17 LGUs |
| Public contacts | 138 | 8 categories, every LGU covered medically |
| Places | 93 | Nature, heritage, food, stays, shopping |
| Transport routes | 16 | Bus, van, jeepney, ferry, flight |
| Official resource links | 11 | Ligtas, Explore, Community, Jobs, Barangay |

How the data stays honest:

- **Every record shows its source and last-checked date.** *Source checked* means exactly that — not government endorsement, not an admin certification, and not a freshness guarantee.
- **Unknown fields are omitted.** No invented phone numbers, emails, coordinates, fares, schedules, vacancies, or announcements.
- **Only appropriate public office channels are bundled.** Personal contact details are not collected for publication.
- **Suggestions are moderated.** User submissions never overwrite records directly; only a backend-authorized super admin can publish or reject reviewed records.
- **Live services are labeled as such.** OpenStreetMap listings are community-mapped; transport data is informational; nothing claims real-time tracking.

See [CAPIZ_DIRECTORY_DATA_GUIDE.md](CAPIZ_DIRECTORY_DATA_GUIDE.md) for the source register, field omissions, and shared-number caveats.

---

## Install the beta

**Requirements:** Android 7.0+ (API 24). Free. No account needed for browsing.

1. Open the [latest release](https://github.com/neyro2793/CAPIZ-CONNECT/releases/latest).
2. Download `CAPIZ-CONNECT-v0.3.0-beta.2.apk`.
3. When Android asks, allow installing from this source (normal for apps outside the Play Store).
4. Open **CAPIZ CONNECT** and start browsing.

The APK is signed with the project's private release key. Verify the download if you like:

```
SHA-256: 1819cdbc94d8602e07944e66e851d66d23895dcf14b3ecd049a0a5e2da6019d0
```

> Installing a new beta build over an older one requires the same signing key — future releases will be signed with this key so in-place updates work.

---

## Build from source

Prerequisites: Flutter **3.50.1** / Dart **3.14**, Android SDK, and Chrome for the web target.

```bash
flutter pub get
flutter run
```

Guest browsing needs no backend configuration. To compile the optional account/published-content services, copy the public example file and add your project's URL and publishable key:

```bash
cp env/supabase.example.json env/supabase.local.json
flutter run --dart-define-from-file=env/supabase.local.json
```

Release APK:

```bash
flutter build apk --release --dart-define-from-file=env/supabase.local.json
```

Release signing reads `android/key.properties` (git-ignored, with the keystore path and password). A fresh clone without those files falls back to debug signing so it still builds.

Web:

```bash
flutter build web --release
python -m http.server 8080 --directory build/web
```

> The two Supabase values compiled into the client are public configuration, not secrets: an HTTPS project URL and a publishable key. Never place a service-role/secret key, database password, SMTP password, or signing credential in `--dart-define` files. See [SECURITY_POLICY.md](SECURITY_POLICY.md).

---

## Tech stack

| Layer | Choice |
|:--|:--|
| UI | Flutter 3.50.1, Material 3 (`material_ui`), custom Ocean Blue & Civic Green themes |
| State | `ChangeNotifier` stores with constructor injection; no heavy state framework |
| Local storage | `shared_preferences` for settings, favorites, recents, drafts, cached content |
| Secure storage | `flutter_secure_storage` for native auth sessions |
| Backend (optional) | Supabase — auth (email OTP), moderated suggestions, published content feed |
| Live places | Free Photon geocoder / OpenStreetMap data, no API key or billing |
| Platform | Android (release APK), web |

---

## Project structure

```text
lib/
  main.dart
  core/
    config/supabase_config.dart
    localization/app_localizations.dart
    navigation/app_routes.dart
    services/            # preferences, usage counters, external actions
    theme/               # Ocean Blue & Civic Green palettes
    widgets/             # loading, empty, offline, error states
  features/
    auth/                # optional invited-account email OTP
    directory/           # contacts, search, favorites, saved & recent
    explore/             # places, Near me, OpenStreetMap live listings
    geography/           # 17 areas, 473 barangays, area pages
    home/                # coverage stats, search & quick access
    jobs/                # official career sources hub
    modules/             # official resource data & community hub
    navigation/          # responsive app shell
    profile/             # settings, About, Legal & privacy
    suggestions/         # moderated suggestions & published content
    transport/           # routes, mode filters, facilities
supabase/                # migrations & pgTAP tests (development project)
tool/                    # PSGC import & data tools
test/                    # 94 tests: unit, widget, integration-style flows
```

---

## Testing and quality

```bash
flutter analyze
flutter test
```

- `flutter analyze` — no issues.
- `flutter test` — **94 tests passing**, covering data integrity, search/filter/detail flows, saved & recent persistence, transport mode filters, published-content caching and fallback, suggestion workflows, localization, theming, OSM parsing, and small/wide navigation.
- Backend (development project): four reviewed migrations with **85 pgTAP assertions** passing (23/23 RLS, 42/42 scope & audit, 20/20 suggestion/publication).
- Release verification: signed APK installed on a clean Android 16 emulator, launched, fetched published content, and displayed version **0.3.0-beta.2** with the BETA badge.

---

## Roadmap

- Account sync for favorites and saved items (explicit opt-in, privacy-reviewed)
- Skills & training hub for Jobs (TESDA, scholarships — official sources only)
- Filipino/Taglish localization pass for the newest hubs
- Admin inbox tooling for suggestions and corrections
- Broader accessibility pass and offline cache for live listings

Tracked in the [changelog](CHANGELOG.md). Old releases are never modified.

---

## Contributing

- **Found something wrong?** Use the in-app *Suggest an addition/update* flow, or open an [issue](https://github.com/neyro2793/CAPIZ-CONNECT/issues).
- Helpful reports include the record name, the correct official source URL, and what changed.
- Please do not submit personal contact details, private numbers, or scraped data. Only appropriate public office information belongs in the guide.
- Suggestions are reviewed before publication; nothing goes live automatically.

---

## Documentation

- [Changelog](CHANGELOG.md)
- [CAPIZ DIRECTORY data guide & source register](CAPIZ_DIRECTORY_DATA_GUIDE.md)
- [Architecture](PROJECT_ARCHITECTURE.md) · [Database schema](DATABASE_SCHEMA.md) · [API contracts](API_DOCUMENTATION.md)
- [Security policy](SECURITY_POLICY.md) · [Privacy policy draft](PRIVACY_POLICY_DRAFT.md) · [Terms draft](TERMS_OF_SERVICE_DRAFT.md)
- [Deployment guide](DEPLOYMENT_GUIDE.md) · [Backup & recovery](BACKUP_AND_RECOVERY.md)
- [Admin sign-in guide](ADMIN_SIGNIN_GUIDE.md) · [Data verification guide](DATA_VERIFICATION_GUIDE.md)
- [Share kit for Facebook & social media](marketing/SHARE_KIT.md)

---

## Disclaimer

CAPIZ CONNECT is an independent community project developed by **Neyro**. It is **not affiliated with, endorsed by, or operated by any government office**. Official information belongs to the issuing offices; always verify critical details directly with them.

This is **not an emergency-response service**. In an emergency, contact official hotlines or emergency responders directly.

Transport information is informational only — not live arrivals, ticketing, or booking. OpenStreetMap listings are community-mapped and may be incomplete, outdated, or misplaced. The app makes no booking, availability, or price claims.

## License

No open-source license has been granted yet; all rights reserved. The public beta APK is free to download and use, and the source is published for transparency. A license will be considered if the project formally opens up.

<div align="center"><sub>Built for the Capiznon community — Roxas City and all 16 municipalities of Capiz.</sub></div>