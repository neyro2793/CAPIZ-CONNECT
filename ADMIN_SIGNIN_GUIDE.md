# CAPIZ CONNECT — Admin Sign-In, Invite, and Role Guide

**Applies to:** version 0.3.0-beta.1+3 (development project)  
**Last checked:** 2026-12-11  
**Audience:** the founder/operator (not end users)

This guide explains how to add your email in Supabase so the app's invited-account email OTP can be tested, and how to give that account the `super_admin` role used by the admin review screen.

> Sign-in and admin access are separate. An invited account can sign in without any role. The role only unlocks backend-authorized review/publish actions.

---

## 1. What you need

- Access to the Supabase dashboard for the **development** project already referenced by `env/supabase.local.json`.
- Access to the mailbox for the email you will invite. Use an address you control; do not use a fabricated address.
- The Flutter project at `D:\capizconnectapp`.
- The project's **Project URL** and **publishable key** (Settings → API). The publishable key is a public client key.
- Never use or copy the `service_role`/secret key, database password, SMTP password, or signing credentials into the app, `env/*.json`, a chat, or a screenshot.

---

## 2. Confirm the database is ready (one time)

The identity/role tables come from the reviewed migrations in `supabase/migrations/`. In the Supabase dashboard, open **SQL Editor** and run:

```sql
select table_schema, table_name
from information_schema.tables
where table_schema = 'public'
  and table_name in (
    'roles',
    'user_role_assignments',
    'content_suggestions',
    'published_content'
  )
order by table_name;
```

Expected: all four tables exist. If not, the migrations have not been applied to this project; apply them through your normal reviewed migration process before continuing. Do not hand-create partial tables just to make sign-in work.

---

## 3. Configure email delivery (one time)

Supabase Auth needs to be able to send the sign-in email.

1. Dashboard → **Authentication** → **Emails** (or **Auth Settings → Email**).
2. Confirm the **Magic Link** email template contains the one-time code placeholder `{{ .Token }}` if you want users to type a six-digit code. The app verifies a typed code, not a clicked link.
3. For a quick test, Supabase's built-in email service can work, but it has strict sending limits and may only deliver to project team addresses. For real invited users, configure your own SMTP provider under **Authentication → SMTP Settings**.
4. Check **Authentication → Rate Limits** so repeated test requests do not lock you out. Do not raise limits blindly; they are abuse protection.
5. Default OTP expiry is typically one hour. If you change it, test the new value.

Email delivery is an external dependency. A "code sent" message from the app does not prove the mailbox received it until you check the inbox.

---

## 4. Add or invite your email

### Option A — recommended for code sign-in: add a confirmed user

1. Dashboard → **Authentication** → **Users**.
2. Choose **Add user → Create new user**.
3. Enter the email address you control.
4. Enable **Auto Confirm User** so the address is confirmed without clicking a separate link.
5. Save.
6. In the app, request a code for that exact address. The client calls Supabase with `shouldCreateUser: false`, so an unlisted address intentionally fails.

### Option B — use the dashboard invite

1. Dashboard → **Authentication** → **Users** → **Invite user**.
2. Send the invite and complete the invite acceptance for that address.
3. Then open the app and request a code.

The invite link is not the app's sign-in code. Complete the invite first, or use Option A.

### Verify

The user row should show the email as confirmed. Record the email you used; you will need it in the role step and in testing.

---

## 5. Give the account `super_admin` (only for admin review)

The app's admin screen requires an active, global `super_admin` assignment. The database already enforces:

- `super_admin` cannot have a municipality or barangay scope.
- One active assignment per user/role/scope.
- Direct API writes are revoked; role changes are operator actions.
- A SQL-editor change has no signed-in `auth.uid()`, so the guard requires an operator change record.

Run this in **SQL Editor**, replacing the email with your invited address:

```sql
-- Identify this privileged operator change for the audit guard.
select set_config(
  'capiz_connect.operator_change_record',
  'admin bootstrap for <your-email> on 2026-12-11',
  false
);

-- Grant the global super_admin role to the existing confirmed user.
insert into public.user_role_assignments (user_id, role_code)
select u.id, 'super_admin'
from auth.users u
where lower(u.email) = lower('<your-email>')
  and not exists (
    select 1
    from public.user_role_assignments a
    where a.user_id = u.id
      and a.role_code = 'super_admin'
      and a.revoked_at is null
  );
```

Run the two statements together in the same SQL Editor execution so the operator change record applies. If the insert affects 0 rows, the email either does not exist in `auth.users` yet or already has an active `super_admin` row — verify with the query below.

Verify the active assignment:

```sql
select
  u.email,
  a.role_code,
  a.municipality_code,
  a.barangay_code,
  a.approved_at,
  a.revoked_at
from public.user_role_assignments a
join auth.users u on u.id = a.user_id
where a.role_code = 'super_admin'
order by a.approved_at desc;
```

You want exactly one row for your email with `revoked_at` empty (`null`).

### Revoking later

Roles are revoked, never deleted or edited in place:

```sql
select set_config(
  'capiz_connect.operator_change_record',
  'revoke super_admin for <your-email> on 2026-12-11',
  false
);

update public.user_role_assignments
set revoked_at = now()
where user_id = (select id from auth.users where lower(email) = lower('<your-email>'))
  and role_code = 'super_admin'
  and revoked_at is null;
```

These are privileged database operations. Do not expose them through the client app, and do not paste keys or personal data into public issues.

---

## 6. Build the app with Supabase configuration

