-- Transactional pgTAP test. Requires both phase 2 migrations, pgTAP, and SET ROLE privileges.
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SET LOCAL search_path = public, extensions;
SELECT plan(23);

SELECT set_config('request.jwt.claim.sub', '', true);
SELECT set_config('request.jwt.claims', '', true);
SELECT set_config('capiz_connect.operator_change_record', 'phase2-rls-fixtures', true);
SELECT set_config('capiz_connect.correlation_id', '', true);

INSERT INTO auth.users (id) VALUES
    ('10000000-0000-0000-0000-000000000001'),
    ('10000000-0000-0000-0000-000000000002'),
    ('10000000-0000-0000-0000-000000000003'),
    ('10000000-0000-0000-0000-000000000004'),
    ('10000000-0000-0000-0000-000000000005'),
    ('10000000-0000-0000-0000-000000000006');

INSERT INTO public.provinces (code, name) VALUES ('9999900000', 'Synthetic Capiz');
INSERT INTO public.municipalities (code, name) VALUES
    ('9999901000', 'Synthetic Municipality One'),
    ('9999902000', 'Synthetic Municipality Two');
INSERT INTO public.barangays (code, name) VALUES
    ('9999901001', 'Synthetic Barangay One'),
    ('9999902001', 'Synthetic Barangay Two');

INSERT INTO public.user_role_assignments (id, user_id, role_code, municipality_code, barangay_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'super_admin', NULL, NULL),
    ('aaaaaaaa-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000002', 'directory_admin', NULL, NULL),
    ('aaaaaaaa-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000003', 'directory_admin', '9999901000', NULL),
    ('aaaaaaaa-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000004', 'directory_admin', '9999901000', '9999901001'),
    ('aaaaaaaa-0000-0000-0000-000000000005', '10000000-0000-0000-0000-000000000005', 'directory_admin', '9999901000', NULL);
UPDATE public.user_role_assignments
SET revoked_at = now()
WHERE id = 'aaaaaaaa-0000-0000-0000-000000000005';

SELECT set_config('capiz_connect.operator_change_record', '', true);
SET LOCAL ROLE anon;

SELECT is((SELECT count(*) FROM public.provinces WHERE code = '9999900000'), 1::bigint,
    'anon can read public provinces');
SELECT is((SELECT count(*) FROM public.municipalities WHERE code = '9999901000'), 1::bigint,
    'anon can read public municipalities');
SELECT is((SELECT count(*) FROM public.barangays WHERE code = '9999901001'), 1::bigint,
    'anon can read public barangays');
SELECT throws_ok('SELECT * FROM public.user_role_assignments', '42501', NULL,
    'anon has no assignment SELECT privilege');
SELECT throws_ok('SELECT * FROM public.audit_events', '42501', NULL,
    'anon has no audit SELECT privilege');
SELECT throws_ok($$INSERT INTO public.provinces (code, name) VALUES ('0700000000', 'Denied')$$,
    '42501', NULL, 'anon geography write is denied');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (user_id, role_code) VALUES ('10000000-0000-0000-0000-000000000006', 'directory_admin')$$,
    '42501', NULL, 'anon assignment write is denied');
SELECT throws_ok($$INSERT INTO public.audit_events (actor, action, target_type, target_id)
    VALUES (NULL, 'role.grant', 'user_role_assignment', 'aaaaaaaa-0000-0000-0000-000000000099')$$,
    '42501', NULL, 'anon audit write is denied');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000003', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000003"}', true);
SET LOCAL ROLE authenticated;

SELECT is((SELECT count(*) FROM public.user_role_assignments
    WHERE id = 'aaaaaaaa-0000-0000-0000-000000000003'), 1::bigint,
    'owner can read own assignment');
SELECT is((SELECT count(*) FROM public.user_role_assignments
    WHERE user_id <> '10000000-0000-0000-0000-000000000003'), 0::bigint,
    'owner cannot read other users assignments');
SELECT throws_ok('SELECT * FROM public.roles', '42501', NULL,
    'roles have no general client read');
SELECT throws_ok($$INSERT INTO public.provinces (code, name) VALUES ('0700000000', 'Denied')$$,
    '42501', NULL, 'authenticated geography write is denied');
SELECT throws_ok($$INSERT INTO public.user_role_assignments
    (user_id, role_code) VALUES ('10000000-0000-0000-0000-000000000006', 'directory_admin')$$,
    '42501', NULL, 'authenticated assignment INSERT is denied');
SELECT throws_ok($$UPDATE public.user_role_assignments SET revoked_at = now()
    WHERE id = 'aaaaaaaa-0000-0000-0000-000000000003'$$,
    '42501', NULL, 'authenticated assignment UPDATE is denied');
SELECT throws_ok($$DELETE FROM public.user_role_assignments
    WHERE id = 'aaaaaaaa-0000-0000-0000-000000000003'$$,
    '42501', NULL, 'authenticated assignment DELETE is denied');
SELECT throws_ok($$INSERT INTO public.audit_events (actor, action, target_type, target_id) VALUES
    ('10000000-0000-0000-0000-000000000003', 'role.grant', 'user_role_assignment',
     'aaaaaaaa-0000-0000-0000-000000000099')$$,
    '42501', NULL, 'authenticated audit INSERT is denied');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000006', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000006"}', true);
SET LOCAL ROLE authenticated;

SELECT is((SELECT count(*) FROM public.user_role_assignments
    WHERE id = 'aaaaaaaa-0000-0000-0000-000000000003'), 0::bigint,
    'other user cannot read the owner assignment');
SELECT is((SELECT count(*) FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000003'), 0::bigint,
    'ordinary authenticated user cannot read audit events');

RESET ROLE;
SELECT set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('request.jwt.claims', '{"sub":"10000000-0000-0000-0000-000000000001"}', true);
SET LOCAL ROLE authenticated;

SELECT is((SELECT count(*) FROM public.user_role_assignments
    WHERE user_id <> '10000000-0000-0000-0000-000000000001'), 0::bigint,
    'super_admin assignment read remains owner-only');
SELECT is((SELECT count(*) FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000001' AND action = 'role.grant'), 1::bigint,
    'global super_admin can read audit events');
SELECT throws_ok($$INSERT INTO public.user_role_assignments (id, user_id, role_code) VALUES
    ('aaaaaaaa-0000-0000-0000-000000000021', '10000000-0000-0000-0000-000000000006', 'directory_admin')$$,
    '42501', NULL, 'even super_admin has no client assignment INSERT grant');
SELECT throws_ok($$UPDATE public.audit_events SET correlation_id = 'denied'
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000001'$$,
    '42501', NULL, 'super_admin has no client audit UPDATE grant');
SELECT throws_ok($$DELETE FROM public.audit_events
    WHERE target_id = 'aaaaaaaa-0000-0000-0000-000000000001'$$,
    '42501', NULL, 'super_admin has no client audit DELETE grant');

RESET ROLE;
SELECT * FROM finish();
ROLLBACK;
