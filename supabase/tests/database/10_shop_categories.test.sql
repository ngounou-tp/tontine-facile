-- Boutiques multi-catégories : la liste à l'ouverture, la catégorie
-- principale tenue d'accord, la modification réservée au bureau, la
-- catégorie d'un produit et le marché qui renvoie toute la liste.
begin;
select plan(16);

select tests.create_user('mireille@example.com') as mireille \gset
select tests.create_user('chantal@example.com') as chantal \gset

-- ------------------------------------------------------------- ouverture
select tests.authenticate_as(:'mireille');
select public.create_shop(
  'Bazar Mireille', 'Mireille Ngo',
  '{"category": "electromenager", "categories": ["electromenager", "telephonie", "electromenager", "maison"],
    "town": "Douala", "neighborhood": " Akwa ", "contact_phone": "677123456"}'::jsonb
) as shop \gset

select is(
  (select categories from public.shop_profiles where group_id = :'shop'),
  array['electromenager', 'telephonie', 'maison'],
  'la liste est enregistrée, sans doublon, dans l''ordre'
);
select is((select category from public.shop_profiles where group_id = :'shop'), 'electromenager',
  'la catégorie principale est la première de la liste');
select is((select neighborhood from public.shop_profiles where group_id = :'shop'), 'Akwa',
  'le quartier est enregistré, nettoyé');

-- Ancien format (une seule catégorie) : la liste en est déduite.
select public.create_shop('Couture Mireille', 'Mireille Ngo',
  '{"category": "mode_beaute", "town": "Yaoundé", "contact_phone": "699000111"}'::jsonb) as couture \gset
select is((select categories from public.shop_profiles where group_id = :'couture'), array['mode_beaute'],
  'sans liste, la boutique a sa seule catégorie');

select throws_ok(
  $$select public.create_shop('Boutique X', 'Mireille Ngo',
    '{"categories": ["electromenager", "armes"], "town": "Douala", "contact_phone": "677123456"}'::jsonb)$$,
  '23514', null, 'une catégorie inconnue dans la liste est refusée'
);

-- ---------------------------------------------------------- modification
update public.shop_profiles set categories = array['maison', 'electromenager'] where group_id = :'shop';
select is((select category from public.shop_profiles where group_id = :'shop'), 'maison',
  'changer la liste change la catégorie principale');

-- Une ancienne version de l'app ne change que `category` : elle passe en tête.
update public.shop_profiles set category = 'telephonie' where group_id = :'shop';
select is((select categories from public.shop_profiles where group_id = :'shop'), array['telephonie', 'maison', 'electromenager'],
  'changer la seule catégorie principale la met en tête de liste');

select tests.authenticate_as(:'chantal');
update public.shop_profiles set categories = array['services'] where group_id = :'shop';
select tests.authenticate_as(:'mireille');
select is((select categories from public.shop_profiles where group_id = :'shop'), array['telephonie', 'maison', 'electromenager'],
  'une étrangère ne modifie pas les catégories');

-- ------------------------------------------------------ produit catégorisé
insert into public.shop_products (group_id, name, price, installments, periodicity, category)
values (:'shop', 'Smartphone 128 Go', 120000, 6, 'mensuelle', 'telephonie')
returning id as tel \gset
select is((select category from public.shop_products where id = :'tel'), 'telephonie',
  'un produit porte sa catégorie');

insert into public.shop_products (group_id, name, price, installments, periodicity)
values (:'shop', 'Ventilateur', 15000, 3, 'mensuelle')
returning id as ventilo \gset
select is((select category from public.shop_products where id = :'ventilo'), null,
  'la catégorie d''un produit est facultative');

select throws_ok(
  format($$update public.shop_products set category = 'armes' where id = %L$$, :'tel'),
  '23514', null, 'une catégorie de produit inconnue est refusée'
);

-- Fiche complète : disponibilité, garantie, livraison.
select is((select availability from public.shop_products where id = :'tel'), 'en_stock',
  'un produit est en stock par défaut');
update public.shop_products
  set availability = 'sur_commande', warranty_months = 12, delivery = 'Douala, sous 48 h'
  where id = :'tel';
select is(
  (select (availability, warranty_months, delivery)::text from public.shop_products where id = :'tel'),
  '(sur_commande,12,"Douala, sous 48 h")',
  'disponibilité, garantie et livraison sont modifiables par le bureau'
);
select throws_ok(
  format($$update public.shop_products set availability = 'bientot' where id = %L$$, :'tel'),
  '23514', null, 'une disponibilité inconnue est refusée'
);

-- ------------------------------------------------------------------ marché
update public.shop_profiles set listed = true where group_id = :'shop';
select tests.authenticate_as(:'chantal');
select is(
  (select categories from public.marketplace_shops() where group_id = :'shop'),
  array['telephonie', 'maison', 'electromenager'],
  'le marché renvoie toutes les catégories de la boutique'
);
select is((select category from public.marketplace_shops() where group_id = :'shop'), 'telephonie',
  'et sa catégorie principale');

select tests.clear_authentication();
select * from finish();
rollback;
