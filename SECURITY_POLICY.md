# Security Policy

## Current status

This policy separates the implemented `0.3.0-beta.1+3` local client and tested development Phase 2 database from production controls. The app bundles 17 LGUs/473 barangays from official PSA PSGC 3Q 2026, 138 source-backed public contacts, 16 transport route options, 48 source-backed places, and 11 official resources. It provides local search/filtering, intentional external actions, and guest `SharedPreferences` theme/locale/favorites/suggestion drafts. Local drafts are not transmitted or reviewed automatically; invited signed-in users may intentionally submit them to the development review inbox, and the UI tells users not to include personal/sensitive information.

Optional Supabase email OTP is implemented for invited/existing accounts only through `AuthController` and `SupabaseAuthGateway`, using `shouldCreateUser: false`; there is no public sign-up. Missing configuration keeps sign-in unconfigured and guest browsing/local data available. `main.dart` initializes Supabase only when configuration is present. Authentication does not synchronize guest favorites or drafts.

The authorized development Supabase project has applied scoped roles, RLS/grants, guarded grant/revoke behavior, safe role-transition audit events, the official geography seed, and a moderated suggestion/publication/review service. Direct table writes are revoked; invited authenticated submission uses a validated fixed-search-path function with a per-account hourly limit, and only an active global super admin can publish/reject through trusted functions. Public clients can read only the published feed; suggestion owners can read their own rows and super admins the review inbox. There is no hosted OTP sign-in result, real invited-user/admin UI result, production content service, live synchronization, production deployment, embedded service secret, controlled privileged grant/revoke UI, emergency-response/payment service, or sensitive-data production service.

Final local checks on 2026-12-11 found no analysis issues, passed all **70** widget/unit tests, and built release web/debug Android artifacts with public development configuration. These are functional verification, **not a security assessment**. Development pgTAP passed **23/23 RLS**, **42/42 scope/audit**, and **20/20 suggestion/publication** assertions. No hosted OTP sign-in, real invited-user/admin UI workflow, controlled privileged grant/revoke operation, dependency or secret scan, penetration test, incident-response drill, backup/restore test, monitoring check, or physical-device security test has been performed. Phase 0 and Phase 1 are historically complete; production security activation remains separately gated.

The application must not be represented as an emergency-response service, production-ready platform, or securely launched public service while these controls are absent.

## Security ownership and reporting

Before any public or production deployment, the founder must designate a security owner, a private vulnerability-reporting channel, backup responders, and an incident contact tree. No reporting address has been appointed yet.

Until then, report a suspected vulnerability through a **private channel explicitly designated by the founder**, not a public issue or community post. Include reproduction steps, affected version, and potential impact; do not include real user data or credentials. Do not exploit, persist, access unrelated data, or disrupt services. No bug bounty, response-time guarantee, or safe-harbor legal commitment is established by this draft operational policy.

## Authorization model (required before relevant modules launch)

Only `super_admin` and `directory_admin` are defined in the applied development SQL; all other roles remain future. Global-super-admin suggestion review/publication is implemented in development, while controlled role grant/revoke and other operational admin workflows remain future. Apply least privilege and scope by content domain and geography where applicable.

| Role | Intended maximum capability |
|---|---|
| Guest | Read intentionally published public records; submit only specifically enabled public forms |
| Registered resident / tourist-visitor | Manage own account/preferences/favorites and own permitted submissions |
| Business owner | Propose changes to an approved claimed business; no official government or advisory privileges |
| Community moderator | Review assigned community content/reports; no role or finance administration |
| Barangay administrator | Manage assigned barangay official content only after authorization |
| Tourism administrator | Manage authorized tourism records and verification |
| Emergency information administrator | Review/publish authorized advisories and emergency information; no assumption of dispatch authority |
| Directory administrator | Local SQL prepares global, municipal, or exact-barangay scope; future directory review/verification must remain within that scope |
| Municipal administrator | Manage explicitly delegated municipal content without gaining unrelated domain privileges |
| Super administrator | Development SQL supports global role administration/audit read plus suggestion review/publication; future global configuration remains subject to audit and restricted-data controls |
| Finance role, if later approved | Manage only funding records; separate from ordinary moderation/admin roles |

Administrative access requires invitation/approval, strong authentication, and periodic review. Users must never self-assign roles. Every privileged request needs server-side permission, scope, account-state, and resource-state checks. Client-side route/button hiding is only cosmetic.

The development SQL enforces global-only super admins, global/municipal/exact-barangay directory scopes, active-scope uniqueness, revocation, and no self-approval. Authenticated direct SQL grant/revoke requires an active global super admin; a NULL actor requires an operator change-record or correlation reference. API roles have no assignment write grants, so an approved privileged service/operator workflow is still required. Assignment reads are owner-only; audit reads require global super admin.

For Supabase/PostgreSQL, RLS defaults to deny for the implemented development tables and is paired with executed security policy tests: 23/23 RLS and 42/42 scope/audit assertions passed after the official geography seed. Direct table writes by clients should be avoided for verification, role, moderation, import, and financial operations; use trusted functions/services. Equivalent server-side controls are required for any alternative backend.

## Secrets and configuration

