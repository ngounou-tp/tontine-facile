-- Tontine par Mobile Money : cotisation dans l'application (rôle service,
-- idempotente, plafonnée à la part due), numéro de versement saisi par le
-- membre seul, cagnotte et versement avec deux validations.
begin;
select plan(29);

select tests.create_user('adele@example.com') as adele \gset
select tests.create_user('bruno@example.com') as bruno \gset
select tests.create_user('chantal@example.com') as chantal \gset

-- Adèle (bureau) ; Bruno (membre), bénéficiaire du premier tour.
select tests.authenticate_as(:'adele');
select public.create_tontine(
  'Tontine Mobile', 'Adèle Tchoumi',
  '{"amount_per_name": 25000, "names_count": 2, "first_due_date": "2026-11-01",
    "periodicity": {"type": "tousLesNJours", "jours": 7},
    "penalty_rule": "aucune", "grace_days": 0, "shares_mode": "FIXED_AMOUNT"}'::jsonb
) as g1 \gset
select id as m_adele from public.group_members where group_id = :'g1' and user_id = :'adele' \gset
select code as code_bruno, member_id as m_bruno
  from public.invite_member(:'g1', 'Bruno Ekotto', 'bruno@example.com') \gset
select tests.authenticate_as(:'bruno');
select public.claim_invitation(:'code_bruno');

select tests.authenticate_as(:'adele');
select public.save_tontine_name(:'g1', null, 1, 'Nom 1',
  format('[{"member_id": "%s", "fraction": 1}]', :'m_bruno')::jsonb) as n1 \gset
select public.save_tontine_name(:'g1', null, 2, 'Nom 2',
  format('[{"member_id": "%s", "fraction": 1}]', :'m_adele')::jsonb) as n2 \gset
insert into public.tontine_turns (group_id, name_id, position, planned_date, status) values
  (:'g1', :'n1', 1, '2026-11-01', 'enCours'),
  (:'g1', :'n2', 2, '2026-11-08', 'aVenir');
select id as t1 from public.tontine_turns where group_id = :'g1' and position = 1 \gset

-- ------------------------------------------------ garde-fous d'écriture
select throws_ok(
  format($q$insert into public.tontine_contributions (group_id, turn_id, name_id, member_id, amount_due, amount_paid,
              payment_date, origin, status, author_id, method, provider_reference, idempotency_key)
            values (%L, %L, %L, %L, 25000, 25000, '2026-11-01', 'membre', 'validee', %L, 'application', 'FAUX', gen_random_uuid())$q$,
    :'g1', :'t1', :'n1', :'m_bruno', :'adele'),
  '42501', null, 'le bureau ne peut pas inscrire une cotisation « payée dans l''application »'
);
select tests.authenticate_as(:'bruno');
select throws_ok(
  format('select * from public.tontine_open_intent(gen_random_uuid(), %L, %L, %L, 1000, %L, %L)',
    :'t1', :'n1', :'bruno', 'mtn', '677000001'),
  '42501', null, 'un membre n''ouvre pas lui-même une intention de paiement'
);

-- --------------------------------------------- cotisation (rôle service)
select tests.authenticate_as_service_role();
select throws_ok(
  format('select * from public.tontine_open_intent(gen_random_uuid(), %L, %L, %L, 30000, %L, %L)',
    :'t1', :'n1', :'bruno', 'mtn', '677000001'),
  '22023', 'amount_exceeds_remaining', 'pas plus que la part due'
);
select throws_ok(
  format('select * from public.tontine_open_intent(gen_random_uuid(), %L, %L, %L, 1000, %L, %L)',
    :'t1', :'n1', :'chantal', 'mtn', '677000001'),
  '42501', 'forbidden', 'une étrangère ne cotise pas pour le nom'
);
select throws_ok(
  format('select * from public.tontine_open_intent(gen_random_uuid(), %L, %L, %L, 1000, %L, %L)',
    :'t1', :'n1', :'bruno', 'wave', '677000001'),
  '22023', 'invalid_operator', 'opérateur inconnu refusé'
);
select gen_random_uuid() as cle1 \gset
select is(
  (select intent_status from public.tontine_open_intent(:'cle1', :'t1', :'n1', :'bruno', 15000, 'mtn', '677000001')),
  'nouveau', 'première ouverture : le fournisseur peut être sollicité'
);
select is(
  (select intent_status from public.tontine_open_intent(:'cle1', :'t1', :'n1', :'bruno', 15000, 'mtn', '677000001')),
  'enCours', 'même clé rejouée : même intention, pas de second débit'
);
select throws_ok(
  format('select * from public.tontine_open_intent(gen_random_uuid(), %L, %L, %L, 15000, %L, %L)',
    :'t1', :'n1', :'bruno', 'mtn', '677000001'),
  '22023', 'amount_exceeds_remaining', 'un paiement en cours compte déjà dans la part'
);
select public.tontine_record_payment(:'cle1', 'MTN-REF-1') as c1 \gset
select is(
  (select row(amount_paid, status, method, provider_reference)::text from public.tontine_contributions where id = :'c1'),
  row(15000::bigint, 'validee'::text, 'application'::text, 'MTN-REF-1'::text)::text,
  'l''encaissement confirmé valide la cotisation d''office'
);
select is(public.tontine_record_payment(:'cle1', 'MTN-REF-1'), :'c1'::uuid, 'confirmation rejouée : même cotisation');

