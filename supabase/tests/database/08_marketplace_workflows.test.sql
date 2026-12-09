-- Marché, parcours complets : vente créée par la boutique et lien de
-- paiement (client sans l'application), espèces avec reçu numéroté,
-- pénalités de retard (contestation, décision), rééchelonnement,
-- notifications et garde-fous.
begin;
select plan(44);

select tests.create_user('mireille@example.com') as mireille \gset
select tests.create_user('bruno@example.com') as bruno \gset
select tests.create_user('chantal@example.com') as chantal \gset

-- ----------------------------------------------------------- boutique
select tests.authenticate_as(:'mireille');
select public.create_shop(
  'Électro Mireille', 'Mireille Ngo',
  '{"category": "electromenager", "town": "Douala", "contact_phone": "677123456"}'::jsonb,
  '{"operator": "mtn", "phone": "677123456", "holder_name": "Mireille Ngo"}'::jsonb
) as shop \gset

select throws_ok(
  format('insert into public.shop_products (group_id, name, price, deposit, installments, periodicity) values (%L, %L, 10000, 9000, 4, %L)',
    :'shop', 'Trop découpé', 'mensuelle'),
  '23514', null, 'une échéance ne descend pas sous 500 FCFA'
);
insert into public.shop_products (
  group_id, name, price, deposit, installments, periodicity, late_fee, grace_days,
  cancellation_policy, cancellation_fee_percent
) values (
  :'shop', 'Congélateur 200 L', 60000, 20000, 4, 'mensuelle', 1000, 2, 'remboursementMoinsFrais', 10
) returning id as congel \gset

-- ------------------------------------------------- vente de la boutique
select tests.authenticate_as(:'bruno');
select throws_ok(
  format('select public.create_shop_sale(%L, %L, %L)', :'congel', 'Bruno Ekotto', '699000111'),
  '42501', null, 'seule la boutique crée une vente pour un client'
);

select tests.authenticate_as(:'mireille');
select public.create_shop_sale(:'congel', 'Bruno Ekotto', '699000111', 'Livré samedi') as vente \gset
select is(
  (select status || ':' || origin || ':' || deposit || ':' || late_fee from public.shop_orders where id = :'vente'),
  'enAttente:boutique:20000:1000', 'la vente fige les conditions du produit et attend le client'
);
select public.share_payment_link(:'vente') as jeton \gset
select ok(:'jeton' ~ '^[0-9a-f]{64}$', 'le lien porte un jeton aléatoire de 64 caractères');
select is(public.share_payment_link(:'vente'), :'jeton', 'le jeton est stable');
select throws_ok(
  format('select public.record_cash_payment(%L, 5000, current_date)', :'vente'),
  '22023', 'order_not_active', 'pas d''encaissement avant l''accord du client'
);

-- ------------------------------------------------- lien, sans compte
select tests.authenticate_as_anon();
select is((public.link_order(:'jeton') ->> 'status'), 'enAttente', 'le lien montre la vente sans compte');
select is((public.link_order(:'jeton') ->> 'deposit')::bigint, 20000::bigint, 'avec ses conditions');
select throws_ok(
  format('select public.link_order(%L)', repeat('a', 64)),
  '22023', 'order_not_found', 'un jeton inconnu ne révèle rien'
);
select throws_ok(
  format('select public.record_cash_payment(%L, 5000, current_date)', :'vente'),
  '42501', null, 'un visiteur n''appelle pas les fonctions de la boutique'
);
select lives_ok(format('select public.link_accept(%L)', :'jeton'), 'le client accepte depuis le lien');
select is(jsonb_array_length(public.link_order(:'jeton') -> 'schedule'), 5, 'le plan démarre : acompte + 4 échéances');
select throws_ok(
  format('select public.link_accept(%L)', :'jeton'),
  '22023', 'order_not_pending', 'on n''accepte qu''une fois'
);

select tests.authenticate_as(:'mireille');
select is(
  (select status from public.shop_orders where id = :'vente'), 'enCours', 'l''échéancier démarre'
);
select ok(
  (select terms_accepted_at is not null from public.shop_orders where id = :'vente'),
  'l''acceptation des conditions est horodatée'
);
select is(
  (select count(*)::integer from public.notifications where user_id = :'mireille' and kind = 'venteAcceptee'), 1,
  'la boutique est prévenue de l''accord'
);

-- ------------------------------------------------------------ espèces
select throws_ok(
  format('select public.record_cash_payment(%L, 60001, current_date)', :'vente'),
  '22023', 'amount_exceeds_remaining', 'pas plus que le reste dû'
);
select throws_ok(
  format('select public.record_cash_payment(%L, 5000, (now() at time zone %L)::date + 1)', :'vente', 'Africa/Douala'),
  '22023', 'invalid_payment_date', 'pas de paiement daté dans le futur'
);
select public.record_cash_payment(:'vente', 20000, (now() at time zone 'Africa/Douala')::date, 'Acompte') as especes \gset
select is(
  (select method || ':' || status || ':' || receipt_number from public.shop_order_payments where id = :'especes'),
  'especes:confirme:1', 'les espèces sont acquises avec le reçu n° 1'
);

-- ------------------------------------------- rattachement au compte
select tests.authenticate_as(:'bruno');
select is((select count(*)::integer from public.shop_orders where id = :'vente'), 0,
  'avant le rattachement, le client connecté ne voit pas la vente');
select is(public.claim_order(:'jeton'), :'vente'::uuid, 'le client rattache la vente à son compte');
select is((select count(*)::integer from public.shop_order_payments where order_id = :'vente'), 1,
  'il retrouve ses paiements');

select tests.authenticate_as(:'chantal');
select throws_ok(
  format('select public.claim_order(%L)', :'jeton'),
  '42501', 'forbidden', 'un lien déjà rattaché ne change pas de titulaire'
);

-- ------------------------------------------------- pénalités de retard
select tests.clear_authentication();
update public.shop_orders
set first_due_date = (now() at time zone 'Africa/Douala')::date - 45
where id = :'vente';
select is(private.apply_late_fees(), 1, 'une pénalité pour l''échéance dépassée au-delà du délai de grâce');
select is(private.apply_late_fees(), 0, 'jamais deux fois pour la même échéance');
select id as penalite from public.shop_order_fees where order_id = :'vente' \gset

select tests.authenticate_as(:'bruno');
select is(
  (select count(*)::integer from public.notifications where user_id = :'bruno' and kind = 'penalite'), 1,
  'le client est prévenu de la pénalité'
);
select throws_ok(
  format('select public.contest_fee(%L, %L)', :'penalite', '  '),
  '22023', 'reason_required', 'une contestation est motivée'
);
select lives_ok(
  format('select public.contest_fee(%L, %L)', :'penalite', 'J''ai payé en main propre le 3'),
  'le client conteste la pénalité'
);

select tests.authenticate_as(:'chantal');
select throws_ok(
  format('select public.resolve_fee(%L, true)', :'penalite'),
  '42501', 'forbidden', 'une étrangère ne décide pas'
);

select tests.authenticate_as(:'mireille');
select throws_ok(
  format('select public.resolve_fee(%L, false)', :'penalite'),
  '22023', 'reason_required', 'maintenir une pénalité se justifie'
);
select lives_ok(format('select public.resolve_fee(%L, true, %L)', :'penalite', 'Vu, désolée'), 'la boutique lève la pénalité');
select is((select status from public.shop_order_fees where id = :'penalite'), 'annulee', 'la pénalité est levée');

-- ------------------------------------------------------ rééchelonnement
select throws_ok(
  format('select public.propose_reschedule(%L, 2, %L, (now() at time zone %L)::date - 1)', :'vente', 'mensuelle', 'Africa/Douala'),
  '22023', 'invalid_payment_date', 'un nouveau plan ne commence pas dans le passé'
);
select throws_ok(
  format('select public.propose_reschedule(%L, 60, %L, (now() at time zone %L)::date + 7)', :'vente', 'hebdomadaire', 'Africa/Douala'),
  '22023', 'invalid_plan', 'pas plus de 52 échéances'
);
select public.propose_reschedule(
  :'vente', 2, 'mensuelle', (now() at time zone 'Africa/Douala')::date + 7, 'Après la fête'
) as plan \gset

select tests.authenticate_as(:'chantal');
select throws_ok(
  format('select public.respond_reschedule(%L, true)', :'plan'),
  '42501', 'forbidden', 'seul le client répond au nouveau plan'
);

select tests.authenticate_as(:'bruno');
select lives_ok(format('select public.respond_reschedule(%L, true)', :'plan'), 'le client accepte le nouveau plan');
select is(
  (select installments || ':' || schedule_base from public.shop_orders where id = :'vente'),
  '2:20000', 'le reste dû est réparti sur le nouveau plan, à partir de ce qui est payé'
);

select tests.authenticate_as_anon();
select throws_ok(
  format('select public.link_respond_reschedule(%L, %L, false)', :'jeton', :'plan'),
  '22023', 'reschedule_not_pending', 'une proposition tranchée ne se rouvre pas'
);

-- ------------------------------------------------------------- solde
select tests.authenticate_as(:'mireille');
select public.record_cash_payment(:'vente', 40000, (now() at time zone 'Africa/Douala')::date) as solde \gset
select is((select status from public.shop_orders where id = :'vente'), 'soldee', 'le dernier paiement solde la commande');
select is((select receipt_number from public.shop_order_payments where id = :'solde'), 2, 'reçu suivant : n° 2');
select throws_ok(
  format('select public.cancel_shop_sale(%L)', :'vente'),
  '22023', 'order_not_pending', 'une vente acceptée ne se retire plus'
);

-- ------------------------------------------------ séquestre et boîte
select tests.authenticate_as(:'bruno');
select throws_ok(
  format('select public.escrow_prepare_abandon(%L, %L)', :'vente', :'bruno'),
  '42501', null, 'le séquestre reste réservé au rôle service'
);
select public.mark_notifications_read();
select is(
  (select count(*)::integer from public.notifications where read_at is null), 0,
  'le client marque toute sa boîte comme lue'
);

select tests.authenticate_as(:'chantal');
select is((select count(*)::integer from public.notifications), 0, 'personne ne lit les notifications des autres');

select * from finish();
rollback;
