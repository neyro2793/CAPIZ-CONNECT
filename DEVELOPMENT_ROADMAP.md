# Development Roadmap

## Control rule

**Phase 0 and Phase 1 are complete.** The founder subsequently authorized a controlled expansion with lawful public data and the Phase 2 secure foundation. The current **local test version `0.3.0-beta.1+3`** includes complete Capiz geography, 138 bundled public contacts, 16 bundled transport route options, 48 bundled places including Roxas City Shopping/Food & Dining, persistent local state, external handoffs, unified suggestions, and optional invited-account OTP. Four reviewed migrations and the official PSGC seed are applied to the authorized development Supabase project, with 85 passing pgTAP assertions. Remote submission is restricted to invited signed-in users and review/publication to a global super admin; this is not production phase completion or a public service launch.

Hosted **Phase 2 acceptance and every later production phase remain gated** on an invited-account OTP smoke test, controlled privileged grant/revoke operations, reviewed backups/monitoring and observed restore, operating ownership, legal approval, authorized publishers, and release decisions. Development browser sign-in and passing tests do not establish production readiness.

## Phase 0 — Workspace inspection and technical assessment

**Status: complete.** Workspace, toolchain, architecture, dependencies, platform configuration, and build health were assessed; findings and recommendations are documented.

- Workspace initially contained only `promt.md`; an Android/web Flutter application and product foundation now exist.
- Installed toolchain is Flutter 3.50.1 stable and Dart 3.14.0.
- Package metadata is `capiz_connect`, version `0.3.0-beta.1+3`, Dart SDK `^3.14.0`.
- Supabase/PostgreSQL is the implemented Phase 2 client/SQL target. The authorized `capiz-connect-dev` project is in Northeast Asia (Tokyo), `ap-northeast-1`; current pricing, quotas, backups, export, and operating ownership still require founder verification before production reliance.

## Phase 1 — App foundation and UI skeleton

**Status: complete.** The original foundation delivered the branded app entry point, green/blue Material 3 themes, English/Filipino localization, responsive five-destination navigation, Home/Directory/module routes, reusable status UI, and guest Profile controls. Original Phase 1 verification is preserved in `PHASE_1_REPORT.md`; it is historical evidence and is not rewritten as local-test evidence.

## Controlled local test expansion — 2026-12-10

**Status: implemented for local Android/web testing, not production.**

| Deliverable | Implemented state |
|---|---|
| Complete Capiz geography | PSA PSGC 3Q 2026: 16 municipalities, Roxas City, 473 barangays; searchable area pages with codes and source attribution |
| Real public Directory seed | 138 source-checked records across all eight categories: 48 medical, 18 police, 19 emergency, 16 fire, 16 government, 11 utilities, 8 transportation, and 2 other public services; every LGU has medical coverage |
| Transport Guide | 16 reviewed route options with search/area filters, boarding points, known/unknown fares and schedules, sources, and check dates; no live arrivals or booking claim |
| Explore discovery | 48 source-backed places across 16 areas, including 5 Shopping and 8 Food & Dining records limited to Roxas City; text/area/category filters, official sources, honest empty states, seafood/coastal identity, trip shortcuts, and per-place textual Google Maps directions without invented coordinates |
| Directory journeys | Search across record fields, category/area/favorites filters, result counts, details, favorites, share, source/status/check-date display |
| Intentional external actions | Dialer-only phone handoff, email composer, official HTTPS website/social/source links, Google Maps search/route handoffs, system share; no automatic call/email |
| Unified suggestions | Directory, Transport, Explore, and general addition/update forms; validation and optional HTTPS source; persistent local outbox/delete/share; invited signed-in remote submission with explicit failure/local states; one-time legacy correction migration |
| Development admin review | Backend-authorized global-super-admin inbox, reviewed full-record JSON publication, rejection notes, audit records, atomic RPCs, and published-feed merge by stable ID; no hosted end-to-end admin UI result yet |
| Visual identity and startup | Visible TABANG renamed to LIGTAS CAPIZ; persisted Ocean Blue/Civic Green palettes, light/dark/system modes, branded web/Android launch resources, Flutter startup, and SnackBar feedback |
| About and local insights | Universal mission, official seafood attribution, feature/safety summaries, Developed by Neyro, and non-identifying device-local app-open/direction-request counters; no remote user-count claim |
| Persistent guest state | Appearance, palette, language, favorite IDs, local suggestion drafts, and local usage counters survive restart on the current browser/device through `SharedPreferences` |
| Useful module content | 11 official Ligtas/Explore/Community/Jobs/Barangay resource links plus relevant Directory contacts; no fabricated live feed or vacancy |
| Home integration | Search/area input opens filtered Directory results; advisory/event shortcuts lead to honest official-resource areas; the main banner follows the selected palette |
| Data and persistence tests | Nonempty/unique/HTTPS real-data integrity tests, module-resource checks, preference/store/action unit tests, malformed-data handling, published-codec/merge fallback, and suggestion status/persistence coverage |
| UI and responsive tests | Search/filter/details/favorites/suggestion validation, guest/invited/admin workflows, business categories, small Android viewport, wide NavigationRail, Jobs/Barangay, LIGTAS, About, startup, local usage, directions, language/theme/palette |
| Android build workaround | Kotlin incremental compilation disabled after a confirmed cross-drive cache failure; normal compilation and checks remain enabled |

