# API Documentation

> **No content API is implemented or deployed.** There is no content base URL, backend function, endpoint, or live content API example. The Flutter client contains optional Supabase invited/existing-account email OTP integration, and the authorized development project is configured through git-ignored public client settings, but no hosted OTP sign-in flow has been tested. Development identity/role/audit/geography tables and passing pgTAP checks are not the proposed content endpoints below. This document defines proposed contracts for Phase 2 and later. Routes may map to controlled REST endpoints, PostgreSQL/PostgREST resources, or trusted server functions after the backend decision; the transport must not bypass authorization.

## Conventions for the future API

- Version public contracts under `/v1`; use HTTPS outside local development.
- Use JSON UTF-8 request/response bodies and ISO 8601 UTC timestamps. IDs are opaque strings/UUIDs, not user-editable authority claims.
- Use cursor pagination for long lists: `limit`, `cursor`, and a response `next_cursor`. Apply a documented server-side maximum limit.
- Return stable machine-readable error codes, safe human-readable messages, and a request/correlation ID. Do not return stack traces, secrets, private records, or SQL details.
- Validate content type, body size, fields, geographic references, URLs, and state transitions server-side. Rate-limit public writes and login/recovery flows.
- Log sensitive administrative actions and verification changes. Submission retries should use an idempotency key where duplicate records would cause harm.

### Authentication and authorization (planned)

- Anonymous users may read only records deliberately exposed as public.
- Authenticated requests use a short-lived bearer token issued by the selected auth provider; the backend verifies signature, validity, account state, and permissions.
- Administrative requests require server-checked permission and geographic/domain scope. Hiding a button, passing `role=admin`, or owning a record is insufficient.
- A browser/mobile-safe public project key, if used by the selected provider, is not an administrative credential. Service-role keys and database passwords must never ship in Flutter.
- Examples below are illustrative content API contracts and must not be sent as if those endpoints exist. The development identity/geography/auth foundation does not implement these routes.

## Proposed public read contracts

| Method and route | Future purpose | Access and key query inputs |
|---|---|---|
| `GET /v1/geography/municipalities` | List publishable areas | Public; optional province and cursor |
| `GET /v1/geography/municipalities/{id}/barangays` | List barangays in an area | Public; cursor |
| `GET /v1/directory/categories` | List active directory categories | Public |
| `GET /v1/directory/contacts` | Search/filter directory records | Public; `q`, `municipality_id`, `barangay_id`, `category_id`, `verification_status`, `limit`, `cursor` |
| `GET /v1/directory/contacts/{id}` | View one publishable contact and channels | Public; includes source, last-verified date, and labels |
| `GET /v1/advisories` | Read published advisories | Public in Phase 4+; area and cursor filters |
| `GET /v1/destinations` | Discover published destinations | Public in Phase 5+; area/category/search filters |
| `GET /v1/events` | Read published events | Public in the relevant later phase; area/date filters |

Unverified records must not be silently converted into apparently official results. Inactive/archived records should not appear in ordinary public searches. Cached responses require explicit freshness/update metadata where offline use is supported.

Example search shape (not a live URL):

```http
GET /v1/directory/contacts?q=office&municipality_id=AREA_ID&category_id=CATEGORY_ID&limit=20&cursor=CURSOR
Accept: application/json
```

A successful list should follow a consistent envelope:

```json
{
  "data": [],
  "page": { "next_cursor": null },
  "request_id": "example-request-id"
}
```

The empty array intentionally avoids presenting invented offices or contacts as real data.

## Proposed submissions

### Submit a directory correction — Phase 3+

`POST /v1/directory/corrections`

Anonymous versus authenticated submission is a later abuse/privacy decision. The backend must validate the target and never directly modify the official contact.

```json
{
  "contact_id": "EXISTING_CONTACT_ID",
  "field_summary": "Operating hours",
  "details": "The submitter believes the published hours are outdated.",
  "submitted_source_url": "https://example.invalid/submitter-source"
}
```

Illustrative accepted response:

```json
{
  "data": {
    "id": "NEW_CORRECTION_ID",
    "review_status": "pending_review"
  },
  "request_id": "example-request-id"
}
```

`example.invalid` is reserved for non-real examples. Acceptance means queued for review, not verified or published. Responses must not expose reviewer notes or another submitter's personal information.

Other later submissions should include owner-scoped `GET` status routes and abuse protection:

- Community posts/reports and media uploads, only with moderation safeguards.
- Business profile/claim and job submissions, without permission to publish official content.
- Assistance or incident reports, only after a separate safeguarding, access, retention, and emergency-disclaimer design is approved. The API must not imply dispatch or real-time monitoring.

## Proposed privileged contracts

| Method and route | Future purpose | Required control |
|---|---|---|
| `POST /v1/admin/directory/contacts` | Create a directory draft | Directory-admin permission |
| `PATCH /v1/admin/directory/contacts/{id}` | Edit permitted fields | Permission, scope, validation, audit |
| `POST /v1/admin/directory/contacts/{id}/verification` | Change status and record evidence | Authorized verifier, source, notes/date, history |
| `GET /v1/admin/directory/corrections` | Review correction queue | Directory-admin scope; no public exposure |
| `POST /v1/admin/directory/corrections/{id}/resolution` | Accept/dismiss with rationale | Audit; separate reviewed update to official record |
| `POST /v1/admin/directory/imports` | Stage a controlled import | Privileged import role, dry run, validation report |
| `POST /v1/admin/advisories` and publication action | Draft/publish official advisories | Emergency-information role and scoped approval |
| `POST /v1/admin/moderation/actions` | Moderate a permitted target | Appropriate moderator/admin scope and reason |
| `POST /v1/admin/users/{id}/role-assignments` | Invite/assign/revoke a role | Super-admin or explicitly delegated role manager; audit |

Verification and publication should be explicit commands rather than generic unrestricted table updates. Role assignment, imports, and official publication need trusted backend functions even if ordinary public reads use provider APIs.

## Errors and abuse responses

Example error shape:

```json
{
  "error": {
    "code": "FORBIDDEN",
    "message": "The current account cannot perform this action."
  },
  "request_id": "example-request-id"
}
```

Use appropriate HTTP semantics: malformed input `400`, unauthenticated `401`, authenticated but denied `403`, missing/inaccessible resource handling without unintended disclosure `404`, conflict or invalid state transition `409`, expired/invalid pagination or semantic input `422` where appropriate, rate limit `429`, and safe server failure `500`. Exact mappings should be standardized during implementation. Rate-limit responses may include a safe retry hint; do not reveal internal limits that facilitate abuse.

## Phase 2 contract tests (future)

At minimum, execute tests for token validation, anonymous read boundaries, owner versus non-owner access, wrong-scope admins, revoked roles, service-key isolation, invalid input, oversized payloads, upload restrictions, pagination stability, correction immutability, audit creation, and rate limiting. Also verify that dialer/email/directions are client handoffs, not API-triggered calls or messages.

No endpoint or contract test has been run, and no API behavior is available for integration yet.
