-- Une boutique vend dans plusieurs catégories ; un produit peut porter la
-- sienne.
--
-- * `shop_profiles.categories` : la liste des catégories de la boutique, la
--   première étant la principale. `category` reste la catégorie principale
--   (lue par les versions précédentes de l'app) : un déclencheur garde les
--   deux d'accord.
-- * `shop_products.category` : la catégorie du produit, facultative (à
--   défaut, celle de la boutique).
-- * Fiche produit plus complète : disponibilité (en stock / sur commande),
--   garantie (mois) et livraison (zones, délai) ; quartier de la boutique.

-- ---------------------------------------------------------------------------
-- Catégories de la boutique
-- ---------------------------------------------------------------------------

alter table public.shop_profiles add column categories text[] not null default '{}';

update public.shop_profiles set categories = array[category] where cardinality(categories) = 0;

alter table public.shop_profiles
  add constraint shop_profiles_categories_check check (
    cardinality(categories) between 1 and 8
    and categories <@ array[
      'electromenager', 'telephonie', 'mode_beaute', 'maison', 'alimentation',
      'materiaux', 'services', 'autre'
    ]::text[]
  );

-- La liste mène : sa première catégorie est la principale. Une liste vide
-- (ancienne version de l'app, insertion directe) reprend la catégorie
-- principale ; un changement de `category` seul (ancienne version) la met
-- en tête de liste. Les doublons sont retirés, l'ordre est gardé.
create or replace function private.shop_profiles_categories() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.categories is null or cardinality(new.categories) = 0 then
    new.categories := array[new.category];
  elsif tg_op = 'UPDATE'
    and new.category is distinct from old.category
    and new.categories = old.categories then
    new.categories := array[new.category] || array_remove(old.categories, new.category);
  end if;
  new.categories := (
    select array_agg(c order by n)
    from (select c, min(n) as n from unnest(new.categories) with ordinality as u(c, n) group by c) t
  );
  new.category := new.categories[1];
  return new;
end;
$$;

create trigger shop_profiles_categories
  before insert or update on public.shop_profiles
  for each row execute function private.shop_profiles_categories();

grant update (categories) on public.shop_profiles to authenticated;

-- ---------------------------------------------------------------------------
-- Catégorie d'un produit
-- ---------------------------------------------------------------------------

alter table public.shop_products
  add column category text check (category is null or category in (
    'electromenager', 'telephonie', 'mode_beaute', 'maison', 'alimentation',
    'materiaux', 'services', 'autre'
  ));

alter table public.shop_products
  add column availability text not null default 'en_stock'
    check (availability in ('en_stock', 'sur_commande')),
  add column warranty_months integer check (warranty_months is null or warranty_months between 0 and 120),
  add column delivery text check (delivery is null or char_length(btrim(delivery)) between 2 and 120);

grant insert (category, availability, warranty_months, delivery) on public.shop_products to authenticated;
grant update (category, availability, warranty_months, delivery) on public.shop_products to authenticated;

-- ---------------------------------------------------------------------------
-- Quartier de la boutique
-- ---------------------------------------------------------------------------

alter table public.shop_profiles
  add column neighborhood text check (neighborhood is null or char_length(btrim(neighborhood)) between 2 and 60);

grant update (neighborhood) on public.shop_profiles to authenticated;

-- ---------------------------------------------------------------------------
-- Ouverture d'une boutique : `p_profile.categories` (liste) est lu
-- ---------------------------------------------------------------------------

-- `p_profile` : {"category", "categories"?, "town", "neighborhood"?,
--                "contact_phone", "description"?} — sans "categories", la
--                boutique a la seule catégorie "category".
create or replace function public.create_shop(
  p_name text,
  p_owner_full_name text,
  p_profile jsonb,
  p_payout jsonb default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_group_id uuid;
  v_categories text[] := '{}';
begin
  if jsonb_typeof(p_profile -> 'categories') = 'array' then
    select coalesce(array_agg(value), '{}') into v_categories
    from jsonb_array_elements_text(p_profile -> 'categories');
  end if;

  insert into public.groups (kind, name, created_by)
  values ('commerce', btrim(p_name), v_uid)
  returning id into v_group_id;

  insert into public.group_members (group_id, user_id, full_name, roles, joined_at)
  values (
    v_group_id, v_uid, btrim(p_owner_full_name),
    array['owner', 'treasurer']::public.member_role[], now()
  );

  insert into public.shop_profiles (group_id, category, categories, description, town, neighborhood, contact_phone)
  values (
    v_group_id,
    coalesce(v_categories[1], p_profile ->> 'category'),
    v_categories,
    nullif(btrim(p_profile ->> 'description'), ''),
    btrim(p_profile ->> 'town'),
    nullif(btrim(p_profile ->> 'neighborhood'), ''),
    private.require_cm_mobile(p_profile ->> 'contact_phone')
  );

  if p_payout is not null and jsonb_typeof(p_payout) = 'object' then
    insert into public.shop_payout_accounts (group_id, operator, phone, holder_name, updated_by)
    values (
      v_group_id,
      p_payout ->> 'operator',
      private.require_cm_mobile(p_payout ->> 'phone'),
      btrim(p_payout ->> 'holder_name'),
      v_uid
    );
  end if;

  insert into public.profiles (id) values (v_uid) on conflict (id) do nothing;
  return v_group_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Marché : les boutiques et toutes leurs catégories
-- ---------------------------------------------------------------------------

drop function public.marketplace_shops();

create function public.marketplace_shops()
returns table (
  group_id uuid,
  name text,
  category text,
  categories text[],
  town text,
  neighborhood text,
  description text,
  contact_phone text,
  products_count integer,
  min_price bigint
)
language sql stable security definer set search_path = '' as $$
  select p.group_id, g.name, p.category, p.categories, p.town, p.neighborhood, p.description, p.contact_phone,
         count(pr.id)::integer, min(pr.price)
  from public.shop_profiles p
  join public.groups g on g.id = p.group_id
  join public.shop_products pr on pr.group_id = p.group_id and pr.active
  where p.listed and auth.uid() is not null
  group by p.group_id, g.name, p.category, p.categories, p.town, p.neighborhood, p.description, p.contact_phone
  order by g.name
$$;

revoke all on function public.marketplace_shops() from public, anon;
grant execute on function public.marketplace_shops() to authenticated;
