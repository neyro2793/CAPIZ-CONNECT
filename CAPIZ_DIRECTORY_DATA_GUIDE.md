# CAPIZ DIRECTORY Data Guide

## Status and purpose

CAPIZ DIRECTORY is now a working local/offline directory of public offices and essential services, with 138 bundled source-checked records, 17-area/473-barangay discovery, 16 Transport Guide route options, search, area/category/favorites filters, live filter-aware category counts, details, favorites, sharing, intentional contact/map handoffs, and unified suggestion drafts. It is not a live government directory or production Phase 3 service. Bundled records work without a backend; approved development published records may overlay them after an explicit feed refresh, without a remote offline-cache or freshness claim. Invited signed-in users can transmit suggestions and a backend-authorized global super admin can review/publish/reject full records in development. No CSV importer, hosted OTP/admin UI result, production reviewer operation, or anonymous remote submission exists.

The records below were checked on 2026-12-10. **Source checked** means the listed public fields were found on an identified official website or official organization page; it does not mean LGU certification, guaranteed availability, or independent administrative approval. Never add a real-looking example number or guess missing data. Omit unknown optional fields and keep unverified material out of views that would make it appear officially confirmed. Follow `DATA_VERIFICATION_GUIDE.md` for evidence and reviewer decisions.

## Bundled local-test source register

