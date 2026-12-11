// Public, read-only proxy for Google Places API (New) text search.
//
// The Google key lives only in the Edge Function secret
// GOOGLE_MAPS_API_KEY. It must never be shipped in the Flutter client.
//
// Deploy notes and quota guidance: GOOGLE_PLACES_SETUP.md

const googleKey = Deno.env.get('GOOGLE_MAPS_API_KEY');
const allowedOrigin = Deno.env.get('ALLOWED_ORIGIN') ?? '*';
const maxQueryLength = 120;
const cacheTtlMs = 10 * 60 * 1000;
const cacheMaxEntries = 200;
const requestWindowMs = 60 * 1000;
const maxRequestsPerWindow = 30;

const cache = new Map<string, { expiresAt: number; body: unknown }>();
const recentRequests = new Map<string, number[]>();

const corsHeaders = {
  'Access-Control-Allow-Origin': allowedOrigin,
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Vary': 'Origin',
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function isRateLimited(clientKey: string): boolean {
  const now = Date.now();
  const hits = (recentRequests.get(clientKey) ?? []).filter(
    (time) => now - time < requestWindowMs,
  );
  if (hits.length >= maxRequestsPerWindow) {
    recentRequests.set(clientKey, hits);
    return true;
  }
  hits.push(now);
  recentRequests.set(clientKey, hits);
  if (recentRequests.size > 2000) {
    for (const [key, times] of recentRequests) {
      if (times.every((time) => now - time >= requestWindowMs)) {
        recentRequests.delete(key);
      }
    }
  }
  return false;
}

function cleanText(value: unknown): string {
  return typeof value === 'string' ? value.trim().slice(0, maxQueryLength) : '';
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (request.method !== 'POST') {
    return json({ error: 'method_not_allowed' }, 405);
  }
  if (!googleKey) {
    return json({ error: 'not_configured' }, 503);
  }

  const clientKey = request.headers.get('x-forwarded-for')?.split(',')[0]?.trim() ??
    'unknown';
  if (isRateLimited(clientKey)) {
    return json({ error: 'rate_limited' }, 429);
  }

  let payload: { query?: unknown; area?: unknown };
  try {
    payload = await request.json();
  } catch {
    return json({ error: 'invalid_json' }, 400);
  }

  const query = cleanText(payload.query);
  const area = cleanText(payload.area);
  if (query.length < 2 || area.length < 2) {
    return json({ error: 'invalid_query' }, 400);
  }

  const textQuery = `${query} in ${area}, Capiz, Philippines`;
  const cacheKey = textQuery.toLowerCase();
  const cached = cache.get(cacheKey);
  if (cached && cached.expiresAt > Date.now()) {
    return json(cached.body);
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 8000);
  let upstream: Response;
  try {
    upstream = await fetch('https://places.googleapis.com/v1/places:searchText', {
      method: 'POST',
      signal: controller.signal,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': googleKey,
        'X-Goog-FieldMask': [
          'places.id',
          'places.displayName',
          'places.formattedAddress',
          'places.location',
          'places.googleMapsUri',
          'places.rating',
          'places.userRatingCount',
          'places.businessStatus',
        ].join(','),
      },
      body: JSON.stringify({
        textQuery,
        languageCode: 'en',
        regionCode: 'PH',
        maxResultCount: 10,
      }),
    });
  } catch {
    clearTimeout(timeout);
    return json({ error: 'upstream_unavailable' }, 502);
  }
  clearTimeout(timeout);

  if (!upstream.ok) {
    await upstream.body?.cancel();
    return json({ error: 'upstream_error' }, 502);
  }

  const data = await upstream.json();
  const places = Array.isArray(data.places) ? data.places : [];
  const body = {
    attribution: 'Powered by Google',
    query: textQuery,
    places: places.map((place: Record<string, unknown>) => {
      const location = (place.location ?? {}) as {
        latitude?: number;
        longitude?: number;
      };
      return {
        id: place.id,
        name: (place.displayName as { text?: string } | undefined)?.text ?? '',
        address: place.formattedAddress ?? '',
        latitude: location.latitude ?? null,
        longitude: location.longitude ?? null,
        mapsUrl: place.googleMapsUri ?? '',
        rating: place.rating ?? null,
        ratingCount: place.userRatingCount ?? null,
        businessStatus: place.businessStatus ?? null,
      };
    }),
  };

  if (cache.size >= cacheMaxEntries) {
    const oldest = cache.keys().next().value;
    if (oldest !== undefined) cache.delete(oldest);
  }
  cache.set(cacheKey, { expiresAt: Date.now() + cacheTtlMs, body });

  return json(body);
});