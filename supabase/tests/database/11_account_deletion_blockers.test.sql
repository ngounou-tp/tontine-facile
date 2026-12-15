-- Ce qui empêche la suppression d'un compte : la même règle pour l'écran
-- Réglages (qui n'affiche l'option que si rien ne s'y oppose) et pour
-- `delete_my_account()`.
begin;
select plan(7);

select tests.create_user('adele@example.com') as adele \gset
select tests.create_user('bruno@example.com') as bruno \gset

select tests.authenticate_as(:'adele');
select public.create_tontine('Tontine des Dames', 'Adèle Tchoumi',
  '{"amount_per_name": 25000, "names_count": 2, "first_due_date": "2026-11-01",
    "periodicity": {"type": "tousLesNJours", "jours": 7},
    "penalty_rule": "aucune", "grace_days": 0, "shares_mode": "FIXED_AMOUNT"}'::jsonb) as g1 \gset

-- Seule dans son groupe : rien ne l'empêche de partir.
select is(public.my_account_deletion_blockers(), '{}'::text[], 'seule dans son groupe : aucun obstacle');

select code as code_bruno from public.invite_member(:'g1', 'Bruno Ekotto', 'bruno@example.com', '+237690000001') \gset
select tests.authenticate_as(:'bruno');
select public.claim_invitation(:'code_bruno');
select is(public.my_account_deletion_blockers(), '{}'::text[], 'un simple membre peut supprimer son compte');

-- Bruno a rejoint : Adèle, seule propriétaire, doit d'abord transmettre.
select tests.authenticate_as(:'adele');
select is(public.my_account_deletion_blockers(), '{transfer_ownership_required}'::text[],
  'propriétaire unique d''un groupe où d''autres ont un compte');
select throws_ok('select public.delete_my_account()', '55000', 'transfer_ownership_required',
  'la suppression applique la même règle');

-- Une seconde propriétaire active lève l'obstacle.
select tests.clear_authentication();
update public.group_members set roles = roles || array['owner']::public.member_role[]
  where group_id = :'g1' and user_id = :'bruno';
select tests.authenticate_as(:'adele');
select is(public.my_account_deletion_blockers(), '{}'::text[], 'avec une autre propriétaire, plus d''obstacle');

-- Réservé aux comptes connectés ; la règle elle-même n'est pas exposée.
select tests.authenticate_as_anon();
select throws_ok('select public.my_account_deletion_blockers()', '42501', null, 'réservé aux comptes connectés');
select tests.authenticate_as(:'adele');
select throws_ok(format('select private.account_deletion_blockers(%L)', :'bruno'), '42501', null,
  'personne ne consulte les obstacles d''un autre compte');

select * from finish();
rollback;