| Record | Reviewed official evidence | Field boundary / caveat |
|---|---|---|
| `capiz-provincial-government` | [Capiz Provincial Government Communications Group](https://www.facebook.com/capizprovincialgovernmentcommsgroup/) | Capitol/Taft Street/Barangay III address supported; no unconfirmed phone or email imported |
| `capiz-pdrrmo` | [Pdrrmo Capiz](https://www.facebook.com/CapizPDRRMO/) | Province-wide EMS/rescue description and two hotlines; mobile overlaps with CERT and is not claimed as exclusive |
| `capiz-cert` | [Provincial emergency hotline post](https://www.facebook.com/capizprovincialgovernmentcommsgroup/posts/137583092364467/) | Two CERT numbers; second also appears on the PDRRMO page |
| `roxas-city-government` | [Official contact page](https://roxascity.gov.ph/contact/) | Public office phones, two published general email locations, and office address only |
| `roxas-city-cert` | [Official city website](https://roxascity.gov.ph/) | Three public CERT numbers; no address inferred from another record |
| `roxas-city-fire-station` | [BFP R6 Roxas City FS](https://www.facebook.com/p/BFP-R6-Roxas-City-FS-100089346715532/) | Three station-specific numbers; nationwide 911 not relabeled as a station line |
| `capiz-police-provincial-office` | [PNP Capiz Police Provincial Office](https://www.facebook.com/CAPIZPULIS/) | Public page phone and Roxas City locality; street address/email omitted |
| `coast-guard-station-capiz` | [Coast Guard Station Capiz](https://www.facebook.com/p/Coast-Guard-Station-Capiz-61572104860360/) | Public station phone, agency email, and Culasi Port address |
| `roxas-memorial-provincial-hospital` | [PhilHealth Accredited Hospitals and Infirmaries CY 2026](https://www.philhealth.gov.ph/partners/providers/facilities/accredited/HOSP_093026.pdf) | Two published landlines, PhilHealth-listed email, Level 2/147-bed details, and accreditation through December 31, 2027; accreditation does not establish 24/7 availability |
| `capelco-roxas-area-office` | [CAPELCO contact page](https://capelco.com/official/contact-us/) | Public Roxas office channels; dialer uses the 620 4930 trunkline without appending `loc. 1001` |
| `metro-roxas-water-district` | [MRWD contact page](https://metroroxaswd.gov.ph/contact-us-2/) | Voice trunkline and Smart number only; fax and obfuscated/unreadable email omitted |
| `cuartero-municipal-government` | [Capiz PTCAO Lagaw Capiz E-Guide — Cuartero](https://capturecapiz.github.io/capturecapiz/t-cuartero.html) | Municipal office channels; DTI CMCI profile also reviewed for the hall address |
| `dao-municipal-government` | [Capiz PTCAO Lagaw Capiz E-Guide — Dao](https://capturecapiz.github.io/capturecapiz/t-dao.html) | Municipal office channels; DTI CMCI profile also reviewed for the hall address |
| `dumalag-municipal-government` | [Capiz PTCAO Lagaw Capiz E-Guide — Dumalag](https://capturecapiz.github.io/capturecapiz/t-dumalag.html) | Municipal office channels; DTI CMCI profile also reviewed for the hall address |
| `dumarao-municipal-government` | [Capiz PTCAO Lagaw Capiz E-Guide — Dumarao](https://capturecapiz.github.io/capturecapiz/t-dumarao.html) | Municipal channels and official portal; DTI CMCI profile also reviewed for the address |
| `ivisan-municipal-government` | [DTI CMCI — Ivisan](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Ivisan) | Public LGU office address, phone, email, website, and social channel only |
| `jamindan-municipal-government` | [DTI CMCI — Jamindan](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Jamindan) | Municipal hall/office channels as published; no unsupported website added |
| `ma-ayon-municipal-government` | [DTI CMCI — Ma-Ayon](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Ma-Ayon) | Address and LGU email only; reviewed profile listed phone/website unavailable |
| `mambusao-municipal-government` | [DTI CMCI — Mambusao](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Mambusao) | Public municipal address, phone, and email |
| `panay-municipal-government` | [DTI CMCI — Panay](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Panay&year=2022) | Public municipal channels; non-loading municipal domain is not listed as working |
| `panitan-municipal-government` | [DTI CMCI — Panitan](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Panitan) | Public municipal address, phone, email, and official social channel |
| `pilar-municipal-government` | [Municipality of Pilar contact page](https://pilar-capiz.gov.ph/contact-us/) | Municipal phone/mobile and official web/social channels; personally named email omitted |
| `pontevedra-municipal-government` | [DTI CMCI — Pontevedra](https://cmci.dti.gov.ph/lgu-profile.php?lgu=Pontevedra%20(CZ)) | Public municipal address/phone; linked social page is specifically the tourism channel |
| `tapaz-municipal-government` | [Municipality of Tapaz contact page](https://tapaz.gov.ph/contact) | Public mayor's-office phone/email and official website/social channel |

### Expanded category register — 2026-12-10

The current category totals are **48 Hospitals & Medical, 16 Fire, 18 Police, 19 Emergency & Disaster, 16 Government, 11 Utilities, 8 Transportation, and 2 Other Public Services**. Individual records in `official_directory_data.dart` retain their exact source URL, field notes, and check date.

| Record group | Reviewed evidence | Field boundary / caveat |
|---|---|---|
| 9 additional hospitals and 18 primary-care facilities | PhilHealth CY 2026 [Hospitals/Infirmaries](https://www.philhealth.gov.ph/partners/providers/facilities/accredited/HOSP_093026.pdf) and [YAKAP Clinics](https://www.philhealth.gov.ph/partners/providers/facilities/accredited/YAKAP.pdf), plus official facility pages where individually cited | Includes private hospitals and Dao health services; every LGU has medical coverage. Accreditation is not proof of current hours, 24/7 operation, or service availability |
| 7 dialysis and 4 animal-bite providers | PhilHealth CY 2026 [Freestanding Dialysis Clinics](https://www.philhealth.gov.ph/partners/providers/facilities/accredited/FDC_093026.pdf) and [Animal Bite Package Providers](https://www.philhealth.gov.ph/partners/providers/facilities/accredited/ABPP_093026.pdf) | Published accreditation/service fields only; vaccine availability, stock, hours, and emergency suitability are not inferred |
| 9 selected GAMOT providers | [PhilHealth Accredited GAMOT Package Providers CY 2026](https://www.philhealth.gov.ph/partners/providers/facilities/accredited/GAMOT.pdf) | Accreditation does not prove activated pharmacy status, current stock, or opening hours |
| 17 municipal/city police stations | [Capiz PPO — LIGTAS SUMVAC 2025 station hotlines](https://www.facebook.com/CAPIZPULIS/posts/need-help-call-us-anytimehere-are-the-hotline-numbers-of-police-stations-under-t/1000848722149401/) and the cited Roxas City station page | Public office hotlines only; no station street addresses or personal numbers were added. The unusually short Roxas landline remains omitted |
| 16 municipal emergency services | [Capiz Provincial Government — municipal emergency hotlines](https://www.facebook.com/capizprovincialgovernmentcommsgroup/posts/137583092364467/) | All are marked **Needs updating** because the source dates from October 28, 2022; no 24/7 claim is made |
| 15 additional fire stations | Individual official BFP station pages/posts cited on each record | No verified Sigma fire hotline was found. Bare landlines remain bare; conflicting area codes are not inferred |
| 5 additional CAPELCO offices and 4 water districts | [CAPELCO official contact page](https://capelco.com/official/contact-us/) and each water district's official page | Public office channels only; no unsupported outage schedules, hours, or coverage guarantees |
| SWAD Capiz, DTI Capiz, DILG Capiz | [DSWD satellite offices](https://www.dswd.gov.ph/dswd-directory-satellite-offices/), [DTI Region 6 key officials](https://www.dti.gov.ph/dti-regions/dti-region-6/dti-key-officials), and [DILG Region 6 key officials](https://region6.dilg.gov.ph/key-officials/), plus official pages cited in the records | Province-serving public offices; unknown addresses, phones, programs, and hours remain omitted |
| Transportation Directory contacts | Official operator, port, airport, terminal, and cooperative sources cited on each of the 8 records | Roxas Airport is **Needs updating** because direct PDF retrieval was blocked; older terminal/stop evidence is explicitly dated and not represented as freshly confirmed operation |

### Transport Guide register

The 16 options in `lib/features/transport/data/transport_data.dart` cover four Starlite ferry routes, two Gezel Kelvin directions, two Modern UV Express directions, four jeepney options, two Ceres options, one historical Panay Green Jeep option, and one Philippine Airlines route. Sources include the operator's [Starlite Schedule and Rates 2026](https://starliteferries.com/schedule-and-rates-2025-roxas-city-routes/), official RCPUVTC fare advisory, official route-availability posts, and [Philippine Airlines' Roxas City–Manila page](https://flights.philippineairlines.com/en/flights-from-roxas-city-to-manila).

Known Starlite fares/schedules and the Modern UV Express fare advisory are reproduced with check dates and change notices. Conflicting Gezel Kelvin schedules, unrecovered jeepney/Ceres fares and timetables, and dynamic airline prices/times remain explicit unknowns. The September 2023 Green Jeep evidence is historical, not current-service proof. No route is represented as live tracking, guaranteed availability, or booking.

The local model's `municipality` value is displayed as a general **Area**. `Capiz` on province-serving records denotes service coverage, not a claim that Capiz is a municipality. Province-wide emergency records intentionally remain in each area's contact results. Missing or stale evidence is labeled or omitted rather than replaced with dummy information.

## Authoritative local geography

The bundled geographic register uses the [Philippine Statistics Authority PSGC](https://psa.gov.ph/classification/psgc) **3Q 2026** workbook, current as of 30 September 2026 and reviewed on 2026-12-10. It contains all 16 municipalities, Roxas City, and 473 unique barangays with ten-digit PSGC codes stored as strings to preserve leading zeroes. Official spellings such as `Ma-Ayon` and `Sapi-An` are retained; Roxas City uses `City of Roxas` as its official name.

`tool/import_psgc.py` regenerates `lib/features/geography/data/capiz_areas_data.dart` from the reviewed workbook and asserts every LGU/barangay count, unique code, and parent assignment. Its optional SQL output generated `supabase/migrations/20261210000003_phase2_geography_seed.sql` from workbook SHA-256 `8aad47f84e4f6317dc4222b9fe35d36b5d71f2b74ad8f0c7622289c131dc9a59`. The development database seed was applied and verified with 1 province, 17 LGUs, 473 barangays, and zero orphan relationships. `test/features/geography/capiz_areas_data_test.dart` independently checks the local invariants. PSA attribution/change-notice obligations and source terms still apply to future imports.

## Explore source register

The 35 entries in `lib/features/explore/data/explore_places_data.dart` retain individual source titles, exact URLs, and check dates. Sources are grouped below for review; an area's presence does not imply that hours, prices, access, safety, or availability are current.

| Area / records | Reviewed evidence |
|---|---|
| Cuartero ecology park; Panay church/bell | [Department of Tourism — Capiz destinations](https://www.tourism.gov.ph/destination/western-visayas/capiz/) |
| Dao parish; Dumalag parish | Capiz PTCAO Lagaw Capiz E-Guide and the official provincial tourism page linked in each record |
| Dumalag Suhot Cave | [Department of Tourism Region VI official post](https://www.facebook.com/DOTR6WesternVisayas/posts/921502720006087/) |
| Four Dumarao places | [Municipality of Dumarao — Tourism](https://dumarao.gov.ph/tourism/) |
| Ivisan Patio Beach | [UP Visayas Cultural Mapping Project](https://cmpg.upv.edu.ph/heritage/patio-beach/) |
| Jamindan Pangabit-kabiton Falls; Ma-Ayon Egang Cave | Official Capiz Tourism and Cultural Affairs posts linked in each record |
| Four Mambusao places | [Capiz Tourism and Cultural Affairs — Discover Mambusao](https://www.facebook.com/CapizTourismAndCulturalAffairs/posts/2442162219212640/) |
| Panitan Chandy's Integrated Farm | [DTI Region VI official feature](https://www.facebook.com/DTI.RegionVI/videos/4491219337812889/) |
| Three Pilar heritage places | [Municipality of Pilar — Culture and Heritage](https://pilar-capiz.gov.ph/culture-heritage/) |
| Pontevedra Garrison Cave and Z's Point Eco Park | Official municipal/provincial tourism posts linked in each record |
| President Roxas Liktinon Falls | [Department of Tourism — Liktinon Falls](https://www.tourism.gov.ph/explore/liktinon-falls/) |
| President Roxas Old Missile Bell; two Sigma places | UP Visayas Cultural Mapping Project pages linked in each record |
| Four Roxas City heritage places | [Roxas City Government — Heritage Walk](https://roxascity.gov.ph/the-heritage-walk-roxas-citys-9-cultural-gems/) |
| Four Tapaz places | [Municipality of Tapaz — Attractions](https://tapaz.gov.ph/tourism?section=attractions) |

Sapi-An has no bundled place because the available snippet-only evidence was insufficient. No attraction was invented to fill the empty state. This is a local discovery dataset, not the production Phase 5 tourism service; no hosted synchronization, licensed image library, maps integration, business claims, or current visitor-information operation exists.

The module resource register is maintained directly in `lib/features/modules/data/module_resources_data.dart`. It links to official emergency, tourism, public-information, careers, and service-charter pages without copying changing posts or representing old job notices as open vacancies.

## Proposed files and encoding

Use UTF-8 CSV with one header row, comma delimiters, and standard double-quote escaping for commas, quotes, and line breaks. Keep a read-only original and work on a reviewed copy. Do not use spreadsheet formulas as data.

For normalized imports, use three related files. The headers below are templates only, not data files and not an implemented import interface.

`directory_sources.csv`:

```csv
source_key,source_type,title,url,description,published_on,accessed_on,evidence_notes
```

`directory_contacts.csv`:

```csv
import_key,name,agency,category_slug,subcategory_slug,municipality_name,barangay_name,public_office_title,street_address,latitude,longitude,operating_hours,website_url,social_url,service_notes,source_key,last_verified_on,requested_verification_status
```

`directory_contact_channels.csv`:

```csv
import_key,channel_type,label,value,source_key
```

`import_key` and `source_key` are internal batch-stable identifiers chosen by the data steward, not official government codes. They link rows during review; the future database generates its own IDs. A later import specification may support JSON with equivalent fields, but no parser exists now.

## Field rules

### Sources

| Field | Rule |
|---|---|
| `source_key` | Required, unique within the source file/batch, safe text identifier |
| `source_type` | Required reviewed type such as official website, official social page, direct office confirmation, or authoritative secondary source |
| `title` | Required human-readable source title; no invented office/document title |
| `url` | Official/source URL when available; use a valid approved web scheme and review redirects/authenticity |
| `description` | Required when no URL; identify the actual evidence without private credentials or unnecessary personal details |
| `published_on` | Optional ISO `YYYY-MM-DD`; blank if unknown |
| `accessed_on` | Required ISO `YYYY-MM-DD`, not a future date |
| `evidence_notes` | Brief field-relevant review note; restricted private correspondence belongs in controlled evidence storage, not public notes |

A source supporting only the office name does not verify all other fields. If field-level evidence becomes complex, extend the design with contact-source links rather than citing an unrelated source for the whole record.

### Contacts

| Field | Rule |
|---|---|
| `import_key` | Required, unique per contact in the batch; stable across reviewed corrections to that batch |
| `name` | Required officially supported office/establishment/service name |
| `agency` | Optional department/agency; blank if not supported |
| `category_slug` | Required approved category from the list below |
| `subcategory_slug` | Optional approved child category; create only through reviewed taxonomy changes |
| `municipality_name` | Required matched to the reviewed geographic register, not free-form duplication |
| `barangay_name` | Optional; must belong to the selected municipality and be source-backed |
| `public_office_title` | Optional public office title/contact role only when officially published and appropriate; avoid private persons' details |
| `street_address` | Optional complete **public office/service** address, never a private residence exposed as a service address |
| `latitude`, `longitude` | Optional decimal pair; both or neither, valid world ranges, checked for actual office location; never estimated merely to populate a map |
| `operating_hours` | Optional source-backed human-readable hours initially; structured schedules can be added later without losing exceptions/time-zone context |
| `website_url`, `social_url` | Optional authentic official public pages; validate schemes and ownership |
| `service_notes` | Optional concise public instructions; no private notes, credentials, or unsupported claims |
| `source_key` | Required link to the current review source; additional sources may be linked in the future model |
| `last_verified_on` | ISO date or blank; must reflect an actual authorized check and is required before final Verified status |
| `requested_verification_status` | Intake state only; imports default to Pending verification and cannot grant Verified authority |

Created/updated timestamps, creator/updater IDs, final verifier, verification history, and archive state should be generated by the future privileged system. Do not accept spoofed audit metadata from a general CSV upload.

### Public channels

| Field | Rule |
|---|---|
| `import_key` | Required existing contact key; many channel rows may point to one contact |
| `channel_type` | Required approved type: `landline`, `mobile`, `email`, or a deliberately reviewed additional public channel |
| `label` | Optional public label such as an office unit, only when source-backed |
| `value` | Required exact published public channel, preserved as text; never a made-up placeholder or private personal contact |
| `source_key` | Required evidence for this channel when it differs from or supplements the contact source |

Validate malformed values and duplicates, but do not force every landline/mobile into one assumed national format. Preserve meaningful leading zeros, extensions, and a legitimate leading `+`. Do not silently strip punctuation until a display/canonical-field design has been reviewed. Keep display and normalized dial values separate if later needed, and test the intentional dialer handoff without placing a call.

To reduce spreadsheet formula injection, treat imported cells as text and flag unexpected formula prefixes after leading whitespace. On spreadsheet export, safely escape dangerous text while preserving legitimate phone values; do not execute formulas from uploaded CSV.

## Initial category vocabulary

These are proposed top-level slugs requiring taxonomy review, not populated categories:

| `category_slug` | Intended scope |
|---|---|
| `hospitals-medical` | Hospitals, public health units/centers, clinics/diagnostics, appropriate pharmacies, officially listed medical transport |
| `fire-bfp` | Official provincial/city/municipal fire offices, stations, and listed sub-stations |
| `police-pnp` | Official provincial/city/municipal police offices and listed units |
| `emergency-disaster` | PDRRMO/CDRRMO/MDRRMO or equivalents, rescue, evacuation centers, Coast Guard and designated response offices where applicable |
| `government` | Provincial/city/municipal/barangay offices and relevant national agencies/public information/social welfare/tourism offices |
| `utilities` | Public electricity, water, telecommunications assistance, and other utility service channels |
| `transportation` | Airport, port, terminal, transport, and relevant Coast Guard public assistance |
| `other-public-services` | Consumer, environmental/waste management, public assistance, and relevant help desks |

Do not create overlapping local aliases without mapping them to a reviewed category. Evacuation-center status and emergency availability require especially careful, current verification.

## Geographic intake

The local app now uses the authoritative PSGC-derived register described above rather than the unverified planning list in `promt.md`. Future imports must preserve the official names, types, codes, and parentage; code prefixes and the local SQL composite foreign keys help prevent orphaned or incorrectly paired barangays.

When the PSGC changes, review the new official workbook, source terms, additions/subtractions/renames, and effective date before regenerating. Never silently accept spelling variants as new municipalities or convert codes to numeric types that lose leading zeroes. The development migration and seed are applied; operational update cadence, production migration history, and controlled Directory-content imports remain future work.

## Verification status behavior

The local client displays **Source checked** or **Needs updating** only. Source checked records retain their evidence URL and check date, but have no reviewer identity, remote audit event, second-person approval, or official endorsement.

The future production statuses remain **Unverified**, **Pending verification**, **Verified**, **Needs updating**, and **Inactive**.

- New staged rows should enter Pending verification or Unverified according to the evidence state.
- `requested_verification_status=Verified` does not make a row Verified. An authorized directory admin must review evidence and perform an audited verification action.
- A user suggestion becomes a separate pending review item, never an automatic official update. Local drafts are not transmitted; invited signed-in users can intentionally submit them to the development review inbox.
- Needs updating warns that rechecking is required; Inactive removes the record from ordinary active search while preserving approved history.
- Public views show the source and last-verified/source-checked date where available and avoid presenting unverified channels as confirmed.

## Controlled import process — future

1. **Authorize:** a directory-data steward identifies the batch purpose, reviewer, source terms, and target staging environment. No production personal data or private contacts are used for testing.
2. **Preflight:** check UTF-8/headers, required fields, key uniqueness/references, category/geography mappings, dates, URLs, channel types, coordinate pairs/ranges, and prohibited formulas/content.
3. **Duplicate review:** compare normalized name, agency, geography, address, and channels; flag rather than blindly merge. Preserve all evidence while resolving conflicts.
4. **Dry run:** load into isolated staging with no public visibility and produce accepted/rejected row counts plus field-level errors. No dry-run tool currently exists.
5. **Human verification:** reviewers inspect evidence and each material field, resolve duplicates, and record decisions. The importer cannot mark itself or a submitter as an authorized verifier.
6. **Transactional apply:** a privileged backend imports the approved batch with server-side permission checks, validation, migration-compatible schema, timestamps, and an audit batch ID. Avoid direct production spreadsheet pasting.
7. **Post-import checks:** verify counts, relationships, public/private field boundaries, status labels, search/filter indexes, source links, and sample user journeys using reviewed records.
8. **Publish and retain evidence:** only approved rows become publishable. Store the batch manifest, original/checksummed files as policy permits, reviewer/decision records, and rollback/forward-correction procedure under restricted retention rules.

If apply fails, roll back the transaction or disable the affected batch before public exposure. Do not delete evidence or rerun blindly and create duplicates. A later export should use documented UTF-8 CSV/JSON mappings with formula-safe spreadsheet handling and exclusion of private review/submitter data.

## Corrections and ongoing updates

A correction should identify the contact, affected field(s), details, optional submitter source, and submission date. Keep submitter identity/contact restricted. Authorized review may accept part of a correction, request evidence, mark Needs updating, or reject it with a reason; every decision and subsequent official change needs history/audit records.

Recheck broken sources, credible complaints, stale hours/contacts, and safety-critical records according to the approved risk cadence. When an office changes, preserve previous verification history rather than rewriting the old evidence. Deactivation and privacy/legal removals follow reviewed retention rules.

## Implemented local behavior and remaining production work

Users can search public records by name, agency, geography, address, notes, phone, or email; filter by area/category/favorites; inspect filter-aware category counts and source/status/check dates; save and share records; and create, delete, intentionally share, or—when invited and signed in—submit unified suggestions. Phone taps open the dialer with user intent and never automatically call. Email, official links, directions, and sharing use explicit external handoffs. The 138 bundled records and 16 transport options work without a backend and show their source-check dates; valid approved development overlays may appear after feed refresh. No live freshness guarantee is made.

`test/features/directory/official_directory_data_test.dart` checks that the production dataset is nonempty, IDs are unique, required text is present, dates parse, sources use HTTPS, each record has a usable public channel or official link, every category is populated, all 17 LGUs have medical coverage, and area IDs/municipality names match the authoritative geography. `test/features/transport/transport_screen_test.dart` also checks production route uniqueness, HTTPS sources, valid area references, and nonempty values. These tests do not replace human evidence review.

No CSV import, local-data account synchronization, automated source monitoring, production Directory review operation, or anonymous remote submission has been implemented. Four development migrations cover role/audit/geography and suggestion/publication workflows and passed 85 pgTAP assertions. The development client can refresh approved published Directory overlays and exposes a backend-authorized super-admin review screen, but no hosted OTP sign-in or real invited-user/admin UI workflow has been observed. Local drafts remain on the current browser/device unless intentionally submitted/shared, including after account sign-in/sign-out; source checking and development publication are not production Verified status.
