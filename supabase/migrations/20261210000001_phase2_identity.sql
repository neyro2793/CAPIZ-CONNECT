BEGIN;

CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated, service_role;
GRANT USAGE ON SCHEMA private TO authenticated;

CREATE TABLE public.provinces (
    code text NOT NULL,
    name text NOT NULL,
    code_prefix text GENERATED ALWAYS AS (substring(code FROM 1 FOR 5)) STORED,
    CONSTRAINT provinces_pkey PRIMARY KEY (code),
    CONSTRAINT provinces_code_format CHECK (code ~ '^[0-9]{5}00000$'),
    CONSTRAINT provinces_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT provinces_parent_key UNIQUE (code, code_prefix)
);

CREATE TABLE public.municipalities (
    code text NOT NULL,
    name text NOT NULL,
    province_code text GENERATED ALWAYS AS (substring(code FROM 1 FOR 5) || '00000') STORED,
    province_prefix text GENERATED ALWAYS AS (substring(code FROM 1 FOR 5)) STORED,
    CONSTRAINT municipalities_pkey PRIMARY KEY (code),
    CONSTRAINT municipalities_code_format CHECK (
        code ~ '^[0-9]{7}000$' AND substring(code FROM 6 FOR 2) <> '00'
    ),
    CONSTRAINT municipalities_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT municipalities_parent_key UNIQUE (code, province_code),
    CONSTRAINT municipalities_province_fk FOREIGN KEY (province_code, province_prefix)
        REFERENCES public.provinces (code, code_prefix) ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE public.barangays (
    code text NOT NULL,
    name text NOT NULL,
    municipality_code text GENERATED ALWAYS AS (substring(code FROM 1 FOR 7) || '000') STORED,
    province_code text GENERATED ALWAYS AS (substring(code FROM 1 FOR 5) || '00000') STORED,
    CONSTRAINT barangays_pkey PRIMARY KEY (code),
    CONSTRAINT barangays_code_format CHECK (
        code ~ '^[0-9]{10}$' AND substring(code FROM 8 FOR 3) <> '000'
    ),
    CONSTRAINT barangays_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT barangays_parent_key UNIQUE (code, municipality_code),
    CONSTRAINT barangays_municipality_fk FOREIGN KEY (municipality_code, province_code)
        REFERENCES public.municipalities (code, province_code) ON UPDATE RESTRICT ON DELETE RESTRICT
);

COMMENT ON TABLE public.provinces IS 'PSGC province codes: five significant digits followed by five zeroes.';
COMMENT ON TABLE public.municipalities IS 'PSGC municipality codes: seven significant digits followed by three zeroes.';
COMMENT ON TABLE public.barangays IS 'PSGC barangay codes: full ten-digit codes; parentage is enforced by composite FKs.';

CREATE TABLE public.roles (
    code text PRIMARY KEY,
    description text NOT NULL,
    CONSTRAINT roles_code_format CHECK (code ~ '^[a-z][a-z0-9_]*$'),
    CONSTRAINT roles_description_not_blank CHECK (btrim(description) <> '')
);

INSERT INTO public.roles (code, description) VALUES
    ('super_admin', 'Global identity and directory administrator'),
    ('directory_admin', 'Directory administrator at global, municipality, or barangay scope');

CREATE TABLE public.user_role_assignments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users (id) ON UPDATE RESTRICT ON DELETE CASCADE,
    role_code text NOT NULL REFERENCES public.roles (code) ON UPDATE RESTRICT ON DELETE RESTRICT,
    municipality_code text,
    barangay_code text,
    approved_by uuid DEFAULT auth.uid() REFERENCES auth.users (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    approved_at timestamptz NOT NULL DEFAULT now(),
    revoked_at timestamptz,
    CONSTRAINT user_role_assignments_municipality_fk FOREIGN KEY (municipality_code)
        REFERENCES public.municipalities (code) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT user_role_assignments_barangay_parent_fk FOREIGN KEY (barangay_code, municipality_code)
        REFERENCES public.barangays (code, municipality_code) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT user_role_assignments_scope_check CHECK (
        (role_code = 'super_admin' AND municipality_code IS NULL AND barangay_code IS NULL)
        OR
        (role_code = 'directory_admin' AND (
            (municipality_code IS NULL AND barangay_code IS NULL)
            OR (municipality_code IS NOT NULL AND barangay_code IS NULL)
            OR (municipality_code IS NOT NULL AND barangay_code IS NOT NULL)
        ))
    ),
    CONSTRAINT user_role_assignments_no_self_approval CHECK (
        approved_by IS NULL OR approved_by <> user_id
    ),
    CONSTRAINT user_role_assignments_revocation_check CHECK (
        revoked_at IS NULL OR revoked_at >= approved_at
    )
);

COMMENT ON COLUMN public.user_role_assignments.approved_by IS
    'Current privileged approver; NULL is reserved for an audited operator bootstrap, never a fabricated actor.';

CREATE UNIQUE INDEX user_role_assignments_one_active_scope
    ON public.user_role_assignments (
        user_id,
        role_code,
        (COALESCE(municipality_code, '')),
        (COALESCE(barangay_code, ''))
    )
    WHERE revoked_at IS NULL;

CREATE INDEX user_role_assignments_owner_idx ON public.user_role_assignments (user_id);

CREATE OR REPLACE FUNCTION private.has_active_role(
    p_role text,
    p_municipality text DEFAULT NULL,
    p_barangay text DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
    v_uid uuid := auth.uid();
    v_municipality text := p_municipality;
    v_parent_municipality text;
BEGIN
    IF v_uid IS NULL OR p_role IS NULL OR p_role NOT IN ('super_admin', 'directory_admin') THEN
        RETURN false;
    END IF;

    IF p_barangay IS NOT NULL THEN
        SELECT b.municipality_code
        INTO v_parent_municipality
        FROM public.barangays AS b
        WHERE b.code = p_barangay;

        IF v_parent_municipality IS NULL
            OR (p_municipality IS NOT NULL AND p_municipality <> v_parent_municipality) THEN
            RETURN false;
        END IF;
        v_municipality := v_parent_municipality;
    ELSIF p_municipality IS NOT NULL THEN
        IF NOT EXISTS (
            SELECT 1 FROM public.municipalities AS m WHERE m.code = p_municipality
        ) THEN
            RETURN false;
        END IF;
    END IF;

    -- An unscoped query tests only a global assignment, never a scoped assignment.
    IF v_municipality IS NULL THEN
        RETURN EXISTS (
            SELECT 1
            FROM public.user_role_assignments AS a
            WHERE a.user_id = v_uid
              AND a.role_code = p_role
              AND a.revoked_at IS NULL
              AND a.municipality_code IS NULL
              AND a.barangay_code IS NULL
        );
    END IF;

    RETURN EXISTS (
        SELECT 1
        FROM public.user_role_assignments AS a
        WHERE a.user_id = v_uid
          AND a.role_code = p_role
          AND a.revoked_at IS NULL
          AND (
              (p_role = 'super_admin'
               AND a.municipality_code IS NULL
               AND a.barangay_code IS NULL)
              OR
              (p_role = 'directory_admin' AND (
                  (a.municipality_code IS NULL AND a.barangay_code IS NULL)
                  OR (a.municipality_code = v_municipality AND a.barangay_code IS NULL)
                  OR (p_barangay IS NOT NULL
                      AND a.municipality_code = v_municipality
                      AND a.barangay_code = p_barangay)
              ))
          )
    );
END;
$function$;

CREATE OR REPLACE FUNCTION private.is_super_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
    SELECT private.has_active_role('super_admin', NULL, NULL);
$function$;

-- Direct SQL/service writes are operator actions. API roles receive no write grants.
CREATE OR REPLACE FUNCTION private.guard_user_role_assignment()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $function$
DECLARE
    v_actor uuid := auth.uid();
    v_operator text := nullif(btrim(current_setting('capiz_connect.operator_change_record', true)), '');
    v_correlation text := nullif(btrim(current_setting('capiz_connect.correlation_id', true)), '');
BEGIN
    IF v_actor IS NULL THEN
        IF v_operator IS NULL AND v_correlation IS NULL THEN
            RAISE EXCEPTION 'NULL actor requires operator_change_record or correlation_id'
                USING ERRCODE = '42501';
        END IF;
    ELSIF NOT private.is_super_admin() THEN
        RAISE EXCEPTION 'only a global active super_admin can grant or revoke roles'
            USING ERRCODE = '42501';
    END IF;

    IF TG_OP = 'INSERT' THEN
        IF NEW.revoked_at IS NOT NULL THEN
            RAISE EXCEPTION 'new assignments must start active'
                USING ERRCODE = '23514';
        END IF;
        IF v_actor IS NOT NULL THEN
            IF NEW.approved_by IS NOT NULL AND NEW.approved_by <> v_actor THEN
                RAISE EXCEPTION 'approved_by must be the current privileged actor'
                    USING ERRCODE = '42501';
            END IF;
            NEW.approved_by := v_actor;
        END IF;
        RETURN NEW;
    END IF;

    IF OLD.revoked_at IS NOT NULL OR NEW.revoked_at IS NULL THEN
        RAISE EXCEPTION 'an active assignment can only be revoked once'
            USING ERRCODE = '23514';
    END IF;

    IF NEW.id IS DISTINCT FROM OLD.id
        OR NEW.user_id IS DISTINCT FROM OLD.user_id
        OR NEW.role_code IS DISTINCT FROM OLD.role_code
        OR NEW.municipality_code IS DISTINCT FROM OLD.municipality_code
        OR NEW.barangay_code IS DISTINCT FROM OLD.barangay_code
        OR NEW.approved_by IS DISTINCT FROM OLD.approved_by
        OR NEW.approved_at IS DISTINCT FROM OLD.approved_at THEN
        RAISE EXCEPTION 'grant identity, scope, and approval metadata are immutable'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER user_role_assignments_guard
    BEFORE INSERT OR UPDATE ON public.user_role_assignments
    FOR EACH ROW EXECUTE FUNCTION private.guard_user_role_assignment();

REVOKE ALL ON FUNCTION private.has_active_role(text, text, text)
    FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION private.is_super_admin()
    FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION private.guard_user_role_assignment()
    FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.has_active_role(text, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_super_admin() TO authenticated;

ALTER TABLE public.provinces ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.municipalities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.barangays ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_role_assignments ENABLE ROW LEVEL SECURITY;

CREATE POLICY provinces_public_read ON public.provinces
    FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY municipalities_public_read ON public.municipalities
    FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY barangays_public_read ON public.barangays
    FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY user_role_assignments_owner_read ON public.user_role_assignments
    FOR SELECT TO authenticated USING (user_id = auth.uid());

REVOKE ALL ON TABLE public.provinces FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.municipalities FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.barangays FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.roles FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.user_role_assignments FROM PUBLIC, anon, authenticated, service_role;

GRANT SELECT ON TABLE public.provinces TO anon, authenticated;
GRANT SELECT ON TABLE public.municipalities TO anon, authenticated;
GRANT SELECT ON TABLE public.barangays TO anon, authenticated;
GRANT SELECT ON TABLE public.user_role_assignments TO authenticated;

COMMIT;
