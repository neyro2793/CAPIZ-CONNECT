-- Transactional pgTAP test. Requires both phase 2 migrations, pgTAP, and SET ROLE privileges.
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SET LOCAL search_path = public, extensions;
SELECT plan(42);

SELECT set_config('request.jwt.claim.sub', '', true);
SELECT set_config('request.jwt.claims', '', true);
SELECT set_config('capiz_connect.operator_change_record', 'phase2-scope-fixtures', true);
SELECT set_config('capiz_connect.correlation_id', '', true);

INSERT INTO auth.users (id) VALUES
    ('10000000-0000-0000-0000-000000000001'),
    ('10000000-0000-0000-0000-000000000002'),
    ('10000000-0000-0000-0000-000000000003'),
    ('10000000-0000-0000-0000-000000000004'),
    ('10000000-0000-0000-0000-000000000005'),
    ('10000000-0000-0000-0000-000000000006'),
    ('10000000-0000-0000-0000-000000000007'),
    ('10000000-0000-0000-0000-000000000008');

INSERT INTO public.provinces (code, name) VALUES ('9999900000', 'Synthetic Capiz');
INSERT INTO public.municipalities (code, name) VALUES
    ('9999901000', 'Synthetic Municipality One'),
    ('9999902000', 'Synthetic Municipality Two');
INSERT INTO public.barangays (code, name) VALUES
    ('9999901001', 'Synthetic Barangay One'),
    ('9999902001', 'Synthetic Barangay Two');

INSERT INTO public.user_role_assignments (id, user_id, role_code, municipality_code, barangay_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'super_admin', NULL, NULL),
    ('aaaaaaaa-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000008', 'super_admin', NULL, NULL),
    ('aaaaaaaa-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000002', 'directory_admin', NULL, NULL),
    ('aaaaaaaa-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000003', 'directory_admin', '9999901000', NULL),
    ('aaaaaaaa-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000004', 'directory_admin', '9999901000', '9999901001'),
    ('aaaaaaaa-0000-0000-0000-000000000005', '10000000-0000-0000-0000-000000000005', 'directory_admin', '9999901000', NULL);
UPDATE public.user_role_assignments
SET revoked_at = now()
WHERE id = 'aaaaaaaa-0000-0000-0000-000000000005';

SELECT set_config('capiz_connect.operator_change_record', '', true);

SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000001"}', true);
SET LOCAL ROLE authenticated;
SELECT ok(private.has_active_role('super_admin'),
    'global super_admin passes an unscoped check');
SELECT ok(private.has_active_role('super_admin', '9999901000'),
    'global super_admin applies to a municipality');
SELECT ok(private.has_active_role('super_admin', '9999901000', '9999901001'),
    'global super_admin applies to a barangay');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000002', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000002"}', true);
SET LOCAL ROLE authenticated;
SELECT ok(private.has_active_role('directory_admin'),
    'global directory_admin passes an unscoped check');
SELECT ok(private.has_active_role('directory_admin', '9999902000'),
    'global directory_admin applies to any valid municipality');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000003', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000003"}', true);
SET LOCAL ROLE authenticated;
SELECT ok(NOT private.has_active_role('directory_admin'),
    'municipal admin does not pass a global check');
SELECT ok(private.has_active_role('directory_admin', '9999901000'),
    'municipal admin matches its municipality');
SELECT ok(private.has_active_role('directory_admin', '9999901000', '9999901001'),
    'municipal admin matches a child barangay');
SELECT ok(NOT private.has_active_role('directory_admin', '9999902000'),
    'municipal admin rejects another municipality');
SELECT ok(NOT private.has_active_role('directory_admin', '9999902000', '9999902001'),
    'municipal admin rejects a barangay outside its scope');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000004', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000004"}', true);
SET LOCAL ROLE authenticated;
SELECT ok(NOT private.has_active_role('directory_admin'),
    'barangay admin does not pass a global check');
SELECT ok(NOT private.has_active_role('directory_admin', '9999901000'),
    'barangay admin does not gain municipality-wide access');
SELECT ok(private.has_active_role('directory_admin', '9999901000', '9999901001'),
    'barangay admin matches its exact barangay and parent');
SELECT ok(private.has_active_role('directory_admin', NULL, '9999901001'),
    'barangay-only query resolves the parent municipality');
SELECT ok(NOT private.has_active_role('directory_admin', '9999902000', '9999901001'),
    'barangay admin rejects an incorrect parent municipality');
SELECT ok(NOT private.has_active_role('directory_admin', '9999902000', '9999902001'),
    'barangay admin rejects another barangay');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000005', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000005"}', true);
SET LOCAL ROLE authenticated;
SELECT ok(NOT private.has_active_role('directory_admin'),
    'revoked assignment does not pass a global check');
SELECT ok(NOT private.has_active_role('directory_admin', '9999901000'),
    'revoked assignment does not pass its former scope');

SELECT set_config('request.jwt.claim.sub', '', true);
SELECT set_config('request.jwt.claims', '', true);
SELECT ok(NOT private.has_active_role('super_admin'),
    'NULL auth.uid never authorizes a role');

RESET ROLE;
SELECT throws_ok($$INSERT INTO public.user_role_assignments (id, user_id, role_code, municipality_code)
    VALUES ('aaaaaaaa-0000-0000-0000-000000000020', '10000000-0000-0000-0000-000000000006',
            'directory_admin', '9999902000')$$,
    '42501', NULL, 'NULL actor bootstrap requires an operator record or correlation');

SELECT set_config('capiz_connect.operator_change_record', 'phase2-validation', true);
SELECT throws_ok($$INSERT INTO public.municipalities (code, name)
    VALUES ('9999801000', 'Orphan municipality')$$,
    '23503', NULL, 'municipality without its parent province is rejected');
