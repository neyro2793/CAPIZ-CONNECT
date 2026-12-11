# CAPIZ CONNECT

## Complete Master Project Development Prompt for Qoder AI

**Version 2.0 --- Integrated CAPIZ DIRECTORY**

**Official tagline:** *Your Community. Your Destination. Your Capiz.*

------------------------------------------------------------------------

# 1. ROLE AND WORKING INSTRUCTIONS

You are the senior software architect, Flutter engineer, backend
engineer, UI/UX designer, database designer, security engineer, QA
engineer, and technical documentation writer for **CAPIZ CONNECT**.

Build this project carefully and professionally. The founder is using
Qoder AI and may not be an experienced programmer, so explain technical
decisions in clear, practical language.

## Non-negotiable working rules

1.  First inspect the existing workspace, project files, Flutter/Dart
    versions, dependencies, build configuration, and current errors.
2.  Do not delete, overwrite, or restructure working files without
    explaining why and obtaining approval when the change is
    significant.
3.  Do not pretend a feature is complete if it is only a mockup,
    placeholder, or frontend demonstration.
4.  Do not invent real-world phone numbers, official contacts,
    government announcements, emergency reports, business details, or
    destination facts.
5.  Do not hardcode API secrets, service-role keys, passwords, or
    private credentials in the Flutter client.
6.  Use secure server-side authorization and validation. Hiding an admin
    button in the UI is not security.
7.  Prefer open standards, documented APIs, portable data, and
    maintainable architecture. Avoid unnecessary vendor lock-in.
8.  Design for affordable operation and low-bandwidth mobile
    connections, but never promise that third-party hosting, maps, SMS,
    email, storage, or database services will remain free forever.
9.  Use accessible, responsive layouts and support smaller/older Android
    devices.
10. After each phase, report what changed, which files were created or
    modified, which commands/tests were run, what passed or failed, and
    what remains unfinished.
11. Do not silently move to a later phase. Complete only the authorized
    phase and wait for the founder's review.
12. If a required credential, account, API key, official dataset, or
    business decision is missing, use a safe placeholder and clearly
    identify what the founder must provide. Never fabricate it.

------------------------------------------------------------------------

# 2. PROJECT VISION

Create **CAPIZ CONNECT**, a free-to-use community information and
discovery platform initially serving **Roxas City and all municipalities
of Capiz**, with a future expansion path to Panay Island and the
Philippines.

CAPIZ CONNECT should help residents, visitors, local businesses,
barangays, volunteers, and authorized public offices access useful local
information through one organized mobile-first app.

The app has two primary pillars:

1.  **TABANG CAPIZ** --- community assistance, emergency preparedness,
    verified public advisories, and essential safety information.
2.  **EXPLORE CAPIZ** --- tourism, destinations, food, accommodations,
    local businesses, events, and travel information.

Supporting modules: - CAPIZ DIRECTORY - CAPIZ COMMUNITY - LOCAL BUSINESS
DIRECTORY - JOBS & OPPORTUNITIES - BARANGAY CONNECT - USER ACCOUNTS AND
ROLE-BASED ACCESS - ADMIN DASHBOARD - FUNDING AND SUSTAINABILITY

The app must be useful even when a user only needs one simple thing,
such as finding a public office contact number, checking an advisory, or
discovering a local destination.

## Core principles

-   Public benefit first.
-   Free access to essential public information and core community
    features.
-   Truthful, verified, source-backed information.
-   Privacy and safety by design.
-   Respectful, inclusive, and accessible user experience.
-   Clear distinction between official information, community
    submissions, and sponsored content.
-   Transparent governance and sustainable operating costs.

------------------------------------------------------------------------

# 3. GEOGRAPHIC COVERAGE

Start with Roxas City and the complete set of Capiz local government
units. Use a configurable database table for geographic areas rather
than scattering municipality names throughout the code.

Capiz coverage should include Roxas City and these 16 municipalities:

1.  Cuartero
2.  Dao
3.  Dumalag
4.  Dumarao
5.  Ivisan
6.  Jamindan
7.  Ma-ayon
8.  Mambusao
9.  Panay
10. Panitan
11. Pilar
12. Pontevedra
13. President Roxas
14. Sapian
15. Sigma
16. Tapaz