select tests.authenticate_as(:'adele');
select is(
  (select collected from public.tontine_pots(:'g1') where turn_id = :'t1'), 15000::bigint,
  'la cagnotte du tour compte l''encaissement'
);

-- ------------------------------------------------ numéro de versement
select throws_ok(
  format('update public.group_members set payout_phone = %L where id = %L', '699999999', :'m_bruno'),
  '42501', null, 'le bureau ne change pas le numéro de versement d''un membre'
);
select throws_ok(
  format('select public.request_turn_payout(%L)', :'t1'),
  '22023', 'payout_account_missing', 'pas de versement sans numéro du bénéficiaire'
);
select tests.authenticate_as(:'bruno');
select throws_ok(
  format('select public.set_my_payout_number(%L, %L, %L)', :'g1', 'wave', '677000001'),
  '22023', 'invalid_operator', 'opérateur inconnu refusé'
);
select lives_ok(
  format('select public.set_my_payout_number(%L, %L, %L)', :'g1', 'mtn', '677000001'),
  'le membre enregistre lui-même son numéro'
);
select throws_ok(
  format('select public.request_turn_payout(%L)', :'t1'),
  '42501', 'forbidden', 'un membre ne prépare pas de versement'
);

-- ---------------------------------------------------------- versement
select tests.authenticate_as(:'adele');
select is(public.request_turn_payout(:'t1'), 1, 'le bureau prépare le versement du bénéficiaire');
select id as v1 from public.tontine_payouts where turn_id = :'t1' \gset
select is(
  (select amount || ':' || status || ':' || phone from public.tontine_payouts where id = :'v1'),
  '15000:enAttente:677000001', 'au numéro du membre, pour la cagnotte encaissée'
);
select throws_ok(
  format('select public.request_turn_payout(%L)', :'t1'),
  '22023', 'pot_empty', 'la cagnotte en attente ne se verse pas deux fois'
);

select tests.authenticate_as(:'bruno');
select is(
  (select count(*)::integer from public.notifications where user_id = :'bruno' and kind = 'versementTontinePrepare'), 1,
  'le bénéficiaire est prévenu'
);
select throws_ok(
  format('select public.set_my_payout_number(%L, %L, %L)', :'g1', 'orange', '699000001'),
  '22023', 'payout_pending', 'le numéro est figé pendant un versement en attente'
);

select tests.authenticate_as(:'chantal');
select is((select count(*)::integer from public.tontine_payouts where group_id = :'g1'), 0,
  'une étrangère ne voit pas les versements');

select tests.authenticate_as_service_role();
select throws_ok(
  format('select * from public.tontine_prepare_payout(%L, %L)', :'v1', :'adele'),
  '42501', 'second_approval_required', 'celui qui prépare ne peut pas aussi approuver'
);
select throws_ok(
  format('select * from public.tontine_prepare_payout(%L, %L)', :'v1', :'chantal'),
  '42501', 'second_approval_required', 'une étrangère n''approuve pas'
);
select is(
  (select amount from public.tontine_prepare_payout(:'v1', :'bruno')), 15000::bigint,
  'le bénéficiaire peut approuver lui-même'
);
select lives_ok(
  format('select public.tontine_settle_payout(%L, %L, %L)', :'v1', :'bruno', 'MTN-OUT-1'),
  'l''envoi confirmé solde le versement'
);
select is(
  (select status from public.tontine_turns where id = :'t1'), 'remis',
  'plus rien en attente : le tour est remis'
);
select throws_ok(
  format('select public.tontine_settle_payout(%L, %L, %L)', :'v1', :'bruno', 'MTN-OUT-2'),
  '22023', 'payout_not_pending', 'un versement ne se solde qu''une fois'
);

select tests.authenticate_as(:'bruno');
select is(
  (select count(*)::integer from public.notifications where user_id = :'bruno' and kind = 'versementTontineEffectue'), 1,
  'le bénéficiaire est prévenu du versement'
);

select * from finish();
rollback;
