-- Marché : catalogue public, demande d'achat, accord de la boutique,
-- paiements hors application (preuve) et dans l'application (séquestre),
-- versement, remboursement, et garde-fous.
begin;
select plan(37);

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
insert into public.shop_products (group_id, name, price, installments, periodicity)
values (:'shop', 'Réfrigérateur 250 L', 120000, 6, 'mensuelle') returning id as frigo \gset
insert into public.shop_products (group_id, name, price, installments, periodicity)
values (:'shop', 'Télévision 43"', 90000, 3, 'mensuelle') returning id as tele \gset

-- ------------------------------------------------------------ catalogue
select tests.authenticate_as(:'bruno');
select is((select count(*)::integer from public.shop_products where group_id = :'shop'), 2,
  'un compte sans groupe voit les produits d''une boutique publiée');
select is((select products_count from public.marketplace_shops() where group_id = :'shop'), 2,
  'la boutique figure sur le marché avec ses produits');
select throws_ok(
  format('insert into public.shop_products (group_id, name, price, installments, periodicity) values (%L, %L, 1000, 1, %L)',
    :'shop', 'Faux', 'mensuelle'),
  '42501', null, 'un client ne peut pas ajouter de produit'
);
select is((select count(*)::integer from public.shop_payout_accounts where group_id = :'shop'), 0,
  'le marché ne révèle pas le compte de versement');

select tests.authenticate_as(:'mireille');
update public.shop_profiles set listed = false where group_id = :'shop';
select tests.authenticate_as(:'bruno');
select is((select count(*)::integer from public.shop_products where group_id = :'shop'), 0,
  'une boutique retirée du marché n''est plus visible');
select tests.authenticate_as(:'mireille');
update public.shop_profiles set listed = true where group_id = :'shop';

select throws_ok(
  format('select public.request_purchase(%L, %L, %L)', :'frigo', 'Mireille Ngo', '677123456'),
  '22023', 'own_shop', 'on n''achète pas dans sa propre boutique'
);

-- -------------------------------------------------------------- demande
select tests.authenticate_as(:'bruno');
select throws_ok(
  format('select public.request_purchase(%L, %L, %L)', :'frigo', 'Bruno Ekotto', '699000111'),
  '22023', 'terms_required', 'le client doit accepter les conditions du plan'
);
select public.request_purchase(:'frigo', 'Bruno Ekotto', '699000111', 'Livraison à Bonamoussadi ?', true) as commande \gset
select is(
  (select status || ':' || total_amount || ':' || installments from public.shop_orders where id = :'commande'),
  'enAttente:120000:6', 'la demande fige le prix et l''échéancier du produit'
);
select throws_ok(
  format('select public.request_purchase(%L, %L, %L, null, true)', :'frigo', 'Bruno Ekotto', '699000111'),
  '23505', 'order_already_open', 'une seule demande ouverte par produit'
);
select throws_ok(
  format('select public.respond_purchase_request(%L, true)', :'commande'),
  '42501', 'forbidden', 'le client ne valide pas sa propre demande'
);

select tests.authenticate_as(:'chantal');
select is((select count(*)::integer from public.shop_orders where id = :'commande'), 0,
  'une étrangère ne voit pas la commande');
select throws_ok(
  format('select public.respond_purchase_request(%L, true)', :'commande'),
  '42501', 'forbidden', 'une étrangère ne peut pas l''accepter'
);

select tests.authenticate_as(:'mireille');
select is((select customer_name from public.shop_orders where id = :'commande'), 'Bruno Ekotto',
  'la boutique voit la demande reçue');
select throws_ok(
  format('select public.respond_purchase_request(%L, false)', :'commande'),
  '22023', 'reason_required', 'un refus doit être motivé'
);
select lives_ok(format('select public.respond_purchase_request(%L, true)', :'commande'),
  'la boutique accepte la demande');
select is((select status from public.shop_orders where id = :'commande'), 'enCours',
  'la commande est en cours de paiement');

-- --------------------------------------------- paiement hors application
select tests.authenticate_as(:'bruno');
select throws_ok(
  format('insert into public.shop_order_payments (order_id, group_id, amount, method, status, proof_path) values (%L, %L, 1000, %L, %L, %L)',
    :'commande', :'shop', 'horsApplication', 'confirme', :'commande' || '/x.jpg'),
  '42501', null, 'aucun paiement ne s''écrit directement'
);
select throws_ok(
  format('select public.escrow_record_payment(gen_random_uuid(), %L)', 'FAUX'),
  '42501', null, 'un client ne peut pas inscrire un paiement en séquestre'
);