Sign-in is compiled in only when the two public values are supplied at build time. Without them, the app deliberately shows "Sign-in is not available yet."

`env/supabase.local.json` must contain the **development** project values:

```json
{
  "SUPABASE_URL": "https://<project-ref>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_<public-client-key>"
}
```

Then build:

```bash
(cd "D:/capizconnectapp" && flutter build apk --release --dart-define-from-file=env/supabase.local.json)
```

Install the resulting APK and open the app. Do not test with an APK built without `--dart-define-from-file`; sign-in will be disabled by design.

---

## 7. Test sign-in and admin access

1. Open **Profile** and choose the account/sign-in action.
2. Enter the exact invited email.
3. Request the code.
4. Check the inbox and spam folder. The app accepts the six-digit code, not the invite link.
5. Enter the code. A successful session shows the signed-in email on Profile.
6. Open the admin review entry (it appears only for an authorized role, but hiding/showing UI is not the security boundary — the database checks the role again).
7. If the admin screen is visible but review actions fail, re-check the active role row and the Supabase logs.

Guest browsing, favorites, theme, language, and local suggestion drafts must keep working before and after sign-in. Signing out must not erase them.

---

## 8. Troubleshooting

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| "Sign-in is not available yet" | APK built without the two `--dart-define` values | Rebuild with `--dart-define-from-file=env/supabase.local.json`. |
| "This email is not on the invited list" (or the code cannot be requested) | Email not added/confirmed in this project | Add it as a confirmed user (Step 4) or complete the invite. Check for typos. |
| Test shows HTTP 422 / `otp_disabled` in Supabase logs | Same as above; the provider refuses to create unknown users | Add/invite the exact address. This is the intended invite-only behavior. |
| Test shows HTTP 429 | Email/auth rate limit | Wait for the reset window, avoid repeated taps, and review Authentication → Rate Limits. |
| No email arrives, but the app says the code was requested | SMTP not configured, built-in email limits, spam filtering, or provider delay | Check Authentication logs and the mailbox's spam folder; configure SMTP for reliable delivery. |
| Error mentions `CERTIFICATE_VERIFY_FAILED` / "certificate is not yet valid" | Device or emulator clock is wrong | Enable automatic date/time and restart the device/emulator. TLS must validate. |
| Code rejected | Expired or mistyped code | Request a new code and enter it promptly. |
| Signed in but admin entry is missing or reads denied | No active global `super_admin` row, or the session is stale | Verify the SQL in Step 5, sign out/in, and check the row has `revoked_at` null. |
| Admin screen is visible to a non-admin | UI visibility only | Treat this as a bug and check the database RLS/authorization path; never rely on hiding buttons. |

---

## 9. Security rules to keep

- Invite-only, no public registration. Keep `shouldCreateUser: false`.
- Never ship the `service_role`/secret key or database password in the app.
- The publishable key in the APK is public by design; protect privileged operations with server-side role checks and RLS, not with hidden buttons.
- Keep role changes as audited operator actions. Do not let a client assign roles.
- Use a real mailbox you control for testing; do not invent addresses or phone numbers.
- Sign-in is email OTP only in this version. Do not claim production-grade account security, email deliverability, or unlimited free email quotas.
- Successful hosted delivery/sign-in must be observed before calling it verified. The client request path and friendly error handling were tested; full delivery depends on your project and mailbox.

---

## 10. Google Maps, Places, and "live" data — current limits

The app currently:

- Opens **Google Maps search links** for hotels, restaurants, tourist spots, hospitals, pharmacies, and banks around the suggested area. No API key is used for these links.
- Shows only bundled, source-checked records inside the app. Those records are not live feeds.
- Uses an approximate, on-device location fix only to suggest the nearest Capiz area center. No location is stored or sent.

The app does **not** show Google Places ratings, live hours, prices, or availability inside the app. Adding that requires decisions and resources that only you can provide:

1. A **Google Maps Platform** project with billing enabled.
2. The **Places API (New)** enabled.
3. An API key restricted to the Android app (package name + signing SHA-1) or, preferably, kept server-side.
4. A server-side proxy such as a **Supabase Edge Function** so the key is not shipped in the APK, with caching, quotas, logging, and abuse controls.
5. Review of Google Maps Platform attribution, caching, and display requirements, plus a privacy-policy update.

Recommendation: use the server-side proxy. A key embedded in a mobile app can be extracted, and a leaked billable key can create charges. Do not paste the key into chat or commit it. Store it as a server-side secret used only by the Edge Function. A scaffold and full step-by-step guide are in `supabase/functions/places-search/` and `GOOGLE_PLACES_SETUP_GUIDE.md`; they are not deployed, and the client is not wired to them yet.

"Real-time" also has a limit: Google Places data can lag, and scraping social media is not an acceptable substitute. The honest design is: live external results where a licensed API is configured, plus manually source-checked bundled records everywhere else.

---

## 11. Adding or correcting places as the operator

Until a reviewed authoring UI exists, place records live in:

`lib/features/explore/data/explore_places_data.dart`

Each record needs a stable `id`, a valid `areaId` from `lib/features/geography/data/capiz_areas_data.dart`, category, plain-language summary, optional location/hours/phones, and a real HTTPS source with a `checkedOn` date. Do not add invented attractions, phone numbers, hours, or coordinates. Run:

```bash
(cd "D:/capizconnectapp" && flutter analyze)
(cd "D:/capizconnectapp" && flutter test)
```

before rebuilding. In-app user suggestions still go through the moderated review workflow; they do not directly overwrite bundled data.