**Source checked is not Verified.** Development admin publication is implemented and SQL-tested, but there is no hosted OTP/admin UI result, production reviewer operation, government certification, or emergency-response operation. See `CAPIZ_DIRECTORY_DATA_GUIDE.md` for the exact source register.

## Phase 2 — local secure foundation

**Status: hosted development foundation implemented and security-tested; Phase 2 acceptance and production remain pending.**

- Optional Supabase email OTP uses invited/existing accounts only (`shouldCreateUser: false`), safe validation/error keys, and no public self-service registration. The authorized development project's public URL/publishable key are supplied through the git-ignored local configuration; no hosted OTP sign-in has yet been completed.
- `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are supported as public compiled configuration; legacy anon keys are accepted for compatibility. Secret/service-role keys are rejected client-side.
- Missing or failed account initialization degrades only account functionality; guest browsing and local data remain available. Sign-in/sign-out preserves favorites, local suggestion drafts, appearance, palette, language, and usage counters; no sync is claimed.
- Native auth sessions use `flutter_secure_storage`; supported web persistence uses `SharedPreferencesLocalStorage`, not a claim of browser-XSS protection.
- Four migrations applied to development define PSGC parentage, scoped `super_admin`/`directory_admin` assignments, restrictive RLS/grants, guarded grant/revoke operations, safe audit metadata, the official PSGC seed, and moderated suggestion/publication/review structures.
- Hosted geography verification returned **1 province, 17 LGUs, 473 barangays, zero orphan municipalities, and zero orphan barangays**.
- Transactional pgTAP verification passed **23/23** RLS, **42/42** scope/audit, and **20/20** suggestion/publication assertions. Synthetic fixtures use `99999...` geographic codes and rollback rather than modifying real PSGC rows or retaining synthetic content.
- Still pending: invited test-account/email-template setup and hosted OTP smoke test, real invited-user/admin UI workflow, controlled privileged grant/revoke workflow, backups/monitoring and observed restore, security/privacy acceptance, and release decisions.

## Later phases — planned and production-gated

| Phase | Planned scope and exit evidence | Dependencies / gate |
|---|---|---|
| **2 — Backend and secure foundation** | Approved provider/region; reviewed migrations; auth/recovery; scoped roles; secure configuration; audit logs; backup/restore evidence; monitoring; authorization tests | Founder approval, verified current provider prices/quotas/capabilities, operator and budget, approved security/privacy design |
| **3 — Production CAPIZ DIRECTORY** | Reviewed geographic register and controlled imports; remote synchronization; admin verification/history; moderated correction queue; freshness monitoring; production journey tests | Phase 2, authoritative sources, trained directory admins, authorized review operation. Local search/favorites/handoffs already exist but do not satisfy these production gates |
| **4 — LIGTAS CAPIZ** | Verified live advisories, preparedness/resources, carefully designed assistance/incident workflows, moderation and safety tests | Authorized information publishers, safeguarding/privacy review, clear emergency disclaimers and operational boundaries |
| **5 — EXPLORE CAPIZ** | Destinations, tourism categories, businesses/events discovery, licensed maps/media, corrections and current visitor information | Source-backed tourism/business data, provider licensing/quota review, image rights and moderation |
| **6 — Community, Jobs, Barangay Connect** | Community posts/reports, expiring jobs, employer checks, scoped barangay profiles/announcements and moderation | Community/moderation rules, staffing, role authorization, abuse and jobs-safety controls |
| **7 — Admin Dashboard** | Permission-specific user/content/verification/moderation/audit tools, reporting and operational health | Real workflows from Phases 2–6, strong admin security and denial-path tests |
| **8 — Funding and Sponsorship** | Lawful donation/sponsorship workflows, transparent restricted finance records and labeled placements | Separate authorization plus legal entity/arrangements, agreements, accounting/tax/financial controls; no paywall or sponsor influence |
| **9 — Hardening and release preparation** | Security/performance/accessibility review, critical integration tests, observed backup restore, release/rollback/support runbooks and final legal notices | All launch-scope module evidence, verified contacts/content, release owner and founder sign-off |
| **10 — Expansion** | Carefully scoped additional Panay/Philippine coverage using configurable geography | Stable Capiz operations, sustainable costs/staffing, local source/review partnerships and explicit expansion approval |

## Cross-phase milestones and dependencies

1. **Founder decisions:** backend/budget/region, operator contacts, product content policy, and launch geography verification.
2. **Trust before content:** provenance and source checks now exist; authorized roles, audits, freshness operations, and controlled review must precede any Verified publication.
3. **Safety before submissions:** privacy, safeguarding, rate limits, moderation, and retention precede assistance, incident, community, or missing-person-related features.
4. **Measured scaling:** paginate/index/cache from observed needs; add infrastructure only from measured usage and verified limits.
5. **Recovery before production:** backup jobs and observed isolated restores precede reliance on real user/public records.
6. **Legal gates:** drafts remain drafts until qualified review; payments remain blocked until organizational and financial approval.

## Verification record

Completed local-test checks:

- `dart format lib test`: completed.
- `flutter analyze`: no issues found.
- `flutter test`: all **70 tests** passed, including all-category population, 17-LGU medical coverage, transport production-data integrity and UI filters, real-data integrity, PSGC/Explore coverage, Roxas-only Shopping/Dining, suggestion validation/persistence and guest/invited/admin workflows, published-content codec/merge/fallback, local auth/UI behavior, area/barangay journeys, branded startup, About/Neyro/local usage, palette persistence, and mocked directions/SnackBar verification.
- The final mobile-browser verification covers the 48-place metric, 5 Shopping and 8 Food & Dining filters, Ninos search with corrected `1 place found` copy, suggestion-drafts guest/local-data labels, My suggestions (0), disabled Share suggestions, guest admin denial, and Ocean/System/English retention. The current-page console had zero errors/warnings, no failed requests were reported, and the app/main script/asset manifest returned HTTP 200. Earlier checks covered Carol Square identity, Ninos update prefill, guest validation/local save, disabled remote submission, persistence after reload, confirmed deletion of the synthetic draft, branded loading, LIGTAS, Explore/trip planning, a real Google Maps route handoff, About/local counters, palette/dark/popup behavior, and preference persistence.
- Hosted development pgTAP: **23/23** RLS, **42/42** scope/audit, and **20/20** suggestion/publication assertions passed; PSGC seed counts and zero-orphan checks were observed after migration.
- Latest web/APK builds use the public development dart-define file and succeeded; no hosted OTP/admin UI or physical Android device/emulator test was performed.

Final build and browser evidence is maintained in `CHANGELOG.md` and `DEPLOYMENT_GUIDE.md`. Passing local checks do not establish real-device certification, production security, accessibility sign-off, deployment readiness, or current emergency availability.

**Next gate:** complete a hosted invited-account OTP smoke test and controlled privileged grant/revoke review, then verify backups/monitoring and an observed isolated restore before production reliance. Founder/operator review, current provider limits, security/privacy acceptance, and legal approval remain required. Production rollout and later modules still require explicit operating, budget, security, and legal decisions.
