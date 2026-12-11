BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SET LOCAL search_path = public, extensions;
SELECT plan(20);

SELECT set_config('capiz_connect.operator_change_record', 'content-suggestion-fixtures', true);
INSERT INTO auth.users (id) VALUES
    ('20000000-0000-0000-0000-000000000001'),
    ('20000000-0000-0000-0000-000000000002'),
    ('20000000-0000-0000-0000-000000000003'),
    ('20000000-0000-0000-0000-000000000004');
INSERT INTO public.user_role_assignments (user_id, role_code)
VALUES ('20000000-0000-0000-0000-000000000001', 'super_admin');
SELECT set_config('capiz_connect.operator_change_record', '', true);

SET LOCAL ROLE anon;
SELECT throws_ok($$SELECT public.submit_content_suggestion('explore', 'add', NULL, 'Test place', 'A sufficiently detailed suggestion', NULL)$$,
    '42501', NULL, 'anonymous users cannot submit remotely');
RESET ROLE;

SELECT set_config('request.jwt.claim.sub', '20000000-0000-0000-0000-000000000002', true);
SELECT set_config('request.jwt.claims', '{"sub":"20000000-0000-0000-0000-000000000002"}', true);
SET LOCAL ROLE authenticated;
CREATE TEMP TABLE fixture_ids ON COMMIT DROP AS
SELECT public.submit_content_suggestion('explore', 'add', NULL, 'Roxas Test Shop', 'Please review this public shop addition.', 'https://example.com/shop') AS explore_id;
SELECT ok((SELECT count(*) FROM public.content_suggestions) = 1,
    'submitter can read their own suggestion');
SELECT is((SELECT status FROM public.content_suggestions), 'pending',
    'new suggestions start pending');
SELECT throws_ok($$INSERT INTO public.content_suggestions (module, action, target_name, details)
    VALUES ('general', 'add', 'Bypass', 'Direct table writes must fail')$$,
    '42501', NULL, 'direct table insertion has no authenticated grant');
SELECT throws_ok($$SELECT public.submit_content_suggestion('explore', 'add', NULL, 'Bad source', 'This suggestion has an unsafe source.', 'http://example.com')$$,
    '23514', NULL, 'non-HTTPS evidence is rejected');
SELECT throws_ok($$SELECT public.publish_content_suggestion((SELECT explore_id FROM fixture_ids), 'roxas-test-shop', '{"id":"roxas-test-shop"}'::jsonb, NULL)$$,
    '42501', NULL, 'ordinary users cannot publish');
RESET ROLE;

SELECT set_config('request.jwt.claim.sub', '20000000-0000-0000-0000-000000000003', true);
SELECT set_config('request.jwt.claims', '{"sub":"20000000-0000-0000-0000-000000000003"}', true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM public.content_suggestions) = 0,
    'another user cannot read the submitter suggestion');
RESET ROLE;

SELECT set_config('request.jwt.claim.sub', '20000000-0000-0000-0000-000000000001', true);
SELECT set_config('request.jwt.claims', '{"sub":"20000000-0000-0000-0000-000000000001"}', true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM public.content_suggestions) = 1,
    'super_admin can read the review inbox');
SELECT throws_ok($$SELECT public.publish_content_suggestion((SELECT explore_id FROM fixture_ids), 'roxas-test-shop', '{"id":"roxas-test-shop","name":"Roxas Test Shop","areaId":"roxas-city","category":"shopping","summary":"Test","sourceTitle":"","sourceUrl":"https://example.com/shop","checkedOn":"2026-12-10"}'::jsonb, NULL)$$,
    '23514', NULL, 'incomplete common content is rejected before publication');
SELECT throws_ok($$SELECT public.publish_content_suggestion((SELECT explore_id FROM fixture_ids), 'outside-shop', '{"id":"outside-shop","name":"Outside Shop","areaId":"dao","category":"shopping","summary":"Outside scope","sourceTitle":"Official source","sourceUrl":"https://example.com/shop","checkedOn":"2026-12-10"}'::jsonb, NULL)$$,
    '23514', NULL, 'shopping outside Roxas City is rejected');