SELECT throws_ok($$INSERT INTO public.barangays (code, name)
    VALUES ('9999999001', 'Orphan barangay')$$,
    '23503', NULL, 'barangay without its parent municipality is rejected');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (id, user_id, role_code, municipality_code, barangay_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000022', '10000000-0000-0000-0000-000000000006',
     'directory_admin', '9999902000', '9999901001')$$,
    '23503', NULL, 'assignment cannot pair a barangay with the wrong municipality');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (id, user_id, role_code, municipality_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000023', '10000000-0000-0000-0000-000000000006',
     'super_admin', '9999901000')$$,
    '23514', NULL, 'super_admin cannot have a municipal scope');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (id, user_id, role_code, municipality_code, barangay_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000024', '10000000-0000-0000-0000-000000000006',
     'directory_admin', NULL, '9999901001')$$,
    '23514', NULL, 'barangay assignment requires its municipality');
SELECT throws_ok($$INSERT INTO public.user_role_assignments (id, user_id, role_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000025', '10000000-0000-0000-0000-000000000002', 'directory_admin')$$,
    '23505', NULL, 'duplicate active global assignment is rejected');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (id, user_id, role_code, municipality_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000026', '10000000-0000-0000-0000-000000000003',
     'directory_admin', '9999901000')$$,
    '23505', NULL, 'duplicate active municipal assignment is rejected');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (id, user_id, role_code, municipality_code, barangay_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000027', '10000000-0000-0000-0000-000000000004',
     'directory_admin', '9999901000', '9999901001')$$,
    '23505', NULL, 'duplicate active barangay assignment is rejected');
SELECT lives_ok($$INSERT INTO public.user_role_assignments
    (id, user_id, role_code, municipality_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000009', '10000000-0000-0000-0000-000000000005',
     'directory_admin', '9999901000')$$,
    'a new active assignment may reuse a revoked scope');

SELECT set_config('capiz_connect.operator_change_record', '', true);
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000001"}', true);
SELECT throws_ok($$INSERT INTO public.user_role_assignments (id, user_id, role_code, approved_by) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000030', '10000000-0000-0000-0000-000000000001',
     'directory_admin', '10000000-0000-0000-0000-000000000001')$$,
    '23514', NULL, 'a privileged user cannot self-assign a role');

SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000006', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000006"}', true);
SELECT throws_ok($$INSERT INTO public.user_role_assignments (id, user_id, role_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000031', '10000000-0000-0000-0000-000000000006', 'directory_admin')$$,
    '42501', NULL, 'ordinary current actor cannot grant through direct SQL');

SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000001"}', true);
SELECT set_config('capiz_connect.correlation_id', 'phase2-correlation', true);
INSERT INTO public.user_role_assignments (id, user_id, role_code, municipality_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000007',
     'directory_admin', '9999902000');

SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000008', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000008"}', true);
UPDATE public.user_role_assignments
SET revoked_at = now()
WHERE id = 'aaaaaaaa-0000-0000-0000-000000000007';

SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007'), 2::bigint,
    'grant and revoke produce exactly two audit events');
SELECT is((SELECT actor FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007' AND action = 'role.grant'),
    '10000000-0000-0000-0000-000000000001'::uuid,
    'grant audit actor is the granting auth.uid');
SELECT ok((SELECT bool_and(target_type = 'user_role_assignment') FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007'),
    'both audit events have the exact assignment target type');
SELECT ok((SELECT bool_and(scope = '{"municipality_code":"9999902000","role_code":"directory_admin"}'::jsonb)
    FROM public.audit_events WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007'),
    'grant and revoke contain only the exact safe scope');
SELECT is((SELECT array_agg(k ORDER BY k)
    FROM public.audit_events AS e
    CROSS JOIN LATERAL jsonb_object_keys(e.changes) AS keys(k)
    WHERE e.target_id = 'aaaaaaaa-0000-0000-0000-000000000007' AND e.action = 'role.grant'),
    ARRAY['approved_at', 'approved_by']::text[],
    'grant changes contain only approval metadata, not before/after records or credentials');
SELECT is((SELECT actor FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007' AND action = 'role.revoke'),
    '10000000-0000-0000-0000-000000000008'::uuid,
    'revoke audit actor is the current revoking auth.uid, not the approver');
SELECT is((SELECT array_agg(k ORDER BY k)
    FROM public.audit_events AS e
    CROSS JOIN LATERAL jsonb_object_keys(e.changes) AS keys(k)
    WHERE e.target_id = 'aaaaaaaa-0000-0000-0000-000000000007' AND e.action = 'role.revoke'),
    ARRAY['approved_at', 'approved_by', 'revoked_at']::text[],
    'revoke changes contain only approval and revocation metadata');
SELECT is((SELECT count(*) FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007'
      AND correlation_id = 'phase2-correlation'), 2::bigint,
    'both transitions retain the supplied correlation ID');
SELECT ok((SELECT actor IS NULL AND operator_change_record = 'phase2-scope-fixtures'
    FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000001' AND action = 'role.grant'),
    'bootstrap keeps actor NULL and records the operator change reference');

RESET ROLE;
SELECT throws_ok($$UPDATE public.user_role_assignments SET revoked_at = now()
    WHERE id = 'aaaaaaaa-0000-0000-0000-000000000007'$$,
    '23514', NULL, 'the same assignment cannot be revoked twice');
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000007'), 2::bigint,
    'a repeated revoke adds no duplicate audit event');

RESET ROLE;
SELECT * FROM finish();
ROLLBACK;
