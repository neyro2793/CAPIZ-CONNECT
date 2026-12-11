BEGIN;

CREATE TABLE public.content_suggestions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    submitter_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users (id) ON DELETE CASCADE,
    module text NOT NULL,
    action text NOT NULL,
    target_id text,
    target_name text NOT NULL,
    details text NOT NULL,
    source_url text,
    status text NOT NULL DEFAULT 'pending',
    created_at timestamptz NOT NULL DEFAULT now(),
    reviewed_by uuid REFERENCES auth.users (id) ON DELETE RESTRICT,
    reviewed_at timestamptz,
    review_notes text,
    CONSTRAINT content_suggestions_module_check CHECK (module IN ('directory', 'transport', 'explore', 'general')),
    CONSTRAINT content_suggestions_action_check CHECK (action IN ('add', 'update')),
    CONSTRAINT content_suggestions_target_check CHECK (
        (action = 'update' AND target_id IS NOT NULL AND btrim(target_id) <> '')
        OR (action = 'add' AND target_id IS NULL)
    ),
    CONSTRAINT content_suggestions_target_name_check CHECK (char_length(btrim(target_name)) BETWEEN 2 AND 160),
    CONSTRAINT content_suggestions_details_check CHECK (char_length(btrim(details)) BETWEEN 10 AND 4000),
    CONSTRAINT content_suggestions_source_check CHECK (
        source_url IS NULL OR source_url ~ '^https://[^\s]+$'
    ),
    CONSTRAINT content_suggestions_status_check CHECK (status IN ('pending', 'approved', 'rejected')),
    CONSTRAINT content_suggestions_review_check CHECK (
        (status = 'pending' AND reviewed_by IS NULL AND reviewed_at IS NULL AND review_notes IS NULL)
        OR (status <> 'pending' AND reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL)
    )
);

CREATE INDEX content_suggestions_submitter_created_idx
    ON public.content_suggestions (submitter_id, created_at DESC);
CREATE INDEX content_suggestions_status_created_idx
    ON public.content_suggestions (status, created_at DESC);

CREATE TABLE public.published_content (
    content_type text NOT NULL,
    content_key text NOT NULL,
    payload jsonb NOT NULL,
    source_suggestion_id uuid NOT NULL REFERENCES public.content_suggestions (id) ON DELETE RESTRICT,
    published_by uuid NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
    published_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT published_content_pkey PRIMARY KEY (content_type, content_key),
    CONSTRAINT published_content_type_check CHECK (content_type IN ('directory', 'transport', 'explore')),
    CONSTRAINT published_content_key_check CHECK (content_key ~ '^[a-z0-9][a-z0-9-]{1,119}$'),
    CONSTRAINT published_content_payload_object CHECK (jsonb_typeof(payload) = 'object')
);

CREATE TABLE public.content_review_events (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    occurred_at timestamptz NOT NULL DEFAULT now(),
    actor uuid NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
    action text NOT NULL,
    suggestion_id uuid NOT NULL REFERENCES public.content_suggestions (id) ON DELETE RESTRICT,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    CONSTRAINT content_review_events_action_check CHECK (action IN ('suggestion.submit', 'suggestion.reject', 'content.publish')),
    CONSTRAINT content_review_events_metadata_object CHECK (jsonb_typeof(metadata) = 'object')
);

CREATE OR REPLACE FUNCTION private.validate_published_content(
    p_type text,
    p_key text,
    p_payload jsonb
)
RETURNS void
LANGUAGE plpgsql
IMMUTABLE
SET search_path = ''
AS $function$
BEGIN
    IF p_type NOT IN ('directory', 'transport', 'explore') THEN
        RAISE EXCEPTION 'unsupported content type' USING ERRCODE = '23514';
    END IF;
    IF p_key !~ '^[a-z0-9][a-z0-9-]{1,119}$'
        OR jsonb_typeof(p_payload) <> 'object'
        OR p_payload ->> 'id' IS DISTINCT FROM p_key
        OR nullif(btrim(p_payload ->> 'sourceTitle'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'checkedOn'), '') IS NULL
        OR p_payload ->> 'sourceUrl' !~ '^https://[^\s]+$'
        OR p_payload ->> 'checkedOn' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN
        RAISE EXCEPTION 'invalid common published content fields' USING ERRCODE = '23514';
    END IF;

    IF p_type = 'directory' AND (
        nullif(btrim(p_payload ->> 'name'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'agency'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'municipality'), '') IS NULL
        OR p_payload ->> 'category' NOT IN ('hospitals', 'fire', 'police', 'emergency', 'government', 'utilities', 'transportation', 'otherServices')
        OR (p_payload ? 'phoneNumbers' AND jsonb_typeof(p_payload -> 'phoneNumbers') <> 'array')
        OR (p_payload ? 'emailAddresses' AND jsonb_typeof(p_payload -> 'emailAddresses') <> 'array')
    ) THEN
        RAISE EXCEPTION 'invalid directory payload' USING ERRCODE = '23514';
    ELSIF p_type = 'transport' AND (
        nullif(btrim(p_payload ->> 'origin'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'destination'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'boardingPoint'), '') IS NULL
        OR p_payload ->> 'mode' NOT IN ('bus', 'van', 'jeepney', 'tricycle', 'ferry', 'airplane', 'other')
    ) THEN
        RAISE EXCEPTION 'invalid transport payload' USING ERRCODE = '23514';
    ELSIF p_type = 'explore' AND (
        nullif(btrim(p_payload ->> 'areaId'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'name'), '') IS NULL
        OR nullif(btrim(p_payload ->> 'summary'), '') IS NULL
        OR p_payload ->> 'category' NOT IN ('nature', 'heritage', 'beach', 'culture', 'shopping', 'dining')
        OR (p_payload ->> 'category' IN ('shopping', 'dining') AND p_payload ->> 'areaId' <> 'roxas-city')
    ) THEN
        RAISE EXCEPTION 'invalid explore payload' USING ERRCODE = '23514';
    END IF;
