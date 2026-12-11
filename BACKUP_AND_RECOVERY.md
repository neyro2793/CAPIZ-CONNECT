# Backup and Recovery Plan

## Current status

No production backend, media library, production deployment, backup job, approved recovery objective, monitoring, or restore test exists. The authorized development Supabase project contains identity/role/audit/geography tables, the official PSGC seed, and development suggestion/publication/review tables, but no production recoverability is claimed. The local app bundles 17 LGUs/473 barangays from official PSA PSGC 3Q 2026, 138 source-backed public contacts, 16 transport route options, 48 source-backed places, and official resources. Guest theme, language, favorite contact IDs, and local suggestion drafts are stored on the current browser/device through `SharedPreferences`; search/filter state remains in memory.

Local guest data has no automatic independent backup or account synchronization and may disappear after site-data clearing, uninstall, or device failure; drafts can be shared intentionally through the device's available share mechanism. Optional invited/existing-account Supabase email OTP code and public development configuration are present, but no hosted OTP sign-in has been completed. Native auth sessions use `flutter_secure_storage`; web sessions use `SharedPreferencesLocalStorage`, which is not XSS protection. Neither session store is a backup or a sync mechanism for guest data.

Four development migrations define and seed identity/PSGC/role/audit structures and suggestion/publication/review workflows. Their pgTAP scripts passed 23/23, 42/42, and 20/20 assertions. Source files and bundled public records can support reviewed rebuilding, but SQL, test scripts, development published rows, and web/Android build artifacts are not backups, deployed recoverability, or production releases. The workspace is not a git repository, and no project-managed independent source backup is configured.

This document remains a future production operating plan, not evidence of production recoverability. Phase 0 and Phase 1 are complete; local content expansion and the tested development Phase 2 foundation do not establish a production service. Production backup implementation remains pending provider-plan, operator, budget, and recovery approval.

Before production reliance, the founder must verify current plan pricing/quotas and backup/PITR capabilities and approve recovery objectives and retention. Do not claim that a managed provider automatically supplies a complete disaster-recovery process.

## Objectives to approve

Define and sign off these before production data collection:

- **RPO:** maximum tolerable data-loss window per data class.
- **RTO:** target time to restore each service level.
- **Retention:** duration for database backups, media recovery versions, configuration history, exports, and deleted-account remnants, with legal/privacy review.
- **Availability scope:** which public read-only information should remain available during partial failure and which submissions can safely pause.
- **Ownership:** named primary/backup operators, escalation route, and authorized access to decryption/signing material. Names and contact details are not yet assigned.

No numerical RPO/RTO or retention promise is currently approved. Select targets based on operational risk and affordable provider capability rather than guesswork.

## Scope of future backups

| Component | Recovery approach to design |
|---|---|
| PostgreSQL content, geography, directory, moderation, and audits | Automated provider backups plus independent, portable logical exports; include schema/migration ledger and verify consistency |
| Authentication | For the future invited/existing-account email OTP service, document provider export/recovery, invited-account recovery, OTP-related non-secret configuration, and session revocation; do not assume identities are portable between providers |
| Roles and scoped assignments | Include the locally defined `super_admin`/`directory_admin` assignments and role-transition audits in protected exports after deployment, with an offline emergency access process; avoid a single super-admin lockout |
| Media assets | Back up original/approved derivatives or verify object-storage versioning/replication; retain metadata, rights, attribution, and mapping to records |
| Server configuration | Version non-secret infrastructure settings, environment schema, storage/RLS/API rules, functions, scheduled jobs, and notification templates |
| Secrets and signing keys | Use a separate approved secret/key recovery process; never include plaintext secrets in ordinary database exports or source archives |
| Public application artifacts | Retain known-good Android/web artifacts, version metadata, build instructions, and dependency lock information |
| Operational documentation | Keep an accessible offline copy of contacts, provider consoles, recovery steps, legal/incident templates, and this runbook |

Public source URLs are not backups of CAPIZ CONNECT records. Provider replicas/high availability are also not substitutes for backups against deletion or corruption.

## Proposed starting schedule

This schedule is a **planning proposal**, not an active service-level commitment:

| Activity | Proposed cadence | Owner/evidence required later |
|---|---|---|
| Automated database backup | At least daily, with more frequent/PITR coverage if approved RPO requires it | Platform operator; successful job and retention evidence |
| Independent portable database export | Weekly initially; adjust to approved RPO and change volume | Encrypted storage operator; checksum and access record |
| Configuration/rules/functions export | After every reviewed production change | Release operator; artifact linked to release record |
| Media backup/version check | Daily job review where enabled | Storage operator; exception report |
| Backup failure review | Daily automated alert and each operational day | Named operator; resolved incident record |
| Isolated sample restore | Monthly for the initial service | Recovery operator; observed timings and integrity results |
| Broader recovery exercise | Quarterly or after major architectural change | Founder-approved exercise report and corrective actions |
| Recovery access/key check | Quarterly and whenever an operator changes | Two-person/access review where practical |

The founder must confirm feasibility and current provider costs before adopting this cadence. Backup data must be encrypted in transit and at rest where supported, access logged, least-privilege restricted, and stored separately from the production failure domain where practical.

## Backup validation

A green backup job is insufficient. For each scheduled check:

1. Confirm expected database, migration ledger, storage inventory, and configuration artifacts are present.
2. Record file/object sizes, timestamps, provider job status, and cryptographic checksums for independent exports.
3. Test decryption/access using the designated recovery identities without exposing secrets in logs.
4. Review failures and retention deletion; ensure expired personal data is not silently reintroduced into long-lived uncontrolled exports.
5. Monitor storage usage and current provider quota/cost so backups do not stop unexpectedly.

Do not download production backups to an unmanaged personal device for convenience.

## Isolated restore runbook — future

Perform tests in a new isolated project/instance, never by overwriting the only production copy:

1. Declare an exercise or incident, record the operator, source version, backup point, suspected data-loss window, and target environment.
2. Restrict public writes if actual recovery is underway; preserve evidence and prevent further damage.
3. Create isolated database/auth/storage targets with production-equivalent security rules and no public exposure.
4. Restore schema/migrations and database content using the selected provider's documented procedure or a tested PostgreSQL custom-format export. Record the exact tool versions and commands used at that time.
5. Restore media and non-secret configuration using an inventory/manifest. Recover secrets through the separate approved key process, never from documentation.
6. Run migration compatibility, foreign-key, row-count/checksum, and representative record comparisons appropriate to the recovery point.
7. Verify RLS/deny rules and auth/session behavior before connecting a client. Test anonymous, ordinary user, scoped admin, revoked role, and restricted-record access.
8. Check directory sources/statuses, advisory provenance, moderation/audit continuity, media links, search indexes, scheduled jobs, and absence of leaked private fields.
9. Measure actual restore duration and recovered timestamp against approved RTO/RPO. Record gaps and corrective owners.
10. Obtain authorization before switching production traffic. Preserve the pre-recovery state until integrity and required retention/legal decisions are reviewed.

Do not run destructive `DROP`, clean restore, storage deletion, or production overwrite commands as a routine test.

## Disaster decision guide

- **Bad deployment, healthy data:** halt rollout and restore the prior compatible app/config; use a forward fix if a schema change cannot safely reverse.
- **Accidental content update/deletion:** stop further damage, identify scope, and restore selected records from a verified point with audit notes rather than replacing the whole database unnecessarily.
- **Compromised credentials/admin:** revoke sessions/keys, preserve logs, assess changes, rotate secrets, and recover only after access is controlled.
- **Database corruption/provider loss:** use isolated restore, then reconcile accepted writes and media from the known recovery point; communicate uncertainty truthfully.
- **Lost signing/recovery secret:** follow the provider/store recovery process; do not invent a replacement identity or bypass store security.

The security owner and legal/privacy advisers must assess notification obligations. No public incident message should promise zero loss or assign causes before evidence is available.

## Export and deletion reconciliation

Maintain documented CSV/JSON/PostgreSQL export formats and checksums, with separate controlled handling for public versus restricted data. Keep a deletion/tombstone process so legally or contractually required erasures propagate to exports and backup expiry where feasible. A restore should replay required deletion/tombstone records rather than republishing removed personal data.

No backup or restore command has been run, and no recovery capability should be claimed until an observed isolated restore meets the approved objectives.
