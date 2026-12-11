# Data Verification Guide

## Status

The local test build now bundles 138 source-checked public-office/service records, 16 transport route options, 48 source-checked places including 13 Roxas City Shopping/Food & Dining records, and 11 official resource links. The original records were reviewed on 2026-12-10; the added business records were checked during the 2026-12-10/11 expansion and retain their individual source/check dates. Geography comes from the official PSA PSGC 3Q 2026 workbook (current as of 30 September 2026): 17 LGUs and 473 unique barangays with validated codes and parentage. Exact sources and omissions are registered in `CAPIZ_DIRECTORY_DATA_GUIDE.md`; automated integrity tests require unique records/codes, valid area relationships, parseable check dates, HTTPS source URLs, all-category population, 17-LGU medical coverage, Roxas-only business scope, and transport data validity. The bundled dataset is not a live government feed; development publication is a separate reviewed overlay, not government certification or a production verification operation.

No hosted reviewer sign-in, independent second review, or production verification operation has been observed. The UI therefore uses **Source checked**, not an official **Verified** claim. Four development role/audit/geography/suggestion migrations are applied and passed 85 pgTAP assertions. The development review inbox and atomic publication functions are implemented and SQL-tested, but rollback-only tests and fake-repository widget tests do not create a hosted end-to-end admin result, production reviewer identities, or production verification history.

Never invent or infer a phone number, email, address, officeholder, schedule, coordinate, price, facility, advisory, event, job, or public announcement. If evidence is missing, leave the field blank or the record unpublished/unverified as appropriate.

## Principles

1. **Source-backed:** every material public fact has traceable evidence and an access/review date.
2. **Appropriate authority:** an authorized reviewer applies a label; authorship or payment does not establish verification.
3. **Clear provenance:** users can distinguish official, community-submitted, unverified, needs-updating, and sponsored material.
4. **Minimum personal data:** publish public office/service channels, not private individuals' details; collect only what review needs.
5. **Corrections remain separate:** user suggestions never overwrite official records automatically.
6. **Auditable change:** sensitive publication, verification, and correction decisions preserve actor, time, source, and rationale.
7. **Freshness without false certainty:** a last-verified date describes the last check, not a guarantee of current availability or emergency response.

## Source priority

Use the most direct, current evidence practical:

1. Official government website or official agency/office directory.
2. Official government or agency social-media page, with account authenticity checked.
3. Direct confirmation from the relevant public office through a documented, authorized communication.
4. Another authoritative secondary source, explicitly labeled as secondary and preferably corroborated.

For businesses/destinations/events/jobs, use an authorized owner/organizer/employer source plus reliable independent evidence appropriate to the claim. A listing website, search snippet, repost, map pin, personal account, or user comment alone is not automatic proof. Respect source terms, copyright, robots/access restrictions where applicable, and privacy rules; do not scrape personal contact details.

Record the exact page/document rather than only a homepage. Screenshots or archived copies may support internal evidence only when lawfully obtained and stored with access controls; they do not replace a durable source reference.

## Source register

For each future source, capture:

- Internal source ID, source type, publisher/office, title, and URL or precise description.
- Publication/effective date when available and the date accessed.
- Authenticity check and relevant excerpt/note limited to what is necessary.
- Reviewer, evidence restrictions, and any license/attribution requirement.
- Related record(s), fields supported, and superseding source when replaced.

Do not put private correspondence, personal phone numbers, credentials, or unrestricted documents into public notes. Restricted evidence should have its own retention and access rule.

## Review workflow

1. **Intake:** create a draft or correction with submitter/source information. Label community-submitted material and check for duplicates, conflicts, malware, and prohibited personal data.
2. **Normalize:** standardize category, geography, dates, URLs, and field formatting without changing meaning. Preserve original evidence separately.
3. **Verify:** compare each material field with the cited source. Check the publisher's authenticity, geographic assignment, date/context, and whether the contact is a public office channel.
4. **Independent review:** where staffing permits, use a second reviewer for Verified directory records, official advisories, sensitive locations, and high-risk corrections. If only one reviewer is available, record that limitation and require elevated review for high-risk publication.
5. **Decision:** an authorized, appropriately scoped admin approves, requests more evidence, marks needs updating, rejects, or archives. Sponsors and ordinary submitters cannot approve their own verification.
6. **Publish:** display source/provenance, status, last-verified date where relevant, sponsored label where applicable, and correction/report entry points. Do not publish uncertain emergency details merely to fill a screen.
7. **Audit and monitor:** record the decision and changes; watch corrections, broken sources, expiry, and upcoming review dates.