END;
$function$;

CREATE OR REPLACE FUNCTION public.submit_content_suggestion(
    p_module text,
    p_action text,
    p_target_id text,
    p_target_name text,
    p_details text,
    p_source_url text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
    v_uid uuid := auth.uid();
    v_id uuid;
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'sign-in required' USING ERRCODE = '42501';
    END IF;
    IF (SELECT count(*) FROM public.content_suggestions AS s
        WHERE s.submitter_id = v_uid AND s.created_at > now() - interval '1 hour') >= 5 THEN
        RAISE EXCEPTION 'submission rate limit reached' USING ERRCODE = 'P0001';
    END IF;

    INSERT INTO public.content_suggestions (
        submitter_id, module, action, target_id, target_name, details, source_url
    ) VALUES (
        v_uid, p_module, p_action, nullif(btrim(p_target_id), ''),
        btrim(p_target_name), btrim(p_details), nullif(btrim(p_source_url), '')
    ) RETURNING id INTO v_id;

    INSERT INTO public.content_review_events (actor, action, suggestion_id, metadata)
    VALUES (v_uid, 'suggestion.submit', v_id, jsonb_build_object('module', p_module, 'action', p_action));
    RETURN v_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.reject_content_suggestion(
    p_suggestion_id uuid,
    p_review_notes text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
    v_uid uuid := auth.uid();
BEGIN
    IF v_uid IS NULL OR NOT private.is_super_admin() THEN
        RAISE EXCEPTION 'super_admin required' USING ERRCODE = '42501';
    END IF;
    UPDATE public.content_suggestions AS s
    SET status = 'rejected', reviewed_by = v_uid, reviewed_at = now(),
        review_notes = nullif(btrim(p_review_notes), '')
    WHERE s.id = p_suggestion_id AND s.status = 'pending';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'pending suggestion not found' USING ERRCODE = 'P0002';
    END IF;
    INSERT INTO public.content_review_events (actor, action, suggestion_id)
    VALUES (v_uid, 'suggestion.reject', p_suggestion_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.publish_content_suggestion(
    p_suggestion_id uuid,
    p_content_key text,
    p_payload jsonb,
    p_review_notes text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
    v_uid uuid := auth.uid();
    v_suggestion public.content_suggestions%ROWTYPE;
BEGIN
    IF v_uid IS NULL OR NOT private.is_super_admin() THEN
        RAISE EXCEPTION 'super_admin required' USING ERRCODE = '42501';
    END IF;
    SELECT * INTO v_suggestion FROM public.content_suggestions AS s
    WHERE s.id = p_suggestion_id AND s.status = 'pending' FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'pending suggestion not found' USING ERRCODE = 'P0002';
    END IF;
    IF v_suggestion.module NOT IN ('directory', 'transport', 'explore') THEN
        RAISE EXCEPTION 'general suggestions cannot be published as structured content' USING ERRCODE = '23514';
    END IF;
    IF v_suggestion.action = 'update' AND v_suggestion.target_id <> p_content_key THEN
        RAISE EXCEPTION 'an update must retain its target content key' USING ERRCODE = '23514';
    END IF;

    PERFORM private.validate_published_content(v_suggestion.module, p_content_key, p_payload);
    INSERT INTO public.published_content (
        content_type, content_key, payload, source_suggestion_id, published_by
    ) VALUES (
        v_suggestion.module, p_content_key, p_payload, p_suggestion_id, v_uid
    )
    ON CONFLICT (content_type, content_key) DO UPDATE
    SET payload = EXCLUDED.payload,
        source_suggestion_id = EXCLUDED.source_suggestion_id,
        published_by = EXCLUDED.published_by,
        published_at = now();

    UPDATE public.content_suggestions AS s
    SET status = 'approved', reviewed_by = v_uid, reviewed_at = now(),
        review_notes = nullif(btrim(p_review_notes), '')
    WHERE s.id = p_suggestion_id;
    INSERT INTO public.content_review_events (actor, action, suggestion_id, metadata)
    VALUES (v_uid, 'content.publish', p_suggestion_id,
        jsonb_build_object('content_type', v_suggestion.module, 'content_key', p_content_key));
END;
$function$;

ALTER TABLE public.content_suggestions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.published_content ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.content_review_events ENABLE ROW LEVEL SECURITY;

CREATE POLICY content_suggestions_owner_read ON public.content_suggestions
    FOR SELECT TO authenticated USING (submitter_id = auth.uid());
CREATE POLICY content_suggestions_super_admin_read ON public.content_suggestions
    FOR SELECT TO authenticated USING (private.is_super_admin());
CREATE POLICY published_content_public_read ON public.published_content
    FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY content_review_events_super_admin_read ON public.content_review_events
    FOR SELECT TO authenticated USING (private.is_super_admin());

REVOKE ALL ON TABLE public.content_suggestions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.published_content FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.content_review_events FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION private.validate_published_content(text, text, jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_content_suggestion(text, text, text, text, text, text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.reject_content_suggestion(uuid, text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.publish_content_suggestion(uuid, text, jsonb, text) FROM PUBLIC, anon, authenticated, service_role;

GRANT SELECT ON TABLE public.content_suggestions TO authenticated;
GRANT SELECT ON TABLE public.published_content TO anon, authenticated;
GRANT SELECT ON TABLE public.content_review_events TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_content_suggestion(text, text, text, text, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reject_content_suggestion(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.publish_content_suggestion(uuid, text, jsonb, text) TO authenticated;

COMMIT;
