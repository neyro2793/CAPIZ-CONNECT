# Database Schema

> **Applied development Phase 2 schema plus future design.** Four migrations define and seed identity/geography, role-audit structures, moderated content suggestions, a public published-content feed, and content review events in the authorized development Supabase project. Hosted verification returned 1 province, 17 LGUs, 473 barangays, and zero orphan relationships; pgTAP passed 23/23 RLS, 42/42 scope/audit, and 20/20 suggestion/publication assertions. This is development evidence, not production readiness, backup/restore evidence, hosted end-to-end app verification, or a deployed production Directory service. Sections covering other content/modules remain proposals.

## Design goals

Use normalized PostgreSQL for source-backed public content, scoped permissions, verification history, and auditability. Store timestamps as `TIMESTAMPTZ` in UTC, use UUID primary keys unless a natural code is more appropriate, and use foreign keys with explicit delete behavior. Prefer `archived_at`/status for public-content history; do not use soft deletion to retain personal data indefinitely.

Common future content columns are `id UUID PRIMARY KEY`, `created_at TIMESTAMPTZ NOT NULL`, and `updated_at TIMESTAMPTZ NOT NULL`; they are omitted from some proposed rows below for brevity. Administrative `created_by`/`updated_by` references should identify users without exposing private profiles.

## Development Phase 2 migrations — applied and tested

| File | Actual development definitions |
|---|---|
| `supabase/migrations/20261210000001_phase2_identity.sql` | PSGC-coded `provinces`, `municipalities`, and `barangays`; `roles`; scoped `user_role_assignments`; active-role helpers; grant/revoke guard trigger; RLS, policies, and grants |
| `supabase/migrations/20261210000002_phase2_audit.sql` | Restricted `audit_events`; safe grant/revoke audit trigger; super-admin read policy and grants |
| `supabase/migrations/20261210000003_phase2_geography_seed.sql` | Transactional official PSGC seed: 1 province, 17 LGUs, and 473 unique barangays, generated from the reviewed 3Q 2026 workbook |
| `supabase/migrations/20261210000004_content_suggestions.sql` | `content_suggestions`, `published_content`, and `content_review_events`; validated submit/reject/publish functions; owner/admin inbox reads, public published-feed reads, direct-write revocation, and per-account submission limits |

### Actual geographic and identity structures

| Table | Local SQL definition |
|---|---|
| `provinces` | Ten-character PSGC `code` primary key, nonblank `name`, and generated prefix used for child integrity |
| `municipalities` | Ten-character PSGC `code` primary key, nonblank `name`, generated province code/prefix, and composite foreign key to the parent province |
| `barangays` | Ten-character PSGC `code` primary key, nonblank `name`, generated municipality/province codes, and composite foreign key enforcing the parent municipality |
| `roles` | Stable `code` and description; inserts only `super_admin` and `directory_admin` |
| `user_role_assignments` | UUID `id`, `auth.users` reference, role, optional municipality/barangay scope, approval/revocation metadata, active-scope uniqueness, parentage checks, and no self-approval |

The Flutter app and development database separately contain the same 17 LGUs and 473 barangays sourced from the official PSA PSGC 3Q 2026 register. The identity migration defines authoritative PSGC code formats and parentage; the third migration supplies the official geographic seed rows. pgTAP fixtures use synthetic `99999...` codes and rollback so they do not alter or collide with real PSGC data.

`super_admin` is global only. `directory_admin` may be global, municipality-scoped, or exactly barangay-scoped; child scope does not confer municipality-wide or unrelated access. Revoked assignments do not authorize. Guest access needs no user row. Client-supplied role IDs or editable JWT metadata are not proof of authorization.

There is no local application `users` profile table, general `permissions`/`role_permissions` model, or public account registration. Additional resident, visitor, business, moderator, municipal, tourism, emergency, and finance roles remain future designs requiring approval and scoped authorization. The development suggestion service uses only the existing global `super_admin` for publication/rejection; hiding its UI is not the authorization boundary.

### Actual suggestion and published-feed structures

| Table/function | Actual development behavior |
|---|---|
| `content_suggestions` | UUID/id and submitter, module/add-update action, optional stable target ID, target name/details/optional HTTPS source, pending/approved/rejected status, timestamps, reviewer and notes; validated lengths and review-state constraints |
| `published_content` | `(content_type, content_key)` primary key, reviewed JSON payload, originating suggestion, publisher, and publication timestamp; Directory/Transport/Explore only |
| `content_review_events` | Actor, submit/reject/publish action, suggestion reference, timestamp, and allow-listed event metadata |
| `submit_content_suggestion` | Invited authenticated submission through a trusted function; validates through table constraints, records audit, and limits each account to five submissions per hour |
| `reject_content_suggestion` | Active global-super-admin-only pending rejection with review metadata and audit |
| `publish_content_suggestion` | Active global-super-admin-only atomic full-record publication, common/module validation, stable update-key enforcement, approved status, and audit |

