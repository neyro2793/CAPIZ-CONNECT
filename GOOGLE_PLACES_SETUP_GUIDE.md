# Google Places API — safe setup for CAPIZ CONNECT

Status: **not configured and not deployed.** The app currently uses source-checked
bundled places plus Google Maps deep links. The Edge Function in
`supabase/functions/places-search/` is a scaffold for an optional live
hotel/restaurant search; it has not been deployed or tested because this
machine has no Supabase CLI login and no Google Cloud key.

Nothing below is free-by-default. Google Cloud billing, quotas, and current
Google Maps Platform terms apply. Confirm current pricing and terms before
enabling anything.

## 1. Create the Google Cloud project

1. Sign in at <https://console.cloud.google.com/> with the account that should
   own the project.
2. Create a project (for example `capiz-connect-places`).
3. Open **Billing** and attach an active billing account. Places requests fail
   without billing enabled.

The agent cannot perform these account steps for you.

## 2. Enable only the API you need

1. Go to **APIs & Services > Library**.
2. Enable **Places API (New)**. Do not enable legacy Places API, Maps JavaScript
   API, Geocoding API, or other APIs for this key.
3. Open **APIs & Services > Enabled APIs** and confirm only the intended API is
   enabled for this project.

## 3. Create and restrict the key

1. **APIs & Services > Credentials > Create credentials > API key**.
2. Edit the key:
   - **API restrictions:** restrict to **Places API (New)** only.
   - **Application restrictions:** leave as **None** or use **IP addresses**
     only if your Edge Function egress IPs are stable. Supabase Edge Function
     egress IPs are generally not a fixed allowlist, so HTTP-referrer
     restrictions do not apply to a server-side key and IP allowlisting is
     usually impractical.
   - Set a recognizable name such as `capiz-connect-edge-places`.
3. Do **not** paste this key into Flutter, the web build, a `.json` env file in
   the repo, GitHub, chat, or screenshots. It belongs only in Supabase secrets.

## 4. Cap spend before writing code

1. **Billing > Budgets & alerts:** create a small budget with alerts at 50%,
   90%, and 100%.
2. **APIs & Services > Places API (New) > Quotas:** set conservative daily
   request limits for the Text Search SKU.
3. Keep the function's rate limit and 10-minute cache; they reduce duplicate
   spend but are not a billing guarantee. Quotas in Google Cloud are the hard
   stop.

## 5. Store the key as a Supabase secret

Install and log in to the Supabase CLI (not currently installed here), link the
authorized project, then:

```bash
supabase secrets set \
  GOOGLE_MAPS_API_KEY="<paste-key-here>" \
  ALLOWED_ORIGIN="https://your-authorized-web-origin" \
  --project-ref <project-ref>
```

Use `ALLOWED_ORIGIN=*` only for local testing. A wildcard CORS header lets any
website call the function and consume quota.

Never set the service-role key in the Flutter client, and never reuse the
service-role key as the Google key.

## 6. Deploy the function

```bash
supabase functions deploy places-search --project-ref <project-ref>
```

JWT choice:

- Default deployment verifies a Supabase JWT. Signed-in users work, but guests
  using only a publishable key may be rejected.
- `--no-verify-jwt` allows guest search. The endpoint then becomes publicly
  callable by anyone who knows the URL, so Google quotas, budget alerts, the
  in-function per-IP rate limit, and cache are the only cost controls. Do not
  describe that as secure authentication.

The function:

- reads `GOOGLE_MAPS_API_KEY` from the environment only;
- accepts `POST {"query": "...", "area": "..."}`;
- validates and length-caps both fields;
- calls Places API (New) `searchText` with a restricted `X-Goog-FieldMask`;
- returns name, address, coordinates, Maps URL, rating, rating count, and
  business status; it does not return phone numbers;
- sets `Access-Control-Allow-Origin` from `ALLOWED_ORIGIN`;
- caps results at 10 and caches responses in memory for 10 minutes.

Review Google's current attribution, caching, and display requirements before
shipping. The response includes `"attribution": "Powered by Google"`; the UI
must display that attribution and link to Google Maps. If current terms
disallow the in-memory cache, remove it.

## 7. Test without exposing the key

```bash
curl -sS "https://<project-ref>.supabase.co/functions/v1/places-search" \
  -H "Content-Type: application/json" \
  -H "apikey: <publishable-key>" \
  -d '{"query":"hotel","area":"Roxas City"}' | head -c 1200
```

Check for these responses:

- `503 not_configured` — secret missing.
- `400 invalid_query` — query or area shorter than 2 characters.
- `429 rate_limited` — per-IP limit reached.
- `502 upstream_error` — key restriction, billing, quota, or Places API not
  enabled; inspect Google Cloud logs.

## 8. Wire it into the app (not implemented yet)

The Flutter client should call the function, not Google directly:

```dart
final response = await supabase.functions.invoke(
  'places-search',
  body: {'query': query, 'area': areaName},
);
```

Only after that client and its loading, empty, offline, attribution, and error
states are implemented and tested should the app claim live Places results.
Until then, Explore and Near me remain source-checked/manual, and the About
copy must not claim a live feed.

## 9. Rollback and revocation

- Google Cloud: delete the API key or disable Places API (New).
- Supabase: `supabase functions delete places-search --project-ref <ref>`.
- If abuse is suspected: rotate the key, redeploy with the new secret, lower
  quotas, and review billing.

## What the founder must still do

1. Create the Google Cloud project, billing, key, and quotas.
2. Authenticate the Supabase CLI and deploy the function.
3. Decide guest vs signed-in access and accept the quota/abuse trade-off.
4. Implement and test the client UI before advertising live results.
5. Review Google Maps Platform, Supabase, and privacy obligations with
   qualified counsel before production use.