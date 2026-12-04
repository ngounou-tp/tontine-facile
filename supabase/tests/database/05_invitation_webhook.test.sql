-- Déclenchement de l'e-mail d'invitation par la base (pg_net + Vault) :
-- rien ne part tant que le Vault n'est pas configuré, puis une requête par
-- invitation, authentifiée par le secret partagé.
begin;
select plan(9);

select trigger_is('public', 'group_invitations', 'group_invitations_send_email',
  'private', 'notify_invitation_email', 'chaque invitation passe par le déclencheur');
select is_definer('private', 'notify_invitation_email', array[]::name[],
  'le déclencheur lit le Vault avec les droits du propriétaire, pas ceux du bureau');

select tests.create_user('adele@example.com') as adele \gset

select tests.authenticate_as(:'adele');
select public.create_tontine('Tontine des Dames', 'Adèle Tchoumi',
  '{"amount_per_name": 25000, "names_count": 2, "first_due_date": "2026-11-01",
    "periodicity": {"type": "tousLesNJours", "jours": 7},
    "penalty_rule": "aucune", "grace_days": 0, "shares_mode": "FIXED_AMOUNT"}'::jsonb) as g1 \gset

-- Requêtes de ce test seulement : la file `net.http_request_queue` du
-- projet en ligne peut contenir d'autres requêtes en attente.
create temporary view requetes_du_test as
  select * from net.http_request_queue
  where convert_from(body, 'UTF8')::jsonb -> 'record' ->> 'group_id' = :'g1';

-- ------------------------------------------------ Vault pas encore configuré
-- Le projet de développement a sans doute déjà ses secrets : on les retire le
-- temps du test (la transaction est annulée à la fin, ils reviennent).
select tests.clear_authentication();
delete from vault.secrets where name in ('invitation_webhook_url', 'invitation_webhook_secret');
select tests.authenticate_as(:'adele');
select lives_ok(
  format('select public.invite_member(%L, %L, %L)', :'g1', 'Bruno Ekotto', 'bruno@example.com'),
  'sans configuration, l''invitation est créée quand même'
);
select tests.clear_authentication();
select is((select count(*)::integer from requetes_du_test), 0,
  'et aucune requête ne part');

-- ------------------------------------------------------- Vault configuré
select vault.create_secret('https://exemple.supabase.co/functions/v1/send-invitation-email', 'invitation_webhook_url');
select vault.create_secret('secret-de-test', 'invitation_webhook_secret');

select tests.authenticate_as(:'adele');
select code as code_dina from public.invite_member(:'g1', 'Dina Mbarga', 'dina@example.com') \gset
select tests.clear_authentication();

select is((select count(*)::integer from requetes_du_test), 1,
  'une invitation, une requête');
select is((select url from requetes_du_test),
  'https://exemple.supabase.co/functions/v1/send-invitation-email',
  'vers l''adresse de la fonction lue dans le Vault');
select is((select headers ->> 'x-webhook-secret' from requetes_du_test), 'secret-de-test',
  'avec le secret partagé du Vault');
select is((select convert_from(body, 'UTF8')::jsonb ->> 'type' from requetes_du_test)
    || '/' || (select convert_from(body, 'UTF8')::jsonb ->> 'table' from requetes_du_test),
  'INSERT/group_invitations', 'au format d''un Database Webhook');
select is((select convert_from(body, 'UTF8')::jsonb -> 'record' ->> 'code' from requetes_du_test),
  :'code_dina', 'avec le code de la nouvelle invitation');

select * from finish();
rollback;