Anonymous/authenticated direct table writes are revoked. Owners can read their own suggestions, global super admins can read the inbox/review events, and anonymous/authenticated clients have read-only access to published content. General suggestions can be reviewed/rejected but cannot become structured published records. Shopping/Dining payloads must use `roxas-city`. Rollback-only pgTAP passed 20/20 assertions, and a later read-only query found zero rows in all three tables.

## CAPIZ DIRECTORY

The app currently bundles 138 source-backed public contacts, 16 transport route options, and 48 source-backed Explore places in Dart. The fourth development migration adds the generic suggestion/published-feed tables documented below, not the normalized production Directory design. Approved feed records overlay bundled records by stable ID after refresh. The following directory/content tables remain future designs.

| Table | Principal proposed fields and relationships |
|---|---|
| `directory_categories` | `id`, unique `slug`, `name`, optional `parent_id`, `sort_order`, `is_active` |
| `directory_sources` | `id`, `source_type`, `title`, `url` nullable, `description` nullable, `published_on` nullable, `accessed_on`, `evidence_notes`; require URL or description |
| `directory_contacts` | `id`, `name`, `agency`, `category_id`, `municipality_id`, optional `barangay_id`, `public_office_title` nullable, `street_address` nullable, `latitude`/`longitude` nullable, `operating_hours` nullable, `website_url`/`social_url` nullable, `service_notes` nullable, `source_id`, `last_verified_at` nullable, `verification_status`, `verified_by` nullable, `verification_notes` nullable, `archived_at` nullable |
| `directory_contact_channels` | `id`, `contact_id`, `channel_type` (landline/mobile/email/other approved public channel), `label`, `value`, `source_id`, `is_active`; multiple official channels per office |
| `directory_corrections` | `id`, `contact_id`, optional submitter `user_id`, `field_summary`, `details`, `submitted_source_url` nullable, `review_status`, `reviewed_by` nullable, `reviewed_at` nullable, `resolution_notes` nullable |
| `directory_verification_history` | `id`, `contact_id`, `previous_status`, `new_status`, `source_id`, `notes`, `verified_by`, `verified_at` |
| `favorites` | `user_id`, `contact_id`, `created_at`; unique `(user_id, contact_id)` |

Use a check constraint or lookup for exactly these public statuses: **Unverified**, **Pending verification**, **Verified**, **Needs updating**, **Inactive**. A Verified row should require source evidence, a privileged verifier, and `last_verified_at`. Corrections never update `directory_contacts` automatically. Keep private submitter information restricted and out of public API views.

Coordinates require range checks and verification; numeric coordinates are sufficient initially, with a geospatial extension considered only when proximity queries justify it. Public channels must contain office/service contact information only, never scraped personal details.

## Other future content domains

These are conceptual tables to refine when their module phase is authorized:

| Domain | Proposed tables and key fields |
|---|---|
| Safety | `advisories` (`municipality_id` nullable, `title`, `body`, `source_id`, `verification/publication status`, `published_by`, `published_at`, `expires_at`); `emergency_resources` (type, geographic scope, optional `directory_contact_id`, source/verification fields) |
| Assistance and incidents | `assistance_requests` and `incident_reports` with restricted submitter details, broad location rather than unnecessary precise location, moderation status, timestamps, and consent/review metadata; exact fields require safeguarding design |
| Explore | `destination_categories`, `destinations` (category, geography, public details, source, verification, coordinates, archive state); `events` (organizer/source, venue or geography, start/end, publication status) |
| Businesses | `business_categories`, `businesses` (owner claim status, category, geography, public details, verification, sponsorship independence); owner claims and corrections can use dedicated workflow tables |
| Community | `community_posts` (author, geography, body, moderation/publication status), `comments`, `reactions` with unique user/post/reaction rules, and moderation references |
| Jobs | `employers` (public profile and verification), `job_listings` (employer, geography, description, application instructions, `expires_at`, moderation status) |
| Barangay | `barangay_announcements` or a generalized scoped announcement table (`barangay_id`, source, author/publisher, publication status, schedule details as structured related records where needed) |
| Shared operations | `media_assets` (owner, storage key, MIME type, byte size, dimensions, alt text, rights/attribution, scan/review status), `reports`, `moderation_actions`, `notifications`, and `audit_logs` |
| Funding, only after legal approval | `sponsorships` and restricted `funding_records` with agreement/receipt references and finance-role access; no payment card credentials in PostgreSQL |

Avoid creating every table preemptively. Each migration should be driven by an approved module and a real use case.

## Relationships and integrity rules

- A municipality belongs to one province; a barangay belongs to one municipality. Public records reference valid geography rather than duplicating names.
- Directory contacts have one category, one source for the current verification, and many channels and verification events. Additional evidence can use a future contact-source join table if multiple sources are common.
- An advisory marked official requires a trusted publisher, source, and publication timestamp. A community author cannot become an official publisher through content ownership.
- Job searches include only unexpired, published rows; enforce expiry in backend/query logic and scheduled maintenance where needed.
- Moderation actions reference the target type/id, actor, reason, and timestamp. Consider separate link tables if polymorphic foreign keys cannot be enforced cleanly.
- Future content/workflow audit records should include actor, action, target, timestamp, request/correlation ID, result, and safe change metadata as applicable. Local role grant/revoke events use a narrower allow-list and no arbitrary before/after payload. Do not store secrets or unnecessary sensitive values in audit payloads.

