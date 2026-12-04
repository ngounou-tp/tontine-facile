-- DjanguiBook — boutiques : profil public d'une boutique et compte de
-- versement Mobile Money de son propriétaire.
--
-- Principes :
-- * Une boutique est un groupe `commerce` : elle réutilise membres, rôles
--   et invitations. Son créateur en est propriétaire et trésorier.
-- * Le profil (catégorie, ville, contact) est lisible par tout membre du
--   groupe : ses futurs clients y retrouvent la boutique.
-- * Le compte de versement (opérateur, numéro, titulaire) est une donnée
--   sensible : seul le bureau le lit, et seul le PROPRIÉTAIRE le change,
--   par `set_shop_payout`. Un trésorier ne peut pas détourner les
--   versements vers son propre numéro.
-- * Numéros au format national camerounais : 9 chiffres commençant par 6
--   (l'app retire l'indicatif +237 et les espaces avant l'envoi).

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.shop_profiles (
  group_id uuid primary key references public.groups (id) on delete cascade,
  category text not null check (category in (
    'electromenager', 'telephonie', 'mode_beaute', 'maison', 'alimentation',
    'materiaux', 'services', 'autre'
  )),
  description text check (description is null or char_length(description) <= 280),
  town text not null check (char_length(btrim(town)) between 2 and 60),
  contact_phone text not null check (contact_phone ~ '^6[0-9]{8}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.shop_payout_accounts (
  group_id uuid primary key references public.shop_profiles (group_id) on delete cascade,
  operator text not null check (operator in ('mtn', 'orange')),
  phone text not null check (phone ~ '^6[0-9]{8}$'),
  holder_name text not null check (char_length(btrim(holder_name)) between 2 and 120),
  updated_by uuid references auth.users (id) on delete set null,
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- RLS et droits
-- ---------------------------------------------------------------------------

alter table public.shop_profiles enable row level security;
alter table public.shop_payout_accounts enable row level security;

revoke all on public.shop_profiles, public.shop_payout_accounts from anon, authenticated;

-- Profil : lu par les membres ; complété par le bureau (jamais le groupe
-- de rattachement, fixé à la création).
grant select on public.shop_profiles to authenticated;
grant update (category, description, town, contact_phone, updated_at)
  on public.shop_profiles to authenticated;
create policy shop_profiles_select_member on public.shop_profiles
  for select to authenticated using (private.is_member(group_id));
create policy shop_profiles_update_manager on public.shop_profiles
  for update to authenticated
  using (private.is_manager(group_id)) with check (private.is_manager(group_id));

-- Versement : lu par le bureau seul ; écrit uniquement par `create_shop`
-- et `set_shop_payout`.
grant select on public.shop_payout_accounts to authenticated;
create policy shop_payout_accounts_select_manager on public.shop_payout_accounts
  for select to authenticated using (private.is_manager(group_id));

-- ---------------------------------------------------------------------------
-- Fonctions métier (RPC)
-- ---------------------------------------------------------------------------

create or replace function private.require_cm_mobile(p_phone text) returns text
language plpgsql immutable set search_path = '' as $$
begin
  if p_phone is null or p_phone !~ '^6[0-9]{8}$' then
    raise exception 'invalid_phone' using errcode = '22023';
  end if;
  return p_phone;
end;
$$;

-- Ouvre une boutique : le groupe, la fiche du propriétaire (owner +
-- treasurer, rattachée au compte courant), son profil et, s'il est déjà
-- connu, son compte de versement.
-- `p_profile` : {"category", "town", "contact_phone", "description"?}
-- `p_payout`  : {"operator", "phone", "holder_name"} ou null (à compléter
--               plus tard depuis la boutique).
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
begin
  insert into public.groups (kind, name, created_by)
  values ('commerce', btrim(p_name), v_uid)
  returning id into v_group_id;

  insert into public.group_members (group_id, user_id, full_name, roles, joined_at)
  values (
    v_group_id, v_uid, btrim(p_owner_full_name),
    array['owner', 'treasurer']::public.member_role[], now()
  );

  insert into public.shop_profiles (group_id, category, description, town, contact_phone)
  values (
    v_group_id,
    p_profile ->> 'category',
    nullif(btrim(p_profile ->> 'description'), ''),
    btrim(p_profile ->> 'town'),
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

-- Définit ou remplace le compte de versement d'une boutique. Propriétaire
-- uniquement : c'est là que partira l'argent des clients.
create or replace function public.set_shop_payout(
  p_group_id uuid,
  p_operator text,
  p_phone text,
  p_holder_name text
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
begin
  if not private.has_any_role(p_group_id, array['owner']::public.member_role[]) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.shop_profiles where group_id = p_group_id) then
    raise exception 'not_a_shop' using errcode = '22023';
  end if;

  insert into public.shop_payout_accounts (group_id, operator, phone, holder_name, updated_by)
  values (p_group_id, p_operator, private.require_cm_mobile(p_phone), btrim(p_holder_name), v_uid)
  on conflict (group_id) do update
  set operator = excluded.operator,
      phone = excluded.phone,
      holder_name = excluded.holder_name,
      updated_by = excluded.updated_by,
      updated_at = now();
end;
$$;

revoke all on function private.require_cm_mobile(text) from public, anon;
grant execute on function private.require_cm_mobile(text) to authenticated;
revoke all on function public.create_shop(text, text, jsonb, jsonb) from public, anon;
revoke all on function public.set_shop_payout(uuid, text, text, text) from public, anon;
grant execute on function public.create_shop(text, text, jsonb, jsonb) to authenticated;
grant execute on function public.set_shop_payout(uuid, text, text, text) to authenticated;

-- Temps réel : l'accueil de la boutique suit son profil et son versement.
alter publication supabase_realtime add table public.shop_profiles, public.shop_payout_accounts;
