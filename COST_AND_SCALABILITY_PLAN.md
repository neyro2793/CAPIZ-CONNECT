# Cost and Scalability Plan

## Status and cost rule

No paid service, hosting plan, backend, map, notification, payment, storage bucket, or production usage baseline exists. **Current provider pricing, quotas, regional availability, and backup capabilities require founder verification against official offerings before Phase 2.** This document deliberately provides no invented prices, free-tier amounts, or quotas, and does not promise permanent free operation.

Supabase/PostgreSQL is the implementation target of the local Phase 2 auth/SQL preparation, not a selected hosted project or committed purchase. Keep core information free to users and set an affordable founder-approved budget before provisioning hosted services.

## Options and total-cost trade-offs

| Option | Potential operating benefit | Principal cost/scaling risk | Portability and fit |
|---|---|---|---|
| Supabase/PostgreSQL | Managed relational database with optional auth/storage reduces initial operations and fits geographic, verification, role, and audit relationships | Database size/compute, bandwidth/egress, storage, auth, functions, realtime, backup tier, and support may be separately limited or billed | Standard PostgreSQL exports help; provider auth, storage, functions, and client behavior add lock-in. RLS expertise is essential |
| Firebase | Managed client/auth/notification ecosystem and elastic document services may accelerate suitable realtime features | Reads/writes/storage/egress and related services can scale with usage; query/data modeling may create extra reads or denormalization | Firestore models and Security Rules are less portable; relational verification/audit workflows may be harder. Current terms need review |
| Self-hosted PostgreSQL | Direct control of server size, extensions, region, exports, and database portability; infrastructure choice can be competitive | Administrator time, patching, monitoring, high availability, backups, security incidents, capacity, and separate auth/media/API services are real costs | Strong SQL portability, but operational scripts and surrounding services can still lock in. Best only with a capable operator |

A very inexpensive server or an advertised free tier is not the full cost of safe operation. Include human administration, verification/moderation, support, security, backup storage, restore tests, and accessibility work in the budget.

## Founder verification checklist before provider selection

Capture dated official links or quotes and an approver for:

1. Current entry/paid plan prices, taxes/currency, billing increments, payment method, and overage behavior.
2. Database compute/storage/connection limits, bandwidth/egress, API requests, auth users/operations, media storage/delivery, functions, realtime, notifications, and logs.
3. Project pause/throttling/deletion behavior, quota warnings, hard caps, spend controls, and support response scope.
4. Available data/storage/processing regions, backup frequency/retention, point-in-time recovery, export access, and restore support.
5. Domain, maps/tiles/geocoding, SMS/email/push, crash reporting, monitoring, app-store, security testing, and backup-storage costs.
6. Contract terms, attribution/licensing, data processing/subprocessors, cancellation, and migration/export restrictions.

No phase should rely on a quota merely because it appeared in an old tutorial or third-party comparison.

## Budget model without fabricated amounts

Maintain a monthly planning sheet with founder-supplied current values:

| Cost class | Formula or basis | Current amount |
|---|---|---|
| Backend | Selected base plan + measured overages + backup/PITR option | TBD after verification |
| Media/network | Stored GB-month + delivered/egress volume + processing | TBD after measurement |
| Communications/maps | Actual map/tile/geocode, push, email/SMS usage under selected terms | TBD; no provider selected |
| Web/domain/releases | Hosting + domain + store/account + signing/operations | TBD; no service selected |
| Operations | Development, security, support, moderation, verification, outreach, restore exercises | TBD by founder |
| Reserve | Founder-approved contingency based on risk and obligations | TBD |

Track committed versus discretionary spending. Donations/sponsorships are not active revenue and must not be assumed to cover costs. Legal/entity/accounting approval is required before collecting funds.

## Measure before scaling

Once staging/production is authorized, record a baseline by app version and time period:

- Active users and anonymous sessions, page/screen usage, search requests, list page size, and cache hit rate.
- Database storage/growth, slow queries, connections, CPU/memory where exposed, API latency/errors, and auth/function usage.
- Media count/size, image transformations, bandwidth/egress, offline/cache size, and notification/email/map consumption.
- Submission/moderation volume, verification backlog, support burden, backup size/duration, and restore success.
- Actual invoice and quota consumption, reconciled to telemetry without collecting unnecessary personal data.

Avoid high-cardinality analytics identifiers and precise user location merely for cost reporting.

## Scaling triggers and responses

Set alerts at founder-approved percentages of each **verified** limit; an initial proposal is warning at 70%, urgent review at 85%, and protective action before exhaustion according to provider behavior. These are internal planning thresholds, not provider quotas. Also trigger review on sustained user-visible latency/errors, abnormal egress, backup failure, or moderation backlog regardless of spend.

Apply the least disruptive response first:

1. Confirm telemetry and rule out abuse, retry storms, runaway jobs, or accidental public media URLs.
2. Reduce payload and image sizes, use thumbnails/lazy loading, cap page size, avoid polling/realtime where unnecessary, and cache appropriate public reads with freshness labels.
3. Add/adjust indexes from query plans; optimize N+1 calls and archive/partition only when measured growth warrants it.
4. Rate-limit and validate public writes; queue media processing/imports; gracefully disable nonessential sponsored/realtime features before essential directory reads.
5. Upgrade compute/plan or add read/cache capacity only after comparing current price and recovery/export implications.
6. Consider specialized search, CDN, read replicas, or service extraction only when evidence shows the modular monolith cannot meet requirements affordably.

Do not add microservices, Kubernetes, a separate search cluster, or multiple backend providers at the outset.

## Low-bandwidth and availability plan

Prioritize text-first essential contacts/advisories, compressed images, small pages, explicit retry, accessible error/empty states, and timestamped offline copies of suitable public records. Never silently present stale data as current. Critical safety information should have official-source guidance and must not depend solely on push notifications or one third-party map service.

If a paid quota is exhausted, preserve safe static/official-source information where lawful and available, disable expensive nonessential functions, and communicate limitations without claiming continuous emergency monitoring.

## Portability and exit plan

Use repository abstractions, documented PostgreSQL schema/migrations, standard CSV/JSON/SQL exports, original media export, and configuration inventories. Test exports before they are urgently needed. Record dependencies on provider-specific auth, storage URLs, functions, realtime, and maps; plan identity migration carefully because password credentials may not be portable.

Before changing providers, estimate downtime/data-loss windows, dual-write or cutover needs, DNS/store update lead time, backup overlap cost, legal/privacy changes, and rollback. The founder must approve the exit test and final deletion/export confirmation.

## Phase gates

- **Phase 1 and local test expansion:** no production cost commitment; bundled public records/resources and current-device preference storage require no project backend.
- **Before Phase 2:** founder verifies offerings, chooses provider/region/operator, sets budget/alerts and RPO/RTO, and approves export/recovery approach.
- **Before each public module:** estimate its new reads, writes, media, moderation, communications, and support load using measured baseline data.
- **Before expansion beyond Capiz:** demonstrate sustainable operations and restore/security/accessibility readiness; do not assume geographic growth is only a database change.
