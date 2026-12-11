# CAPIZ CONNECT Privacy Policy — DRAFT

> **DRAFT FOR LEGAL REVIEW — NOT IN EFFECT.** This is not legal advice, a certification of compliance, or a finalized user notice. A qualified reviewer and the founder must confirm the operator identity, applicable laws, lawful bases, contacts, vendors, transfers, retention periods, and user-rights procedures before publication or data collection.

**Proposed effective date:** To be supplied after legal approval.  
**Operator and privacy contact:** To be supplied by the founder; no official contact has been appointed.

## 1. Current prototype notice

The current source is a **local test build with a development content-suggestion backend**, not a production service. Reviewed application code contains no remote analytics, advertising, background device-location tracking, device-contacts, camera, microphone, payment, notification, community-posting, or live advisory integration. Optional Supabase email OTP for invited/existing accounts is implemented, and the authorized development project's public client configuration is present locally, but no hosted sign-in has been tested; guest browsing does not require it. No account is created through public registration. Invited signed-in users can intentionally transmit content suggestions to the development review service; guests cannot transmit them. Bundled public records come from identified official public sources and show source links and source-check dates; they are not live government feeds.

Search and filters run locally against bundled records plus any successfully refreshed published overlays. The optional Near me feature requests a foreground, approximate location only after the user taps it; the coordinate is compared with bundled town-center coordinates on the device to suggest the nearest area, is not persisted, and is not transmitted by the app. Theme, color palette, language, favorite contact IDs, suggestion drafts/status snapshots, and aggregate app-open/Explore-direction-request counters are deliberately persisted on the current browser/device through `shared_preferences`. The counters contain no personal identifier, are not transmitted, and cannot measure total installs, unique users, or active users. A suggestion contains its module/add-update action, optional target ID, target name, entered details, optional HTTPS supporting URL, local/remote identifier and status, timestamps, and review metadata where returned. It is not transmitted or published automatically: guests can only save/delete/share it locally, while an invited signed-in user must intentionally submit it. On remote submission, the development provider processes those content fields with the submitter account identifier and security/review metadata; authorized global super admins can read the inbox and record review decisions. The form instructs users not to enter personal or sensitive information, and local storage is not a secure account or encrypted evidence store. Users can remove favorites and delete permitted local drafts. Clearing browser/site data or uninstalling may remove local data without a recovery copy. Signing in or out does not synchronize or clear this local data; remotely submitted rows require a separately reviewed retention/deletion process.

When a user intentionally requests or verifies an OTP, the authorized development authentication provider will process the supplied email address, OTP/security events, account identifier, and session metadata to provide sign-in. Native sessions use `flutter_secure_storage`; supported web sessions use browser-local `SharedPreferencesLocalStorage`, which is not XSS protection. No such hosted sign-in or provider processing has been completed in the recorded local tests. The provider, region, retention, security records, account lifecycle, and privacy notices require founder and qualified legal/privacy review before production activation or collection.

Phone, email, website, map, social-page, source, and sharing actions occur only after an intentional tap. The selected external app or service then handles data under its own terms and privacy notice. No CAPIZ CONNECT production backend currently collects or stores the future data described below through this source. This statement covers only the reviewed local source, not technical logs or storage that a separately chosen host, device OS, app store, browser, map provider, or external service may produce under its own notice. The policy must be updated and rechecked whenever functionality, hosting, or storage changes.

## 2. Future information we may collect

Only categories required by an approved feature should be collected:

- **Account information:** sign-in identifier, authentication metadata, display name, role/approval status, locale, and preferences.
- **Public submissions:** posts, business/destination corrections, job information, directory correction details, event information, and associated source evidence.
- **Restricted submissions:** assistance or incident information only after safeguarding review, with explicit notices and minimal location/personal details.
- **User-generated media:** images and metadata deliberately uploaded, with permission/rights information where needed.
- **Technical and security records:** device/app diagnostics, IP/security logs, request IDs, crash data, and audit events, limited to defined operational purposes.
- **Support and rights requests:** information needed to verify and respond to a request.
- **Funding records:** only after legal/financial approval; donation/sponsorship transaction references and required accounting records. Payment card or banking credentials should be handled by an approved processor, not stored in the app database.