## Proposed indexes

Create indexes from measured query patterns; initial candidates are:

- `barangays(municipality_id, name)` and `municipalities(province_id, name)`.
- `directory_contacts(municipality_id, category_id, verification_status)` with archived records filtered appropriately, plus `directory_contacts(barangay_id)` and `directory_contacts(category_id)`.
- A trigram or full-text search index on directory name/agency only after PostgreSQL search behavior and localization are tested. A normal B-tree index alone does not provide arbitrary substring search.
- `directory_contact_channels(contact_id)` and unique active channel rules where duplicates are invalid.
- `directory_corrections(review_status, created_at)` and verification history `(contact_id, verified_at DESC)`.
- Advisories/events/jobs partial indexes on published, current records with appropriate geography and time ordering.
- Community posts `(municipality_id, created_at DESC)` for published rows; moderation queues `(status, created_at)`.
- `favorites(user_id, contact_id)`, role assignments on `user_id` and scope, and audit logs on `(target_type, target_id, created_at)` after the final audit target design is selected.

The identity migration declares active-scope and assignment-owner indexes; the suggestion migration declares submitter/created-at and status/created-at indexes. The remaining candidates above are proposals for future normalized content tables; only indexes actually declared by the four applied migrations exist in the development database.

## Access classification and RLS

### Applied development definitions and executed policy tests

- `anon` and `authenticated` receive SELECT on provinces, municipalities, and barangays, with public-read RLS policies and no write grants.
- Authenticated users receive owner-only SELECT on their own role assignments. The roles table has no general client read grant.
- Audit SELECT is granted to authenticated users but restricted by RLS to an active global `super_admin`; anonymous and ordinary authenticated users cannot read it.
- Anonymous, authenticated, and `service_role` have no client table write grants. Direct SQL/operator role changes are guarded: an authenticated actor must be an active global super admin, while a NULL actor requires an operator change-record or correlation reference. Grants must start active; identity/scope/approval metadata is immutable; an active assignment can be revoked only once.
- Grant/revoke triggers create exactly the corresponding role-transition audit events with safe scope and approval/revocation metadata. They do not store emails, tokens, credentials, or arbitrary before/after snapshots. Audit access is restricted and the design is not tamper-proof against database owners or privileged operators.

### Classification for future content

- **Public:** published geographic records, verified/publishable directory data as policy allows, public advisories, destinations, and approved listings. Unverified content must be visibly labeled if publicly shown.
- **User-owned/private:** favorites, profile settings, own correction/submission status, and private notifications. Current favorites, settings, and local suggestion drafts remain guest-local `SharedPreferences` data and are not synchronized by auth.
- **Restricted:** assistance requests, incident details, account/security data, financial records, and sensitive moderation evidence.
- **Administrative:** role assignment, verification history, audit logs, imports, and privileged source records.

Future content RLS should default to denial, permit only intended public reads, restrict owner rows, and rely on non-client-editable role evidence. Service-role access bypassing RLS must remain server-side. Before any deployment, execute policy tests covering anonymous, owner, non-owner, scoped admin, wrong-scope admin, revoked-role, grant/revoke, and audit cases.

## Migrations, retention, and export

The four ordered Phase 2 migration files use transactions and are applied to the authorized development project. `supabase/tests/phase2_rls_test.sql` declares `plan(23)`, `phase2_scope_audit_test.sql` declares `plan(42)`, and `content_suggestions_test.sql` declares `plan(20)`; all passed. Their synthetic rollback-only transactions cover RLS, scope, grant/revoke, audit, submission, publication, rejection, public-feed access, and rate limiting. Hosted counts confirmed 1 province, 17 LGUs, 473 barangays, and zero orphan relationships; a later read-only query found zero suggestions, published rows, and review events. These results do not establish production acceptance, migration rollback evidence, or a production migration ledger/release process.

Before staging/production, test clean and representative upgraded copies again and preserve the development evidence separately. Use backward-compatible expand/migrate/contract releases and tested forward fixes or explicit rollback scripts; never edit an applied production migration silently. No hosted OTP sign-in, real invited-user/admin UI workflow, production content synchronization, privileged grant/revoke UI, emergency-response, or payment workflow is available.

Retention periods are **not yet approved**. Define them per data class with legal/privacy review before collection, including auth identities, role assignments, correction submissions, moderation evidence, audit records, deleted accounts, and backups. Provide CSV exports for reviewed tabular directory/geographic data and JSON or SQL exports for portable structured records; document field mappings and exclude private/restricted data unless an authorized export procedure applies.

No production data backup, monitoring, restore test, or recovery capability exists yet; see `BACKUP_AND_RECOVERY.md`.