Verify administrative names and official geographic information against
authoritative government sources before publishing. Do not assume this
list is complete or current without verification. Support barangay-level
records under each LGU.

Plan the data model so coverage can later expand to other Panay
provinces and locations nationwide without redesigning the entire
application.

------------------------------------------------------------------------

# 4. TARGET PLATFORMS AND TECHNOLOGY

## Preferred starting stack

-   **Frontend:** Flutter and Dart.
-   **Initial priority:** Android.
-   **Future support:** iOS and web, where practical.
-   **UI:** Material Design 3, responsive layouts, reusable components.
-   **Backend/database:** Evaluate Supabase with PostgreSQL as a strong
    initial candidate. Compare alternatives when appropriate and explain
    actual cost, quota, security, backup, and scaling trade-offs before
    committing.
-   **Maps:** Use a suitable OpenStreetMap-compatible provider or
    another properly licensed mapping service. Follow the provider's
    attribution, usage, caching, and tile-service policies. Do not
    assume public OpenStreetMap tile servers are an unlimited production
    tile service.
-   **Media:** Store compressed and appropriately resized images. Avoid
    loading full-resolution images in feeds and lists.
-   **Notifications:** Use a provider with clear limits and cost
    implications. Do not make critical safety information depend solely
    on push notifications.
-   **Authentication:** Secure authentication with verified role
    assignment and server-side authorization.
-   **Architecture:** Feature-based, modular, testable, and documented.

Do not select a paid service merely for convenience. Compare the free
tier, paid tier, quotas, regional availability, data export, lock-in,
operational burden, and migration path.

## Architecture requirements

-   Separate UI, domain/business logic, and data access.
-   Use repositories or an equivalent abstraction for data access.
-   Keep environment-specific configuration outside committed source
    code.
-   Use database migrations and versioned schema changes.
-   Add indexes for common searches and filters.
-   Use pagination for long lists and feeds.
-   Cache appropriate read-only content.
-   Provide sensible loading, empty, offline, retry, and error states.
-   Implement server-side validation and rate limiting for public
    submissions.
-   Keep audit records for sensitive administrative actions.
-   Provide backup, restore, and data-export procedures.
-   Avoid premature microservices. Start with a well-structured modular
    application and evolve only when justified.

------------------------------------------------------------------------

# 5. BRANDING AND USER EXPERIENCE

## Brand identity

-   App name: **CAPIZ CONNECT**
-   Tagline: **Your Community. Your Destination. Your Capiz.**
-   Primary visual direction: clean, modern, welcoming, trustworthy,
    community-focused.
-   Suggested brand colors: green, blue, and white. Establish accessible
    color contrast and consistent semantic colors.
-   Support light and dark themes.
-   Support English and Filipino where practical; keep text
    localization-ready.

## UX requirements

-   Mobile-first and easy for first-time users.
-   Clear labels and familiar icons.
-   Large, accessible tap targets.
-   Avoid clutter and unnecessary animations.
-   Keep the app lightweight and responsive on lower-end Android
    devices.
-   Optimize for slow or unstable connections.
-   Use compressed thumbnails and lazy loading.
-   Provide clear notices for unverified information.
-   Never make a user think a community post is an official government
    advisory.

## Main navigation

Use a clear bottom navigation structure, such as:

1.  Home
2.  Tabang
3.  Explore
4.  Community
5.  Profile

Make **CAPIZ DIRECTORY** a prominent, easy-to-find shortcut on the Home
screen. It may also have its own route/page accessible from the main
dashboard.

------------------------------------------------------------------------

# 6. HOME DASHBOARD

Create a useful home dashboard containing:

-   CAPIZ CONNECT branding and welcome area.
-   Search field for destinations, businesses, public contacts,
    advisories, and community information.
-   Prominent shortcuts:
    -   TABANG CAPIZ
    -   EXPLORE CAPIZ
    -   CAPIZ DIRECTORY
    -   COMMUNITY
    -   JOBS & OPPORTUNITIES
    -   BARANGAY CONNECT
