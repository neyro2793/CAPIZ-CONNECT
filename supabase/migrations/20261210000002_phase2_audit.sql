BEGIN;

CREATE TABLE public.audit_events (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    occurred_at timestamptz NOT NULL DEFAULT now(),
    actor uuid,
    action text NOT NULL,
    target_type text NOT NULL,
    target_id uuid NOT NULL,
    scope jsonb NOT NULL DEFAULT '{}'::jsonb,
    changes jsonb NOT NULL DEFAULT '{}'::jsonb,
    correlation_id text,
    operator_change_record text,
    CONSTRAINT audit_events_action_check CHECK (action IN ('role.grant', 'role.revoke')),
    CONSTRAINT audit_events_target_check CHECK (target_type = 'user_role_assignment'),
    CONSTRAINT audit_events_scope_object CHECK (jsonb_typeof(scope) = 'object'),
    CONSTRAINT audit_events_changes_object CHECK (jsonb_typeof(changes) = 'object'),
    CONSTRAINT audit_events_correlation_not_blank CHECK (
        correlation_id IS NULL OR btrim(correlation_id) <> ''
    ),
    CONSTRAINT audit_events_operator_record_not_blank CHECK (
        operator_change_record IS NULL OR btrim(operator_change_record) <> ''
    ),
    CONSTRAINT audit_events_actor_or_operator CHECK (
        actor IS NOT NULL OR correlation_id IS NOT NULL OR operator_change_record IS NOT NULL
    ),
    CONSTRAINT audit_events_one_event_per_transition UNIQUE (target_type, target_id, action)
);

COMMENT ON TABLE public.audit_events IS
    'Access-restricted operational audit, not tamper-proof against database owners or privileged operators.';
COMMENT ON COLUMN public.audit_events.actor IS
    'auth.uid() at the transition; NULL only for an operator change with a record or correlation ID. No email or token data.';

CREATE OR REPLACE FUNCTION private.audit_user_role_assignment()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
    v_actor uuid := auth.uid();
    v_action text;
    v_scope jsonb := jsonb_strip_nulls(jsonb_build_object(
        'role_code', NEW.role_code,
        'municipality_code', NEW.municipality_code,
        'barangay_code', NEW.barangay_code
    ));
    v_changes jsonb;
    v_correlation text := nullif(btrim(current_setting('capiz_connect.correlation_id', true)), '');
    v_operator text := nullif(btrim(current_setting('capiz_connect.operator_change_record', true)), '');
BEGIN
    IF TG_OP = 'INSERT' AND NEW.revoked_at IS NULL THEN
        v_action := 'role.grant';
        v_changes := jsonb_strip_nulls(jsonb_build_object(
            'approved_by', NEW.approved_by,
            'approved_at', NEW.approved_at
        ));
    ELSIF TG_OP = 'UPDATE' AND OLD.revoked_at IS NULL AND NEW.revoked_at IS NOT NULL THEN
        v_action := 'role.revoke';
        v_changes := jsonb_strip_nulls(jsonb_build_object(
            'approved_by', NEW.approved_by,
            'approved_at', NEW.approved_at,
            'revoked_at', NEW.revoked_at
        ));
    ELSE
        RETURN NEW;
    END IF;

    INSERT INTO public.audit_events (
        actor,
        action,
        target_type,
        target_id,
        scope,
        changes,
        correlation_id,
        operator_change_record
    ) VALUES (
        v_actor,
        v_action,
        'user_role_assignment',
        NEW.id,
        v_scope,
        v_changes,
        v_correlation,
        v_operator
    );

    RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION private.audit_user_role_assignment()
    FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER user_role_assignments_audit
    AFTER INSERT OR UPDATE ON public.user_role_assignments
    FOR EACH ROW EXECUTE FUNCTION private.audit_user_role_assignment();

ALTER TABLE public.audit_events ENABLE ROW LEVEL SECURITY;

CREATE POLICY audit_events_global_super_admin_read ON public.audit_events
    FOR SELECT TO authenticated USING (private.is_super_admin());

REVOKE ALL ON TABLE public.audit_events FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT ON TABLE public.audit_events TO authenticated;

COMMIT;