- Never hardcode or bundle passwords, service-role keys, database admin URLs, signing/private keys, payment secrets, or unrestricted API keys in Flutter, web builds, source control, screenshots, or logs.
- Keep server secrets in the selected platform's secret manager and local development secrets in an excluded, founder-approved store. Rotate on suspected exposure and remove access for departing maintainers.
- `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are compiled public client configuration, not secret storage. Legacy `SUPABASE_ANON_KEY` is accepted as a fallback. `sb_secret_` values and service-role JWTs are rejected by `SupabaseConfig`; this check does not make it safe to embed any other secret.
- A public backend URL, publishable key, or legacy anonymous client key is not a substitute for authorization. Missing values leave the app guest-safe; partial/invalid configuration or initialization failure leaves auth unavailable without exposing the supplied key in the shown error.
- Only the blank `env/supabase.example.json` template is tracked for reference. The git-ignored `env/supabase.local.json` contains only the authorized development project's public URL/publishable key. Do not create or distribute placeholder credentials that look usable.
- Separate development, staging, and production projects, roles, data, and credentials. Never use production personal data in demos or tests.
- Native sessions use `flutter_secure_storage`; web sessions use Supabase `SharedPreferencesLocalStorage`. Web storage is accessible to the browser context and is **not XSS protection**. Prevent XSS, keep tokens out of URLs/logs/analytics, and do not treat either session store as account synchronization or backup.

## Application and API safeguards (future)

1. Validate all input on the server using allow-listed fields, length/range/type checks, and safe parameterized queries/ORM behavior.
2. Enforce object-level and function-level authorization to prevent insecure direct object references and cross-LGU admin access.
3. Apply rate limits, abuse controls, account-recovery protections, and request/body limits. Do not disclose whether private accounts or records exist unnecessarily.
4. Require HTTPS and secure cookie/token handling appropriate to each platform. Keep tokens out of URLs and analytics.
5. Allow only required media types and sizes; decode/re-encode where practical, scan content, generate safe storage keys, restrict executable content, and preserve rights/attribution metadata.
6. Escape/render text safely, protect admin web interfaces against CSRF/XSS where cookie-based, and apply suitable security headers.
7. Keep dependencies and Flutter/Android tooling reviewed and updated; evaluate advisories before upgrading and test the result.
8. Use safe logs with correlation IDs, not message contents, tokens, precise private locations, or sensitive assistance details.
9. Request device permissions only when a feature needs them, with an explanation and a usable denial path.

## Verification, audit, and public trust

Only authorized roles may mark directory records Verified or publish official advisories/barangay announcements. Community corrections and posts cannot become official automatically. Sources, last-verified dates, unverified/stale labels, and sponsored labels must survive API and cache transformations.

The applied development audit SQL covers only role grant/revoke events: actor/operator reference, action, assignment target, exact role/geographic scope, timestamp, correlation ID, and limited approval/revocation metadata. It excludes emails, tokens, credentials, and arbitrary before/after records; no client audit insert/update/delete grant is provided. This is access-restricted operational audit, not tamper-proof against database owners or privileged operators.

Future audit records for verification, official publication, imports, moderation, exports, and sensitive finance actions still require safe actor/target/scope/request/result metadata and implementation. Audit alteration/deletion requires a separately reviewed retention process. The development audit table and passing tests do not establish a controlled privileged grant/revoke operation or production audit workflow.

Dialer actions require an intentional user tap and handoff to the device dialer, never silent calls. Safety content must display source/freshness and an emergency-services disclaimer without promising monitoring or response.

## Data protection and retention

Classify data as public, private/user-owned, restricted, or administrative. Collect the minimum necessary; avoid precise location and sensitive personal details unless a reviewed feature requires them. Assistance, incident, missing-person, lost-and-found, and minor-related data require a specific safeguarding assessment before implementation.

Retention and deletion schedules, account deletion behavior, legal holds, backup expiry, and data-subject request procedures require founder and legal/privacy approval before collection. Encryption and access controls reduce risk but do not establish legal compliance. See `PRIVACY_POLICY_DRAFT.md` and `BACKUP_AND_RECOVERY.md`.

## Incident response plan (future operating procedure)

1. **Report and triage:** record time, reporter, affected systems, suspected data, and severity; preserve evidence safely.
2. **Contain:** revoke sessions/keys, disable vulnerable routes or uploads, isolate systems, or suspend publication as appropriate. Avoid destroying logs.
3. **Assess:** determine scope, data subjects, root cause, and ongoing risk using least-privilege investigation access.
4. **Recover:** patch, rotate credentials, restore from a verified clean backup if needed, and test authorization/integrity before reopening.
5. **Notify:** the founder and qualified advisers must determine contractual and legal notification duties and approved messages. Do not speculate publicly or conceal an incident.
6. **Learn:** document timeline, actions, control gaps, owner, and due date; complete a post-incident review.

Backup restoration alone is not proof of recovery; test access policies, data integrity, and application behavior. No incident response drill has yet occurred.

## Release security gate

Before production: complete threat modeling and access-control tests; remove demo content; verify secret scanning and environment separation; review dependencies, RLS/backend rules, uploads, logs, admin accounts, backups and an observed restore; publish reviewed legal/contact notices; and obtain founder sign-off. These are pending requirements, not completed attestations.