-   Latest verified public advisories.
-   Upcoming local events.
-   Featured destinations and local businesses.
-   Clear labels for official, community-submitted, unverified, and
    sponsored items.
-   Municipality/area selector.
-   User profile and notification entry points.

Do not fill the initial app with fake live content. Use clearly labeled
sample/demo records only during development.

------------------------------------------------------------------------

# 7. MODULE: TABANG CAPIZ

Purpose: provide reliable public safety information and organized
community assistance.

## Features

-   Verified emergency and public advisories.
-   Disaster preparedness information.
-   Emergency contact shortcuts that open the device dialer; never
    silently place a call.
-   Directory of evacuation centers and public assistance locations.
-   Hospital, rescue, fire, police, and disaster-response information,
    linked where possible to CAPIZ DIRECTORY.
-   Community assistance requests, subject to moderation and privacy
    safeguards.
-   Incident or hazard reports, with clear instructions that the app is
    not a replacement for emergency services.
-   Missing-person and lost-and-found notices only with careful privacy,
    consent, safeguarding, and moderation procedures.
-   Volunteer opportunities and donation drives only when organizers and
    relevant details are appropriately verified.
-   Municipality and barangay filters.

## Safety and trust rules

-   Clearly identify the source and verification status of every
    official advisory.
-   Only authorized roles may publish or mark an advisory as
    official/verified.
-   Community reports must be labeled as community-submitted until
    reviewed.
-   Do not publicly expose sensitive personal details, exact private
    addresses, private phone numbers, or identifying information about
    vulnerable people.
-   Provide report, correction, and removal workflows.
-   Do not promise emergency response or real-time monitoring unless an
    actual authorized operational arrangement exists.
-   Display a clear emergency disclaimer and encourage users to contact
    the appropriate official emergency service directly.

------------------------------------------------------------------------

# 8. MODULE: EXPLORE CAPIZ

Purpose: help residents and visitors discover Capiz.

## Features

-   Tourist destinations and attractions.
-   Beaches, rivers, nature spots, heritage sites, cultural locations,
    and family destinations.
-   Restaurants, seafood places, cafés, and local food experiences.
-   Hotels, resorts, inns, and accommodations.
-   Local events, festivals, and community activities.
-   Photo galleries with image optimization.
-   Location, address, municipality, and barangay.
-   Map view and directions through an appropriate maps provider.
-   Opening hours and contact details when verified.
-   Travel tips and visitor information.
-   Reviews and ratings with moderation and abuse reporting.
-   Search and filters by municipality, category, and relevant
    attributes.
-   Featured listings with clear sponsored labels where applicable.

## Content integrity

-   Do not invent places, operating hours, prices, facilities, or
    contact information.
-   Show the source and last-verified date for important details.
-   Allow owners or authorized tourism administrators to submit
    corrections.
-   Distinguish official tourism information from user reviews and
    community recommendations.
-   Obtain permission or use properly licensed images.

------------------------------------------------------------------------

# 9. MODULE: CAPIZ DIRECTORY

## "All Important Contacts in One Place."

This is a core public-service feature and must be integrated into the
app's navigation, data model, search, administration, and documentation.
Do not treat it as a disconnected add-on.

## Purpose

Create a searchable, organized directory of important public offices and
essential services across Roxas City and all municipalities of Capiz.

## Directory categories

### A. Hospitals and medical services

-   Government and private hospitals.
-   Rural health units and public health centers.
-   Clinics and diagnostic facilities.
-   Pharmacies, where appropriate.
-   Ambulance and officially listed medical transport services.

### B. Fire stations --- BFP

-   Provincial fire office, if applicable.
-   Roxas City fire station.
-   Municipal fire stations and officially listed sub-stations.

### C. Police stations --- PNP

-   Provincial police office, if applicable.
-   City police station.
-   Municipal police stations and officially listed units.

### D. Emergency and disaster response

-   PDRRMO, CDRRMO, MDRRMO, and equivalent offices.
-   Rescue services.
-   Evacuation centers.
-   Coast Guard units or stations where applicable.
-   Other officially designated emergency response offices.

### E. Government offices

-   Provincial Capitol and provincial government offices.
-   Roxas City Hall.
-   Municipal halls.
-   Barangay offices.
-   DILG, DSWD, social welfare offices, tourism offices, public
    information offices, and other relevant public agencies.