select tests.authenticate_as(:'chantal');
select throws_ok(
  format('insert into storage.objects (bucket_id, name) values (%L, %L)', 'order-proofs', :'commande' || '/intrus.jpg'),
  '42501', null, 'une étrangère ne dépose pas de preuve sur la commande'
);
select tests.authenticate_as(:'bruno');
select lives_ok(
  format('insert into storage.objects (bucket_id, name) values (%L, %L)', 'order-proofs', :'commande' || '/recu1.jpg'),
  'le client dépose sa preuve'
);
select throws_ok(
  format('select public.declare_order_payment(%L, 130000, current_date, %L)', :'commande', :'commande' || '/recu1.jpg'),
  '22023', 'amount_exceeds_remaining', 'on ne déclare pas plus que le reste dû'
);
select throws_ok(
  format('select public.declare_order_payment(%L, 20000, current_date, %L)', :'commande', :'commande' || '/absent.jpg'),
  '22023', 'proof_required', 'la preuve doit avoir été déposée'
);
select public.declare_order_payment(:'commande', 40000, current_date, :'commande' || '/recu1.jpg') as declaration \gset
select throws_ok(
  format('select public.declare_order_payment(%L, 80001, current_date, %L)', :'commande', :'commande' || '/recu1.jpg'),
  '22023', 'amount_exceeds_remaining', 'un montant déclaré en attente est réservé'
);

select tests.authenticate_as(:'mireille');
select throws_ok(
  format('select public.review_order_payment(%L, false)', :'declaration'),
  '22023', 'reason_required', 'une contestation doit être motivée'
);
select lives_ok(format('select public.review_order_payment(%L, true)', :'declaration'),
  'la boutique confirme le paiement déclaré');

-- -------------------------------------------- paiement dans l'application
select tests.authenticate_as_service_role();
select throws_ok(
  format('select * from public.escrow_open_intent(gen_random_uuid(), %L, %L, null, 1000, %L, %L)',
    :'commande', :'chantal', 'mtn', '699000111'),
  '42501', 'forbidden', 'seul le client paie sa commande'
);
select gen_random_uuid() as cle1 \gset
select is(
  (select intent_status from public.escrow_open_intent(:'cle1', :'commande', :'bruno', null, 80000, 'mtn', '699000111')),
  'nouveau', 'l''intention est ouverte avant l''appel au fournisseur'
);
select public.escrow_record_payment(:'cle1', 'SIM-1') as encaissement \gset
select is((select status from public.shop_orders where id = :'commande'), 'soldee',
  'payée en entier, la commande est soldée');

select tests.authenticate_as(:'bruno');
select is((select count(*)::integer from public.shop_order_payments where order_id = :'commande'), 2,
  'le client suit ses paiements');

-- ------------------------------------------------------------- versement
select tests.authenticate_as(:'mireille');
select lives_ok(format('select public.mark_order_handed_over(%L)', :'commande'), 'la boutique signale la remise');
select tests.authenticate_as_service_role();
select throws_ok(
  format('select * from public.escrow_prepare_release(%L, %L)', :'commande', :'mireille'),
  '22023', 'release_not_yet_allowed', 'la boutique attend 7 jours la confirmation du client'
);
select is((select amount from public.escrow_prepare_release(:'commande', :'bruno')), 80000::bigint,
  'le client confirme : seul le séquestre est à verser');
select public.escrow_settle_release(:'commande', :'bruno', 'PAYOUT-1');
select is(
  (select o.status || ':' || p.status from public.shop_orders o join public.shop_order_payments p on p.order_id = o.id
   where o.id = :'commande' and p.method = 'application'),
  'livree:verse', 'commande livrée, séquestre versé à la boutique'
);

-- --------------------------------------------- annulation et remboursement
select tests.authenticate_as(:'bruno');
select public.request_purchase(:'tele', 'Bruno Ekotto', '699000111', null, true) as commande2 \gset
select tests.authenticate_as(:'mireille');
select public.respond_purchase_request(:'commande2', true);
select tests.authenticate_as_service_role();
select gen_random_uuid() as cle2 \gset
select * from public.escrow_open_intent(:'cle2', :'commande2', :'bruno', null, 30000, 'orange', '699000111');
select public.escrow_record_payment(:'cle2', 'SIM-2');
select throws_ok(
  format('select * from public.escrow_prepare_refund(%L, %L)', :'commande2', :'bruno'),
  '42501', 'forbidden', 'seule la boutique annule une commande acceptée'
);
select is((select count(*)::integer from public.escrow_prepare_refund(:'commande2', :'mireille')), 1,
  'le séquestre à rembourser est listé');

select tests.authenticate_as(:'bruno');
select throws_ok('select public.delete_my_account()', '55000', 'open_orders',
  'pas de suppression de compte avec un achat en cours');

select tests.authenticate_as_service_role();
select public.escrow_settle_refund(:'commande2', :'mireille', 'Rupture de stock',
  jsonb_build_array(jsonb_build_object(
    'payment_id', (select id from public.shop_order_payments where order_id = :'commande2'),
    'reference', 'REFUND-1')));
select is(
  (select o.status || ':' || p.status from public.shop_orders o join public.shop_order_payments p on p.order_id = o.id
   where o.id = :'commande2'),
  'annulee:rembourse', 'annulée par la boutique, le client est remboursé'
);

select * from finish();
rollback;