Verification is field-sensitive. Confirming an office name does not prove every number, schedule, or coordinate. If a material field cannot be supported, omit it or explicitly limit the record's status/visibility according to the module policy.

## Directory statuses

The bundled local client implements only:

- **Source checked:** the material fields shown were checked against the identified official public source on the displayed date. This is not an authorized government or admin certification.
- **Needs updating:** evidence is stale, conflicting, or a credible correction requires rechecking; show a warning and prioritize review.

The future production operating vocabulary remains **Unverified**, **Pending verification**, **Verified**, **Needs updating**, and **Inactive**. A future **Verified** label requires an authorized reviewer action, adequate evidence, source and last-verified date, and audit history. A bulk import value cannot itself grant Verified status. Local source checks must not be migrated automatically into that status.

## Other content labels and rules

- Official advisories and barangay announcements require the relevant authorized publisher and source, not just a directory-style Verified flag.
- Community posts remain user-generated even when moderators approve their visibility. Moderation is not government endorsement.
- Destination/business hours, prices, facilities, contacts, events, and application instructions require source and recheck dates appropriate to change frequency.
- Reviews express user opinion and require abuse/moderation controls; they are not verified official facts.
- Job verification must cover the employer/listing checks defined before Phase 6 and must not imply guaranteed employment.
- Sponsored status is independent of factual verification and must not improve moderation or official status.

## Review cadence and expiry

No fixed retention/reverification period has been legally or operationally approved. Before launch, assign cadence by risk and volatility:

- Safety/emergency information: verify before every initial publication and at a founder-approved frequent cadence; immediately recheck credible corrections or source changes. Never rely solely on scheduled review during an active incident.
- Contacts, operating hours, transport, events, and jobs: use explicit expiry/recheck dates where appropriate; hide or expire outdated events/jobs automatically once implemented.
- Stable geography and historical information: verify at intake and after authoritative boundary/name updates.
- Community content: moderate according to published rules rather than treating it as a durable verified directory.

The system should surface overdue records and avoid silently displaying stale cache as current. No real-time monitoring claim is permitted without an actual authorized operation.

## Corrections, disputes, and removals

1. Assign a correction ID and restrict private submitter details.
2. Preserve the current official record while evidence is reviewed.
3. Check target, conflicting sources, and possible urgent safety impact; mark Needs updating when warranted.
4. Record accepted/rejected fields, reason, reviewer, date, and resulting audit/history event.
5. Notify the submitter only through an approved channel without disclosing private evidence.
6. Provide escalation for authorized office/owner disputes, legal/privacy removal requests, and appeals. Do not promise a response deadline until staffing supports one.

Urgent unsafe content can be hidden while review continues; hiding is not proof that an allegation is true. Legal requests require designated review rather than automated public disclosure.

## Media, location, and sensitive records

Use properly licensed or permitted images with attribution and alt text. Strip unnecessary sensitive metadata and resize/compress derivatives without destroying required evidence. Confirm coordinates against a reliable source and map context; do not guess from an address. Avoid precise locations for vulnerable people/private residences.

Assistance, incident, missing-person, lost-and-found, minor-related, and sensitive correction evidence need a separate safeguarding/privacy assessment before collection. Public directory verification standards alone are insufficient.

## Pre-publication checklist

- Correct category and verified geographic assignment.
- Every material field supported; blanks remain blank where unknown.
- Source identity/authenticity, URL/description, access date, and reviewer recorded.
- Status and last-verified date truthful; no automatic Verified import.
- Official/community/sponsored labels distinct.
- No private contact, credential, invented detail, unlicensed media, or unnecessary sensitive data.
- Duplicate/conflict check and audit/correction path present.
- Offline/cache labels can preserve freshness and status.

One hundred thirty-eight bundled Directory records, 16 transport options, and 48 Explore places have undergone the documented local source check and automated integrity validation recorded in the changelog. The 17-area/473-barangay geography has separate PSGC import and data-integrity assertions, and the development seed has hosted count/parentage checks. None of the public Directory/transport/place content has completed authorized production verification, independent review, operational audit logging, or an operating freshness/monitoring process. Local suggestion drafts remain on the device unless an invited signed-in user intentionally submits them; a submission is pending review and never overwrites bundled records directly.