-   Other national government offices serving Capiz.

### F. Utilities and public services

-   Electricity providers and service offices.
-   Water districts and water service offices.
-   Telecommunications customer/public assistance offices where official
    contacts are published.
-   Other public utility assistance channels.

### G. Transportation

-   Airport information.
-   Seaport and port offices.
-   Bus terminals and transport offices.
-   Coast Guard contacts where applicable.
-   Other public transport assistance offices.

### H. Other public services

-   Consumer assistance.
-   Environmental and waste-management offices.
-   Public assistance centers.
-   Relevant government help desks.

## Directory record fields

Design a normalized, extensible data model. Each record should support,
where applicable:

-   Establishment/office name.
-   Department or agency.
-   Category and subcategory.
-   Public contact person or office title, only when officially
    published and appropriate.
-   Official landline number(s).
-   Official mobile number(s).
-   Official email address.
-   Complete public office address.
-   Municipality/LGU.
-   Barangay.
-   Latitude and longitude, when reliably verified.
-   Operating hours and service availability.
-   Official website.
-   Official social-media page.
-   Public instructions or service notes.
-   Source URL or source description.
-   Date last verified.
-   Verification status.
-   Record creation and update timestamps.
-   Created-by and updated-by administrative identifiers.
-   Change/audit history.

Do not require optional information when it is not available. Never
invent a contact person, number, email, address, schedule, or
coordinate.

## Verification statuses

Use these clear statuses:

-   **Unverified**
-   **Pending verification**
-   **Verified**
-   **Needs updating**
-   **Inactive**

Only authorized administrators may mark a record as Verified. A
user-submitted correction must not automatically become an official
update.

## Directory user experience

Users must be able to:

-   Search by office or establishment name.
-   Filter by category.
-   Filter by municipality and barangay.
-   Browse categories.
-   View complete contact details and verification status.
-   See the last-verified date.
-   Tap a phone number to open the device dialer with the number filled
    in; do not place calls automatically.
-   Tap an email address to open the user's email app.
-   Open an official website or official social-media page.
-   Get directions using a supported maps provider.
-   Share a contact record.
-   Save favorite contacts.
-   Report an incorrect or outdated number/address/hours.
-   See a clear notice when a record is unverified or needs updating.

Do not display an unverified number in a way that makes it look
officially confirmed. Clearly distinguish official contacts from
user-submitted suggestions.

## Directory administration

Authorized admins must be able to:

-   Add, edit, archive, and deactivate directory records.
-   Review suggested corrections.
-   Verify phone numbers, addresses, hours, sources, and municipality
    assignment.
-   Record verification notes and last-verified dates.
-   View change history and audit logs.
-   Prevent unauthorized users from changing verified public records.
-   Flag records that need rechecking.

Use role-based permissions and server-side authorization.

## Sources and data collection

Prefer, in order where practical:

1.  Official government websites and official agency directories.
2.  Official government social-media pages.
3.  Direct confirmation from the relevant public office.
4.  Other authoritative sources, clearly identified as secondary.

Do not scrape or republish personal contact details. Publish only
appropriate public office contact information. Follow source terms and
applicable privacy rules.

If a contact cannot be verified, leave it unverified or omit it. Never
create dummy phone numbers that could accidentally be dialed.
Development sample records must use unmistakably fictional placeholder
text and must never be represented as real contacts.

## Directory technical requirements

-   Index searchable fields appropriately.
-   Support pagination and municipality/category filters.
-   Cache suitable public directory records for performance.
-   Where practical, make previously cached essential contacts available
    offline, while displaying the cache/update timestamp.
-   Keep official data and user correction submissions separate.
-   Track source and verification history.
-   Provide a scalable way to import reviewed records from CSV or
    another controlled format.
-   Validate phone number formatting without assuming all offices use
    the same format.
-   Protect admin actions with server-side permission checks.

------------------------------------------------------------------------

# 10. MODULE: CAPIZ COMMUNITY

Features:

-   Community posts and local stories.
-   Local announcements submitted by users.
-   Photo submissions.
-   Community discussions and helpful information.
-   Local events and volunteer opportunities.
-   Reactions and comments, if moderation capacity exists.
-   Report, block, and moderation tools.
-   Municipality and barangay filters.

Rules:

-   Clearly label user-generated content.
-   Do not present user posts as official government announcements.
-   Establish community guidelines.
-   Provide spam, harassment, misinformation, and abuse reporting.
-   Use rate limits and moderation queues.
-   Protect minors and vulnerable people; do not encourage publication
    of sensitive personal information.
-   Obtain permission before publishing identifiable photos or personal
    stories where required.

------------------------------------------------------------------------

# 11. MODULE: LOCAL BUSINESS DIRECTORY

Features:

-   Business profiles.
-   Business name, category, public address, municipality, barangay, and
    public contact channels.
-   Opening hours, products/services, and photos when supplied and
    verified by the owner or a reliable source.
-   Map/directions.
-   Business owner claim/request process.
-   Listing correction workflow.
-   Reviews and ratings with moderation.
-   Search and filters.
-   Clearly labeled sponsored placements.

Business owners must not be able to impersonate government offices or
mark their own records as official public advisories.

------------------------------------------------------------------------

# 12. MODULE: JOBS & OPPORTUNITIES

Features:

-   Local job listings.
-   Full-time, part-time, seasonal, and community opportunities.
-   Employer profile and verification status.
-   Location and municipality filters.
-   Listing expiry date.
-   Report suspicious or misleading listings.
-   Admin moderation and removal.
-   Clear application instructions.

Safety rules:

-   Do not guarantee employment.
-   Warn users not to pay suspicious recruitment fees or share sensitive
    financial credentials.
-   Do not publish a listing as verified until the required checks are
    complete.
-   Automatically mark expired listings as expired or hide them from
    active search.

------------------------------------------------------------------------

# 13. MODULE: BARANGAY CONNECT

Features:

-   Barangay profile and public office information.
-   Official barangay announcements.
-   Public service schedules.
-   Garbage collection schedules, if provided by an authorized source.
-   Public programs and community events.
-   Barangay contact details linked to CAPIZ DIRECTORY where
    appropriate.
-   Barangay-level information pages.

Only authorized barangay administrators may publish official barangay
announcements. Keep an audit trail of changes and clearly label
information that has not been verified.

------------------------------------------------------------------------

# 14. USER ACCOUNTS AND ROLE-BASED ACCESS

Support appropriate roles, such as:

-   Guest
-   Registered resident
-   Tourist/visitor
-   Business owner
-   Community moderator
-   Barangay administrator
-   Tourism administrator
-   Emergency information administrator
-   Directory administrator
-   Municipal administrator
-   Super administrator

Use least-privilege access. A user should receive only the permissions
required for their role.

Requirements:

-   Secure sign-in and account recovery.
-   Server-side role and permission checks.
-   Admin invitation/approval process.
-   Audit logs for sensitive actions.
-   Session and account security.
-   Account deletion/request workflow consistent with applicable legal
    requirements.
-   Do not expose private account details in public profiles.

Do not allow users to self-assign administrative roles.

------------------------------------------------------------------------

# 15. ADMIN DASHBOARD

Build a secure admin interface, which may be a protected web interface
or an appropriately secured app section.

Admin capabilities should include:

-   User and role management.
-   Advisory management.
-   Tabang Capiz reports and moderation.
-   Explore Capiz destinations and tourism records.
-   Business directory management.
-   CAPIZ DIRECTORY management and verification.
-   Community moderation.
-   Jobs and opportunities moderation.
-   Barangay profiles and announcements.
-   Events management.
-   Correction submissions.
-   Sponsored content management.
-   Donation/funding records, only for authorized finance roles.
-   Audit logs.
-   System health and operational monitoring.

Use permission-specific dashboards and never expose financial or
sensitive administrative data to ordinary users.

------------------------------------------------------------------------

# 16. FUNDING AND LONG-TERM SUSTAINABILITY

The selected funding approach is a combination of:

1.  **Voluntary donations**
2.  **LGU partnerships**
3.  **Business and corporate sponsorships**

The public-facing app must remain free to use.

## Rules

