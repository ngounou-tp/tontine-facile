-- Boutiques : ouverture, profil lisible par les membres, compte de
-- versement réservé au bureau en lecture et au propriétaire en écriture.
begin;
select plan(18);

-- Comptes : Mireille (commerçante), Bruno (client), Théo (trésorier de la
-- boutique), Chantal (étrangère).
select tests.create_user('mireille@example.com') as mireille \gset
select tests.create_user('bruno@example.com') as bruno \gset
select tests.create_user('theo@example.com') as theo \gset
select tests.create_user('chantal@example.com') as chantal \gset

-- ---------------------------------------------------------------- ouverture
select tests.authenticate_as(:'mireille');
select public.create_shop(
  'Électro Mireille', 'Mireille Ngo',
  '{"category": "electromenager", "town": " Douala ", "contact_phone": "677123456",
    "description": "Frigos et téléviseurs, payables en plusieurs fois"}'::jsonb,
  '{"operator": "mtn", "phone": "677123456", "holder_name": "Mireille Ngo"}'::jsonb
) as shop \gset

select is((select kind::text from public.groups where id = :'shop'), 'commerce',
  'la boutique est un groupe commerce');
select is(
  (select roles from public.group_members where group_id = :'shop' and user_id = :'mireille'),
  array['owner', 'treasurer']::public.member_role[],
  'la commerçante est propriétaire et trésorière'
);
select is((select town from public.shop_profiles where group_id = :'shop'), 'Douala',
  'le profil est enregistré, ville nettoyée');
select is((select phone from public.shop_payout_accounts where group_id = :'shop'), '677123456',
  'le compte de versement est enregistré et lisible par la propriétaire');

-- Une boutique peut s'ouvrir sans versement, à compléter plus tard.
select lives_ok(
  $$select public.create_shop('Couture Mireille', 'Mireille Ngo',
    '{"category": "mode_beaute", "town": "Yaoundé", "contact_phone": "699000111"}'::jsonb)$$,
  'le compte de versement est facultatif à l''ouverture'
);

-- Refus explicites.
select throws_ok(
  $$select public.create_shop('Boutique X', 'Mireille Ngo',
    '{"category": "electromenager", "town": "Douala", "contact_phone": "+237 677 12 34 56"}'::jsonb)$$,
  '22023', 'invalid_phone', 'un numéro non normalisé est refusé'
);
select throws_ok(
  $$select public.create_shop('Boutique X', 'Mireille Ngo',
    '{"category": "armes", "town": "Douala", "contact_phone": "677123456"}'::jsonb)$$,
  '23514', null, 'une catégorie inconnue est refusée'
);

-- -------------------------------------------- membres : client et trésorier
select code as code_bruno from public.invite_member(:'shop', 'Bruno Ekotto', null, '699000111') \gset
select code as code_theo, member_id as m_theo
  from public.invite_member(:'shop', 'Théo Atangana', 'theo@example.com') \gset
select public.set_member_roles(:'m_theo', array['treasurer']::public.member_role[]);

select tests.authenticate_as(:'bruno');
select public.claim_invitation(:'code_bruno');
select tests.authenticate_as(:'theo');
select public.claim_invitation(:'code_theo');

-- ------------------------------------------------------------------ lecture
select tests.authenticate_as(:'bruno');
select is((select category from public.shop_profiles where group_id = :'shop'), 'electromenager',
  'un client lit le profil de la boutique');
select is((select count(*)::integer from public.shop_payout_accounts where group_id = :'shop'), 0,
  'un client ne voit pas le numéro de versement');

select tests.authenticate_as(:'chantal');
select is((select count(*)::integer from public.shop_profiles where group_id = :'shop'), 0,
  'une étrangère ne voit pas la boutique');

select tests.authenticate_as(:'theo');
select is((select count(*)::integer from public.shop_payout_accounts where group_id = :'shop'), 1,
  'le trésorier voit le compte de versement');

-- ----------------------------------------------------------- mise à jour profil
select tests.authenticate_as(:'theo');
update public.shop_profiles set description = 'Nouveautés chaque semaine' where group_id = :'shop';
select tests.authenticate_as(:'bruno');
update public.shop_profiles set description = 'Arnaque' where group_id = :'shop';
select is((select description from public.shop_profiles where group_id = :'shop'),
  'Nouveautés chaque semaine', 'le bureau complète le profil, un client ne peut pas');

-- ------------------------------------------------------------- versement
select tests.authenticate_as(:'theo');
select throws_ok(
  format('select public.set_shop_payout(%L, %L, %L, %L)', :'shop', 'orange', '691112233', 'Théo Atangana'),
  '42501', 'forbidden', 'un trésorier ne peut pas détourner les versements'
);
select throws_ok(
  format('insert into public.shop_payout_accounts (group_id, operator, phone, holder_name) values (%L, %L, %L, %L)',
    :'shop', 'orange', '691112233', 'Théo'),
  '42501', null, 'ni écrire le compte de versement directement'
);

select tests.authenticate_as(:'mireille');
select lives_ok(
  format('select public.set_shop_payout(%L, %L, %L, %L)', :'shop', 'orange', '655443322', 'Mireille Ngo'),
  'la propriétaire change son compte de versement'
);
select is(
  (select operator || ':' || phone from public.shop_payout_accounts where group_id = :'shop'),
  'orange:655443322', 'le nouveau compte remplace l''ancien'
);
select throws_ok(
  format('select public.set_shop_payout(%L, %L, %L, %L)', :'shop', 'orange', '12345', 'Mireille Ngo'),
  '22023', 'invalid_phone', 'un numéro invalide est refusé'
);

-- Une tontine n'a pas de compte de versement de boutique.
select public.create_tontine('Tontine des Dames', 'Mireille Ngo',
  '{"amount_per_name": 25000, "names_count": 2, "first_due_date": "2026-11-01",
    "periodicity": {"type": "tousLesNJours", "jours": 7},
    "penalty_rule": "aucune", "grace_days": 0, "shares_mode": "FIXED_AMOUNT"}'::jsonb) as tontine \gset
select throws_ok(
  format('select public.set_shop_payout(%L, %L, %L, %L)', :'tontine', 'mtn', '677123456', 'Mireille Ngo'),
  '22023', 'not_a_shop', 'le versement de boutique ne s''applique pas à une tontine'
);

select * from finish();
rollback;