We should not request precise location, contact lists, sensitive personal details, or information about minors/vulnerable people unless a reviewed feature demonstrably requires it and a lawful, transparent safeguarding process exists.

## 3. Intended purposes

Future processing may support account security; search and favorites; publishing and verifying public information; moderation and abuse prevention; correction handling; service communications; accessibility/performance diagnostics; legal/accounting obligations where applicable; and transparent funding administration.

Personal data must not be sold. Sponsors must not receive user profiles or control verification, emergency information, or moderation. Public content should expose only information intentionally appropriate for publication; private submitter/account fields must remain separate.

The reviewer must map each processing purpose and data category to an applicable lawful basis and identify any consent that can be withdrawn. This draft does not assert a legal basis.

## 4. Public information and other people

Users should submit public office/business contact channels, not private personal contact details. Do not upload another person's private address, personal number, identifying story, precise location, or image without an appropriate basis and permission where required. Missing-person, lost-and-found, incident, and assistance features require separate rules and moderation before launch.

Community submissions are not official advisories. Source URLs, verification status, and last-verified dates are intended to describe information provenance, not to expose private reviewers or submitters.

## 5. Sharing and service providers

No production processors have been selected. Before launch, publish an accurate, current list or category description covering the chosen hosting/database, authentication, storage, maps, notifications, crash reporting, email, payment, and support providers as applicable.

Information may later be shared with contracted processors under appropriate terms, with authorized public offices only under an explicit reviewed workflow, or where legally required after review. Do not claim that data stays in a particular country until the selected regions, subprocessors, backups, and support access are verified. Cross-border transfer safeguards require legal review.

## 6. Retention and deletion

Specific periods are intentionally **to be determined**, not unlimited by default. The final schedule should cover inactive accounts, public posts, rejected/accepted corrections, moderation evidence, security/audit logs, assistance/incident records, funding records, support requests, and backup expiry.

Account deletion must distinguish immediate product visibility, active-system deletion, legal/security exceptions, and delayed backup expiry. Public-interest archives and accounting records require specific justification. Deletion requests must not be described as instantly erasing every backup unless that is technically true.

## 7. Security

Planned controls include least-privilege roles, server-side authorization, encrypted transport, protected secrets, restricted administrative access, audit records, upload validation, backups, and incident response. The backend-dependent controls are not implemented or active in the local test build; successful UI builds/tests do not establish security or legal compliance. No system can be guaranteed completely secure; this draft makes no absolute security promise.

## 8. Choices and rights

The final policy must explain applicable rights and how to exercise them, potentially including access, correction, deletion, restriction/objection, portability, consent withdrawal, and complaint routes, subject to applicable law and identity verification. No request address or statutory-response claim is finalized.

In the current local test build, guests can change persisted language/appearance settings, add/remove favorites, view their device-local usage counters, and create/delete/share their own local suggestion drafts. When an authorized provider is configured, an invited/existing user can request an email OTP, sign in, and sign out; this does not create public registration, synchronize local data, or provide account deletion/server-side deletion. No account-deletion or device-permission workflow exists. Future users should be able to request account deletion and withdraw optional permissions through device settings when those features exist. Essential public browsing does not require an account in the current design.

## 9. Children and vulnerable people

The founder and legal reviewer must determine age/assent rules and whether child-directed processing is permitted. Do not launch features involving minors or vulnerable people without age-appropriate notices, consent/guardian analysis where relevant, restricted visibility, safeguarding, and trained moderation.

## 10. Web storage, permissions, and third parties

The branded web app has no implemented remote product analytics or consent manager. It deliberately uses browser/device preference storage for functional settings, favorites, local suggestion drafts, and local-only usage counters as described above; no advertising or remote analytics storage is configured by application code. Before adding cookies, SDK identifiers, embedded maps, external scripts, or push notifications beyond what is strictly necessary, document their purpose and provide choices/notices required by the final legal review. Dialer, email, directions, external-site, and sharing handoffs are user initiated; third-party services have their own policies.

## 11. Changes and contact

Material changes require an updated effective date and appropriate notice; the legal reviewer should determine whether renewed consent is needed. Archive prior policy versions.

Before launch, replace this section with the verified operator identity, service/contact addresses, privacy request method, and relevant regulator/complaint information. Until those details and the entire draft are approved, this document must remain marked as a draft.