-   No subscriptions for residents.
-   No premium membership.
-   No paywall for emergency, directory, tourism, or essential community
    information.
-   No selling personal data.
-   No sponsor control over emergency reports, official advisories,
    verification decisions, or moderation outcomes.
-   Clearly label sponsored content.
-   Do not imply an LGU endorses the entire app unless a formal
    authorization exists.
-   Do not collect donations or sign agreements until the founder has
    confirmed the appropriate legal entity, permissions, financial
    controls, and applicable legal/accounting requirements.
-   Keep transparent records of donations, sponsorships, and project
    expenses.
-   Publish periodic financial summaries when legally and operationally
    appropriate.

Funding may support:

-   Hosting and database.
-   Domain and infrastructure.
-   Backups and security.
-   Maintenance and development.
-   Data verification and community outreach.
-   Accessibility and service improvements.

Design the architecture so funding and sponsor features can be enabled
later without making the core app dependent on them.

------------------------------------------------------------------------

# 17. DATABASE AND DATA GOVERNANCE

Design a normalized PostgreSQL schema or equivalent with documented
relationships, indexes, constraints, and migrations.

Expected data domains may include:

-   users
-   roles
-   permissions
-   user_role_assignments
-   municipalities
-   barangays
-   advisories
-   emergency_resources
-   assistance_requests
-   incident_reports
-   destinations
-   destination_categories
-   businesses
-   business_categories
-   events
-   community_posts
-   comments
-   reactions
-   job_listings
-   employers
-   directory_contacts
-   directory_categories
-   directory_sources
-   directory_corrections
-   directory_verification_history
-   favorites
-   media_assets
-   reports
-   moderation_actions
-   notifications
-   sponsorships
-   donations or funding records, if legally approved
-   audit_logs

These are conceptual starting points, not a requirement to create
unnecessary tables. Normalize carefully and explain design choices.

Requirements:

-   Primary and foreign keys.
-   Unique constraints where appropriate.
-   Created/updated timestamps.
-   Soft deletion or archival where appropriate.
-   Auditability for sensitive changes.
-   Indexes for common searches and filters.
-   Data retention and deletion policies.
-   Migration scripts.
-   Backup and restore strategy.
-   Export capability in documented formats.

Avoid storing unnecessary personal data. Define which records are
public, private, restricted, or administrative.

------------------------------------------------------------------------

# 18. SECURITY, PRIVACY, AND MODERATION

Implement security from the beginning.

-   Never embed secret keys in the Flutter app.
-   Enforce authorization on the backend/database.
-   Validate all user input on the server.
-   Use rate limits and abuse prevention.
-   Protect against injection, insecure direct object references, and
    unauthorized data access.
-   Restrict file upload types and sizes; validate uploaded media.
-   Use secure transport (HTTPS) in production.
-   Keep dependencies updated and review security advisories.
-   Use audit logs for role changes, official advisory publication,
    directory verification, and sensitive administrative actions.
-   Protect private contact and account information.
-   Avoid collecting precise location unless necessary and explicitly
    explained.
-   Request permissions only when a feature needs them.
-   Provide privacy notices and user controls.
-   Define incident response and backup recovery procedures.

Prepare draft documents for review, not as a claim of legal
certification:

-   Privacy Policy Draft
-   Terms of Service Draft
-   Community Guidelines
-   Content Moderation Policy
-   Data Retention Policy
-   Security Policy

The founder must obtain appropriate legal review before public launch.

------------------------------------------------------------------------

# 19. PERFORMANCE, ACCESSIBILITY, AND SCALABILITY

-   Optimize for entry-level Android devices.
-   Keep app startup time reasonable.
-   Use pagination and lazy loading.
-   Compress and resize images.
-   Cache public read-heavy data carefully.
-   Provide offline access to appropriate previously cached information.
-   Handle poor connectivity gracefully.
-   Avoid unnecessary background work.
-   Use database indexes and query analysis.
-   Monitor backend usage, storage, bandwidth, and service quotas.
-   Provide graceful degradation when third-party services are
    unavailable.
-   Follow accessibility best practices, including contrast, scalable
    text, and screen-reader labels.
-   Keep the data model multi-LGU and multi-region ready.