SELECT lives_ok($$SELECT public.publish_content_suggestion((SELECT explore_id FROM fixture_ids), 'roxas-test-shop', '{"id":"roxas-test-shop","name":"Roxas Test Shop","areaId":"roxas-city","category":"shopping","summary":"Reviewed public shop","sourceTitle":"Official source","sourceUrl":"https://example.com/shop","checkedOn":"2026-12-10"}'::jsonb, 'Reviewed')$$,
    'super_admin can atomically publish valid content');
SELECT is((SELECT status FROM public.content_suggestions), 'approved',
    'publication marks the suggestion approved');
SELECT ok((SELECT count(*) FROM public.published_content WHERE content_key = 'roxas-test-shop') = 1,
    'publication inserts the public content feed row');
SELECT ok((SELECT count(*) FROM public.content_review_events WHERE action = 'content.publish') = 1,
    'publication writes an audit event');
SELECT throws_ok($$SELECT public.publish_content_suggestion((SELECT explore_id FROM fixture_ids), 'roxas-test-shop', '{"id":"roxas-test-shop"}'::jsonb, NULL)$$,
    'P0002', NULL, 'reviewed suggestions cannot be published twice');
RESET ROLE;

SET LOCAL ROLE anon;
SELECT ok((SELECT count(*) FROM public.published_content) = 1,
    'published content is publicly readable');
SELECT throws_ok($$SELECT * FROM public.content_suggestions$$,
    '42501', NULL, 'anonymous users have no suggestion table grant');
RESET ROLE;

SELECT set_config('request.jwt.claim.sub', '20000000-0000-0000-0000-000000000002', true);
SELECT set_config('request.jwt.claims', '{"sub":"20000000-0000-0000-0000-000000000002"}', true);
SET LOCAL ROLE authenticated;
CREATE TEMP TABLE reject_fixture ON COMMIT DROP AS
SELECT public.submit_content_suggestion('general', 'add', NULL, 'General idea', 'A general idea that cannot become structured content.', NULL) AS id;
RESET ROLE;

SELECT set_config('request.jwt.claim.sub', '20000000-0000-0000-0000-000000000001', true);
SELECT set_config('request.jwt.claims', '{"sub":"20000000-0000-0000-0000-000000000001"}', true);
SET LOCAL ROLE authenticated;
SELECT lives_ok($$SELECT public.reject_content_suggestion((SELECT id FROM reject_fixture), 'Not enough public evidence')$$,
    'super_admin can reject a pending suggestion');
SELECT is((SELECT status FROM public.content_suggestions WHERE id = (SELECT id FROM reject_fixture)), 'rejected',
    'rejection persists its reviewed status');
RESET ROLE;

SELECT set_config('request.jwt.claim.sub', '20000000-0000-0000-0000-000000000004', true);
SELECT set_config('request.jwt.claims', '{"sub":"20000000-0000-0000-0000-000000000004"}', true);
SET LOCAL ROLE authenticated;
SELECT public.submit_content_suggestion('general', 'add', NULL, 'Rate one', 'Rate limit fixture number one.', NULL);
SELECT public.submit_content_suggestion('general', 'add', NULL, 'Rate two', 'Rate limit fixture number two.', NULL);
SELECT public.submit_content_suggestion('general', 'add', NULL, 'Rate three', 'Rate limit fixture number three.', NULL);
SELECT public.submit_content_suggestion('general', 'add', NULL, 'Rate four', 'Rate limit fixture number four.', NULL);
SELECT public.submit_content_suggestion('general', 'add', NULL, 'Rate five', 'Rate limit fixture number five.', NULL);
SELECT throws_ok($$SELECT public.submit_content_suggestion('general', 'add', NULL, 'Rate six', 'Rate limit fixture number six.', NULL)$$,
    'P0001', NULL, 'sixth submission in one hour is rate limited');
RESET ROLE;

SELECT * FROM finish();
ROLLBACK;