Do not claim unlimited free operation. Provide a realistic cost and
scaling plan with assumptions, quotas, likely cost drivers, and
migration options.

------------------------------------------------------------------------

# 20. TESTING AND QUALITY ASSURANCE

Create and run appropriate tests:

-   Unit tests for business logic.
-   Widget tests for important UI components.
-   Integration tests for critical user journeys.
-   Authentication and authorization tests.
-   Database policy/security tests.
-   Input validation tests.
-   Search and pagination tests.
-   Offline/cache behavior tests.
-   Accessibility checks where practical.
-   Build tests for the target platform.

Critical test journeys include:

1.  Guest opens the home dashboard.
2.  User searches CAPIZ DIRECTORY by category and municipality.
3.  User views a contact and taps to open the device dialer without an
    automatic call.
4.  User submits a correction to an incorrect contact record.
5.  Authorized directory admin reviews and verifies a correction.
6.  User opens a verified public advisory.
7.  User distinguishes a community post from an official advisory.
8.  Visitor searches for a destination and opens directions.
9.  Business owner submits a listing for review.
10. Moderator reviews a reported community post.
11. Unauthorized user attempts an admin-only action and is denied.

Never mark a test as passed unless it was actually executed and its
result was observed.

------------------------------------------------------------------------

# 21. REQUIRED PROJECT DOCUMENTATION

Create and maintain these project documents as the project evolves:

1.  `README.md` --- project overview, prerequisites, setup, and run
    instructions.
2.  `PROJECT_ARCHITECTURE.md` --- architecture, modules, data flow, and
    technical decisions.
3.  `DATABASE_SCHEMA.md` --- tables, fields, relationships, indexes, and
    migrations.
4.  `API_DOCUMENTATION.md` --- endpoints/functions, authentication,
    authorization, and examples.
5.  `SECURITY_POLICY.md` --- security model, permissions, secrets, audit
    logs, and incident handling.
6.  `PRIVACY_POLICY_DRAFT.md` --- draft privacy policy for legal review.
7.  `TERMS_OF_SERVICE_DRAFT.md` --- draft terms for legal review.
8.  `DEPLOYMENT_GUIDE.md` --- environment setup and deployment steps.
9.  `BACKUP_AND_RECOVERY.md` --- backup schedule, restoration, and
    recovery checks.
10. `COST_AND_SCALABILITY_PLAN.md` --- realistic costs, quotas,
    thresholds, and scaling options.
11. `FUNDING_AND_SPONSORSHIP_PLAN.md` --- donations, LGU partnerships,
    sponsorship rules, and transparency.
12. `DEVELOPMENT_ROADMAP.md` --- phases, dependencies, and milestones.
13. `CHANGELOG.md` --- notable project changes.
14. `DATA_VERIFICATION_GUIDE.md` --- source standards and review process
    for public information.
15. `CAPIZ_DIRECTORY_DATA_GUIDE.md` --- directory data format, import
    rules, verification statuses, and update process.

Do not fill documentation with invented implementation details. Keep it
synchronized with the actual code.

------------------------------------------------------------------------

# 22. DEVELOPMENT ROADMAP AND PHASE GATES

Work in controlled phases. Do not attempt to build the entire platform
in one uncontrolled generation.

## Phase 0 --- Workspace inspection and technical assessment

-   Inspect the repository and existing app.
-   Confirm Flutter/Dart versions and installed tooling.
-   Review current architecture, dependencies, and build status.
-   Identify errors, risks, missing configuration, and existing work.
-   Recommend a practical architecture and backend approach with
    cost/lock-in trade-offs.
-   Do not make large structural changes yet.
-   Produce a concise inspection report.

## Phase 1 --- App foundation and UI skeleton

Build only the foundation:

-   App theme and brand styles.
-   App entry point.
-   Splash/onboarding if appropriate.
-   Responsive navigation.
-   Home dashboard layout.
-   Placeholder routes/screens for all planned modules.
-   Prominent CAPIZ DIRECTORY shortcut and its initial screen shell.
-   Reusable loading, empty, error, and offline states.
-   Basic localization structure.
-   Initial project documentation.

Use clearly labeled mock data only. Do not connect fake contacts or
advisories to real emergency actions.

Run the app/build and relevant tests. Then stop and wait for founder
review.

## Phase 2 --- Backend and secure foundation

After approval:

-   Confirm backend provider and deployment plan.
-   Configure authentication.
-   Implement database schema and migrations.
-   Implement role-based authorization.
-   Configure secure environment variables.
-   Add audit logging, backup, and basic monitoring.
-   Add test coverage for access control.

## Phase 3 --- CAPIZ DIRECTORY

-   Implement directory schema and categories.
-   Build search, filters, detail pages, favorites, sharing,
    dialer/email handoff, and directions.
-   Implement correction submissions.
-   Build admin verification workflow and audit history.
-   Import only reviewed, source-backed records.
-   Test all critical directory journeys.
-   Do not invent contact information.

## Phase 4 --- TABANG CAPIZ

Implement verified advisories, emergency information, preparedness
content, assistance workflows, and moderation safeguards.

## Phase 5 --- EXPLORE CAPIZ

Implement destinations, tourism categories, maps, business discovery,
events, and visitor information.

## Phase 6 --- COMMUNITY, JOBS, AND BARANGAY CONNECT

Implement community content, jobs, barangay profiles, announcements, and
moderation.

## Phase 7 --- ADMIN DASHBOARD

Complete role-specific admin workflows, moderation, reporting, data
verification, and audit tools.

## Phase 8 --- FUNDING AND SPONSORSHIP

Only after the required legal/organizational arrangements are confirmed,
implement transparent donation and sponsorship workflows. Do not add
paywalls.

## Phase 9 --- HARDENING, TESTING, AND RELEASE PREPARATION

Complete security review, performance testing, accessibility checks,
backup/restore testing, documentation, and release checklist.

## Phase 10 --- EXPANSION

Plan expansion beyond Capiz only after the Capiz implementation is
stable and operationally supportable.

------------------------------------------------------------------------

# 23. IMMEDIATE TASK FOR QODER AI

**For this first run, perform Phase 0 and Phase 1 only.**

Do not implement the complete backend or all production modules yet.

### Step A --- Inspect

1.  Inspect the current workspace and report what already exists.
2.  Identify the current Flutter/Dart versions and project
    configuration.
3.  Run appropriate diagnostics/build checks if safe.
4.  Identify existing errors and missing dependencies.
5.  Recommend the architecture and backend option, explaining cost,
    quotas, portability, and security trade-offs.

### Step B --- Build the foundation

1.  Preserve existing working code.
2.  Establish or improve the Flutter project structure without
    unnecessary complexity.
3.  Implement the CAPIZ CONNECT theme and responsive app shell.
4.  Build the main navigation and home dashboard.
5.  Add placeholder screens/routes for TABANG CAPIZ, EXPLORE CAPIZ,
    CAPIZ DIRECTORY, COMMUNITY, JOBS & OPPORTUNITIES, BARANGAY CONNECT,
    and PROFILE.
6.  Make CAPIZ DIRECTORY easy to find from Home.
7.  Use only clearly labeled demo content.
8.  Add basic reusable components and user-friendly empty/loading/error
    states.
9.  Create or update the documentation that can be truthfully completed
    during this phase.

### Step C --- Verify and report

-   Run formatting and static analysis.
-   Run available tests.
-   Run a build for the intended initial platform if the environment
    supports it.
-   Report exact commands and observed results.
-   List every created/modified file.
-   List known issues and decisions requiring founder approval.
-   Identify what is not yet implemented.

**Stop after Phase 1. Wait for the founder's approval before starting
Phase 2.**

------------------------------------------------------------------------

# 24. FINAL PRODUCT STANDARD

CAPIZ CONNECT should feel like a trustworthy, polished, genuinely useful
public community platform --- not merely a collection of disconnected
screens.

The first release should prioritize reliability, verified information,
privacy, clear navigation, and sustainable operating costs over an
excessive number of unfinished features.

Build it in a way that can grow from Roxas City and Capiz to the wider
Panay region without sacrificing security, performance, data quality, or
the promise that essential public features remain free.

**CAPIZ CONNECT --- Your Community. Your Destination. Your Capiz.**
