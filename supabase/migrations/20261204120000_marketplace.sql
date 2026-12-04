-- DjanguiBook — marché des boutiques : catalogue, achats à crédit
-- (paiement échelonné) et séquestre.
--
-- Parcours :
-- 1. Tout compte parcourt les boutiques publiées (`listed`) et leurs
--    produits actifs, sans appartenir à aucun groupe.
-- 2. Il demande à acheter un produit (`request_purchase`) : la commande
--    fige le prix, le nombre d'échéances et la périodicité du produit.
-- 3. Le bureau de la boutique accepte ou refuse (`respond_purchase_request`).
-- 4. Le client paie par échéances :
--    * dans l'application (recommandé) : l'argent est encaissé par
--      DjanguiBook et reste EN SÉQUESTRE jusqu'à la remise du produit. Seule
--      la fonction Edge `marketplace-escrow` (rôle service) l'enregistre,
--      après confirmation du fournisseur de paiement ;
--    * hors application : il déclare le paiement avec une photo de preuve
--      (`declare_order_payment`), que la boutique confirme ou conteste.
-- 5. Soldée, la commande attend la remise. Le client confirme la
--    réception (ou, 7 jours après la remise signalée par la boutique sans
--    réclamation, la boutique peut le faire) : le séquestre est versé à la
--    boutique. Un problème signalé gèle le séquestre ; la boutique peut
--    annuler la commande, et le séquestre est alors remboursé au client.
--
-- Sécurité :
-- * Aucune écriture directe sur les commandes ni les paiements : tout
--   passe par des fonctions qui vérifient l'acteur, l'état et les montants
--   (verrou de ligne sur la commande : pas de double paiement concurrent).
-- * Un paiement « dans l'application » ne peut être créé que par le rôle
--   service (fonctions `escrow_*`, fermées aux clients).
-- * Le client ne voit que ses commandes ; la boutique, celles reçues.
-- * Les preuves sont dans un espace privé, rangées par commande.

-- ---------------------------------------------------------------------------
-- Boutiques publiées sur le marché
-- ---------------------------------------------------------------------------

alter table public.shop_profiles add column listed boolean not null default true;
grant update (listed) on public.shop_profiles to authenticated;

create or replace function private.is_listed_shop(p_group_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.shop_profiles p where p.group_id = p_group_id and p.listed)
$$;

create or replace function private.try_uuid(p_value text) returns uuid
language plpgsql immutable set search_path = '' as $$
begin
  return p_value::uuid;
exception when others then
  return null;
end;
$$;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.shop_products (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.shop_profiles (group_id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 2 and 80),
  description text check (description is null or char_length(description) <= 500),
  price bigint not null check (price between 500 and 50000000),
  installments integer not null check (installments between 1 and 52),
  periodicity text not null check (periodicity in ('hebdomadaire', 'mensuelle')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, group_id)
);
create index shop_products_group_idx on public.shop_products (group_id);

create table public.shop_orders (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.shop_profiles (group_id) on delete cascade,
  product_id uuid not null,
  customer_id uuid references auth.users (id) on delete set null,
  customer_name text not null check (char_length(btrim(customer_name)) between 2 and 120),
  customer_phone text not null check (customer_phone ~ '^6[0-9]{8}$'),
  -- Instantané au moment de la demande : le produit peut changer ensuite.
  shop_name text not null,
  shop_phone text not null,
  product_name text not null,
  total_amount bigint not null check (total_amount > 0),
  installments integer not null check (installments between 1 and 52),
  periodicity text not null check (periodicity in ('hebdomadaire', 'mensuelle')),
  message text check (message is null or char_length(message) <= 280),
  status text not null default 'enAttente'
    check (status in ('enAttente', 'refusee', 'annulee', 'enCours', 'soldee', 'livree', 'litige')),
  -- Motif du refus, de l'annulation ou du problème signalé.
  reason text,
  first_due_date date,
  handed_over_at timestamptz,
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  decided_by uuid references auth.users (id) on delete set null,
  paid_at timestamptz,
  closed_at timestamptz,
  updated_at timestamptz not null default now(),
  check (status not in ('refusee', 'litige') or nullif(btrim(reason), '') is not null),
  check (status not in ('enCours', 'soldee', 'livree', 'litige') or first_due_date is not null),
  unique (id, group_id),
  -- NO ACTION (pas RESTRICT) : la suppression d'une boutique emporte ses
  -- produits et ses commandes dans la même instruction ; un produit déjà
  -- commandé ne peut pas être supprimé seul (le désactiver).
  foreign key (product_id, group_id) references public.shop_products (id, group_id)
);
-- Une seule commande ouverte par client et par produit.
create unique index shop_orders_one_open_idx on public.shop_orders (customer_id, product_id)
  where status in ('enAttente', 'enCours', 'soldee', 'litige');
create index shop_orders_group_idx on public.shop_orders (group_id, status);
create index shop_orders_customer_idx on public.shop_orders (customer_id);

create table public.shop_order_payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null,
  group_id uuid not null,
  amount bigint not null check (amount > 0),
  method text not null check (method in ('application', 'horsApplication')),
  -- Hors application : enAttente → confirme | conteste.
  -- Dans l'application : sequestre → verse (à la boutique) | rembourse.
  status text not null check (status in ('enAttente', 'confirme', 'conteste', 'sequestre', 'verse', 'rembourse')),
  operator text check (operator is null or operator in ('mtn', 'orange')),
  payer_phone text check (payer_phone is null or payer_phone ~ '^6[0-9]{8}$'),
  provider_reference text,
  payout_reference text,
  idempotency_key uuid unique,
  proof_path text,
  payment_date date not null default current_date,
  dispute_reason text,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  decided_by uuid references auth.users (id) on delete set null,
  decided_at timestamptz,
  check ((method = 'horsApplication') = (status in ('enAttente', 'confirme', 'conteste'))),
  check (method <> 'horsApplication' or proof_path is not null),
  check (method <> 'application' or (operator is not null and payer_phone is not null and provider_reference is not null)),
  check (status <> 'conteste' or nullif(btrim(dispute_reason), '') is not null),
  check (proof_path is null or proof_path like order_id::text || '/%'),
  foreign key (order_id, group_id) references public.shop_orders (id, group_id) on delete cascade
);
create index shop_order_payments_order_idx on public.shop_order_payments (order_id);
create index shop_order_payments_group_idx on public.shop_order_payments (group_id, status);

-- ---------------------------------------------------------------------------
-- Autorisations
-- ---------------------------------------------------------------------------

create or replace function private.is_order_customer(p_order_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.shop_orders o where o.id = p_order_id and o.customer_id = auth.uid())
$$;

create or replace function private.can_read_order(p_order_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.shop_orders o
    where o.id = p_order_id and (o.customer_id = auth.uid() or private.is_manager(o.group_id))
  )
$$;

grant execute on all functions in schema private to authenticated;

alter table public.shop_products enable row level security;
alter table public.shop_orders enable row level security;
alter table public.shop_order_payments enable row level security;

revoke all on public.shop_products, public.shop_orders, public.shop_order_payments from anon, authenticated;

-- Produits : catalogue public (actifs, boutique publiée) ; le bureau voit
-- et gère tous les siens.
grant select on public.shop_products to authenticated;
grant insert (group_id, name, description, price, installments, periodicity, active)
  on public.shop_products to authenticated;
grant update (name, description, price, installments, periodicity, active, updated_at)
  on public.shop_products to authenticated;
grant delete on public.shop_products to authenticated;
create policy shop_products_select on public.shop_products
  for select to authenticated
  using ((active and private.is_listed_shop(group_id)) or private.is_manager(group_id));
create policy shop_products_insert on public.shop_products
  for insert to authenticated with check (private.is_manager(group_id));
create policy shop_products_update on public.shop_products
  for update to authenticated
  using (private.is_manager(group_id)) with check (private.is_manager(group_id));
create policy shop_products_delete on public.shop_products
  for delete to authenticated using (private.is_manager(group_id));

-- Commandes et paiements : lecture seule pour les clients ; écrits par les
-- fonctions ci-dessous.
grant select on public.shop_orders, public.shop_order_payments to authenticated;
create policy shop_orders_select on public.shop_orders
  for select to authenticated
  using (customer_id = auth.uid() or private.is_manager(group_id));
create policy shop_order_payments_select on public.shop_order_payments
  for select to authenticated
  using (private.is_manager(group_id) or private.is_order_customer(order_id));

-- ---------------------------------------------------------------------------
-- Preuves des paiements hors application (espace privé, par commande)
-- ---------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('order-proofs', 'order-proofs', false, 153600, array['image/jpeg'])
on conflict (id) do nothing;

create policy order_proofs_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'order-proofs'
    and private.can_read_order(private.try_uuid((storage.foldername(name))[1]))
  );

-- Déposée par le client, sur une commande en cours de paiement.
create policy order_proofs_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'order-proofs'
    and exists (
      select 1 from public.shop_orders o
      where o.id = private.try_uuid((storage.foldername(name))[1])
        and o.customer_id = auth.uid()
        and o.status = 'enCours'
    )
  );

-- ---------------------------------------------------------------------------
-- Calculs internes
-- ---------------------------------------------------------------------------

-- Montant acquis : confirmé hors application, ou encaissé dans
-- l'application (en séquestre ou déjà versé).
create or replace function private.order_counted(p_order_id uuid) returns bigint
language sql stable security definer set search_path = '' as $$
  select coalesce(sum(amount), 0)::bigint from public.shop_order_payments
  where order_id = p_order_id and status in ('confirme', 'sequestre', 'verse')
$$;

-- Montant encore payable : ni acquis, ni déjà déclaré en attente.
create or replace function private.order_payable(p_order_id uuid) returns bigint
language sql stable security definer set search_path = '' as $$
  select o.total_amount - coalesce(sum(p.amount) filter (
      where p.status in ('confirme', 'sequestre', 'verse', 'enAttente')), 0)::bigint
  from public.shop_orders o
  left join public.shop_order_payments p on p.order_id = o.id
  where o.id = p_order_id
  group by o.total_amount
$$;

-- Passe la commande à « soldée » dès que le montant acquis atteint le prix.
create or replace function private.refresh_order_status(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.shop_orders o
  set status = 'soldee', paid_at = now(), updated_at = now()
  where o.id = p_order_id
    and o.status = 'enCours'
    and private.order_counted(o.id) >= o.total_amount;
end;
$$;

-- Commande verrouillée (FOR UPDATE) : sérialise les paiements concurrents.
create or replace function private.lock_order(p_order_id uuid) returns public.shop_orders
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
begin
  select * into v_order from public.shop_orders where id = p_order_id for update;
  if not found then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  return v_order;
end;
$$;

-- ---------------------------------------------------------------------------
-- Marché (lecture)
-- ---------------------------------------------------------------------------

-- Boutiques publiées ayant au moins un produit en vente.
create or replace function public.marketplace_shops()
returns table (
  group_id uuid,
  name text,
  category text,
  town text,
  description text,
  contact_phone text,
  products_count integer,
  min_price bigint
)
language sql stable security definer set search_path = '' as $$
  select p.group_id, g.name, p.category, p.town, p.description, p.contact_phone,
         count(pr.id)::integer, min(pr.price)
  from public.shop_profiles p
  join public.groups g on g.id = p.group_id
  join public.shop_products pr on pr.group_id = p.group_id and pr.active
  where p.listed and auth.uid() is not null
  group by p.group_id, g.name, p.category, p.town, p.description, p.contact_phone
  order by g.name
$$;

-- ---------------------------------------------------------------------------
-- Client
-- ---------------------------------------------------------------------------

create or replace function public.request_purchase(
  p_product_id uuid,
  p_customer_name text,
  p_customer_phone text,
  p_message text default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_product public.shop_products;
  v_shop_name text;
  v_shop_phone text;
  v_order_id uuid;
begin
  select pr.* into v_product
  from public.shop_products pr
  join public.shop_profiles p on p.group_id = pr.group_id
  where pr.id = p_product_id and pr.active and p.listed;
  if not found then
    raise exception 'product_unavailable' using errcode = '22023';
  end if;

  if private.is_manager(v_product.group_id) then
    raise exception 'own_shop' using errcode = '22023';
  end if;

  if (select count(*) from public.shop_orders
      where customer_id = v_uid and status in ('enAttente', 'enCours', 'soldee', 'litige')) >= 10 then
    raise exception 'too_many_open_orders' using errcode = '22023';
  end if;

  select g.name, p.contact_phone into v_shop_name, v_shop_phone
  from public.groups g join public.shop_profiles p on p.group_id = g.id
  where g.id = v_product.group_id;

  begin
    insert into public.shop_orders (
      group_id, product_id, customer_id, customer_name, customer_phone,
      shop_name, shop_phone, product_name, total_amount, installments, periodicity, message
    ) values (
      v_product.group_id, v_product.id, v_uid, btrim(p_customer_name),
      private.require_cm_mobile(p_customer_phone),
      v_shop_name, v_shop_phone, v_product.name, v_product.price,
      v_product.installments, v_product.periodicity, nullif(btrim(p_message), '')
    )
    returning id into v_order_id;
  exception when unique_violation then
    raise exception 'order_already_open' using errcode = '23505';
  end;

  insert into public.profiles (id) values (v_uid) on conflict (id) do nothing;
  return v_order_id;
end;
$$;

-- Retire une demande pas encore traitée.
create or replace function public.cancel_purchase_request(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if v_order.customer_id is distinct from v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enAttente' then
    raise exception 'order_not_pending' using errcode = '22023';
  end if;
  update public.shop_orders
  set status = 'annulee', closed_at = now(), updated_at = now()
  where id = p_order_id;
end;
$$;

-- Déclare un paiement fait hors application, preuve à l'appui (déposée au
-- préalable dans `order-proofs/<order_id>/`).
create or replace function public.declare_order_payment(
  p_order_id uuid,
  p_amount bigint,
  p_payment_date date,
  p_proof_path text
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_id uuid;
begin
  if v_order.customer_id is distinct from v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount > private.order_payable(p_order_id) then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;
  if p_payment_date is null or p_payment_date > current_date
     or p_payment_date < (v_order.decided_at at time zone 'Africa/Douala')::date then
    raise exception 'invalid_payment_date' using errcode = '22023';
  end if;
  if p_proof_path is null
     or p_proof_path not like p_order_id::text || '/%'
     or not exists (select 1 from storage.objects where bucket_id = 'order-proofs' and name = p_proof_path) then
    raise exception 'proof_required' using errcode = '22023';
  end if;

  insert into public.shop_order_payments (
    order_id, group_id, amount, method, status, proof_path, payment_date, created_by
  ) values (
    p_order_id, v_order.group_id, p_amount, 'horsApplication', 'enAttente', p_proof_path, p_payment_date, v_uid
  )
  returning id into v_id;
  return v_id;
end;
$$;

-- Signale un problème : le séquestre est gelé jusqu'à sa résolution.
create or replace function public.report_order_problem(p_order_id uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if v_order.customer_id is distinct from v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status not in ('enCours', 'soldee') then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  update public.shop_orders
  set status = 'litige', reason = btrim(p_reason), updated_at = now()
  where id = p_order_id;
end;
$$;

-- Le client lève son signalement : la commande reprend son cours.
create or replace function public.withdraw_order_problem(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if v_order.customer_id is distinct from v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'litige' then
    raise exception 'order_not_disputed' using errcode = '22023';
  end if;
  update public.shop_orders
  set status = case when private.order_counted(id) >= total_amount then 'soldee' else 'enCours' end,
      reason = null,
      paid_at = case when private.order_counted(id) >= total_amount then coalesce(paid_at, now()) end,
      updated_at = now()
  where id = p_order_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Boutique
-- ---------------------------------------------------------------------------

create or replace function public.respond_purchase_request(
  p_order_id uuid,
  p_accept boolean,
  p_reason text default null
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enAttente' then
    raise exception 'order_not_pending' using errcode = '22023';
  end if;
  if not p_accept and nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;

  update public.shop_orders
  set status = case when p_accept then 'enCours' else 'refusee' end,
      reason = case when p_accept then null else btrim(p_reason) end,
      -- Première échéance due dès l'accord.
      first_due_date = case when p_accept then (now() at time zone 'Africa/Douala')::date end,
      decided_at = now(),
      decided_by = v_uid,
      closed_at = case when p_accept then null else now() end,
      updated_at = now()
  where id = p_order_id;
end;
$$;

create or replace function public.review_order_payment(
  p_payment_id uuid,
  p_confirm boolean,
  p_reason text default null
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_payment public.shop_order_payments;
begin
  select * into v_payment from public.shop_order_payments where id = p_payment_id;
  if not found then
    raise exception 'payment_not_found' using errcode = '22023';
  end if;
  if not private.is_manager(v_payment.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform private.lock_order(v_payment.order_id);
  select * into v_payment from public.shop_order_payments where id = p_payment_id for update;
  if v_payment.method <> 'horsApplication' or v_payment.status <> 'enAttente' then
    raise exception 'payment_not_pending' using errcode = '22023';
  end if;
  if not p_confirm and nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;

  update public.shop_order_payments
  set status = case when p_confirm then 'confirme' else 'conteste' end,
      dispute_reason = case when p_confirm then null else btrim(p_reason) end,
      decided_by = v_uid,
      decided_at = now()
  where id = p_payment_id;

  perform private.refresh_order_status(v_payment.order_id);
end;
$$;

-- La boutique signale avoir remis le produit. Sans réclamation du client
-- sous 7 jours, elle peut ensuite débloquer le séquestre elle-même.
create or replace function public.mark_order_handed_over(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'soldee' then
    raise exception 'order_not_paid' using errcode = '22023';
  end if;
  update public.shop_orders
  set handed_over_at = coalesce(handed_over_at, now()), updated_at = now()
  where id = p_order_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Séquestre — rôle service uniquement (fonction Edge `marketplace-escrow`,
-- après vérification du jeton de l'appelant, passé en `p_actor`).
-- ---------------------------------------------------------------------------

-- Contrôle avant d'encaisser : rien n'est débité si le paiement serait
-- refusé ensuite. Renvoie l'identifiant du paiement si cette clé
-- d'idempotence a déjà été enregistrée (nouvel essai après coupure).
create or replace function public.escrow_check_payment(
  p_order_id uuid,
  p_actor uuid,
  p_amount bigint,
  p_idempotency_key uuid
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
  v_existing uuid;
begin
  select id into v_existing from public.shop_order_payments where idempotency_key = p_idempotency_key;
  if v_existing is not null then
    return v_existing;
  end if;
  select * into v_order from public.shop_orders where id = p_order_id;
  if not found then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  if v_order.customer_id is distinct from p_actor then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount > private.order_payable(p_order_id) then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;
  return null;
end;
$$;

-- Enregistre un paiement encaissé (statut final SUCCESS du fournisseur),
-- placé en séquestre. Refait tous les contrôles sous verrou.
create or replace function public.escrow_record_payment(
  p_order_id uuid,
  p_actor uuid,
  p_amount bigint,
  p_operator text,
  p_payer_phone text,
  p_provider_reference text,
  p_idempotency_key uuid
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_id uuid;
begin
  select id into v_id from public.shop_order_payments where idempotency_key = p_idempotency_key;
  if v_id is not null then
    return v_id;
  end if;
  if v_order.customer_id is distinct from p_actor then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount > private.order_payable(p_order_id) then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;

  insert into public.shop_order_payments (
    order_id, group_id, amount, method, status, operator, payer_phone,
    provider_reference, idempotency_key, created_by
  ) values (
    p_order_id, v_order.group_id, p_amount, 'application', 'sequestre', p_operator,
    private.require_cm_mobile(p_payer_phone), p_provider_reference, p_idempotency_key, p_actor
  )
  returning id into v_id;

  perform private.refresh_order_status(p_order_id);
  return v_id;
end;
$$;

-- Avant de verser le séquestre : qui le demande, combien, vers quel compte.
-- Le client peut toujours confirmer la réception d'une commande soldée ;
-- la boutique, 7 jours après avoir signalé la remise.
create or replace function public.escrow_prepare_release(p_order_id uuid, p_actor uuid)
returns table (amount bigint, operator text, phone text, holder_name text)
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
  v_is_manager boolean;
begin
  select * into v_order from public.shop_orders where id = p_order_id;
  if not found then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  select exists (
    select 1 from public.group_members m
    where m.group_id = v_order.group_id and m.user_id = p_actor and m.active
      and m.roles && array['owner', 'president', 'treasurer']::public.member_role[]
  ) into v_is_manager;

  if v_order.customer_id is distinct from p_actor then
    if not v_is_manager then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if v_order.handed_over_at is null or v_order.handed_over_at > now() - interval '7 days' then
      raise exception 'release_not_yet_allowed' using errcode = '22023';
    end if;
  end if;
  if v_order.status <> 'soldee' then
    raise exception 'order_not_paid' using errcode = '22023';
  end if;

  return query
  select coalesce((select sum(p.amount) from public.shop_order_payments p
                   where p.order_id = p_order_id and p.status = 'sequestre'), 0)::bigint,
         a.operator, a.phone, a.holder_name
  from (select 1) _
  left join public.shop_payout_accounts a on a.group_id = v_order.group_id;
end;
$$;

-- Clôt la commande après versement du séquestre à la boutique.
create or replace function public.escrow_settle_release(
  p_order_id uuid,
  p_actor uuid,
  p_payout_reference text
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if v_order.status <> 'soldee' then
    raise exception 'order_not_paid' using errcode = '22023';
  end if;
  update public.shop_order_payments
  set status = 'verse', payout_reference = p_payout_reference
  where order_id = p_order_id and status = 'sequestre';
  update public.shop_orders
  set status = 'livree', closed_at = now(), updated_at = now(),
      handed_over_at = coalesce(handed_over_at, now())
  where id = p_order_id;
end;
$$;

-- Avant d'annuler une commande acceptée (boutique) : paiements en
-- séquestre à rembourser.
create or replace function public.escrow_prepare_refund(p_order_id uuid, p_actor uuid)
returns table (payment_id uuid, amount bigint, operator text, payer_phone text, provider_reference text)
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
begin
  select * into v_order from public.shop_orders where id = p_order_id;
  if not found then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  if not exists (
    select 1 from public.group_members m
    where m.group_id = v_order.group_id and m.user_id = p_actor and m.active
      and m.roles && array['owner', 'president', 'treasurer']::public.member_role[]
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status not in ('enCours', 'soldee', 'litige') then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  return query
  select p.id, p.amount, p.operator, p.payer_phone, p.provider_reference
  from public.shop_order_payments p
  where p.order_id = p_order_id and p.status = 'sequestre'
  order by p.created_at;
end;
$$;

-- Annule la commande ; `p_refunds` : `[{"payment_id": "...", "reference": "..."}]`.
create or replace function public.escrow_settle_refund(
  p_order_id uuid,
  p_actor uuid,
  p_reason text,
  p_refunds jsonb
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if v_order.status not in ('enCours', 'soldee', 'litige') then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  update public.shop_order_payments p
  set status = 'rembourse', payout_reference = r ->> 'reference'
  from jsonb_array_elements(coalesce(p_refunds, '[]'::jsonb)) r
  where p.id = (r ->> 'payment_id')::uuid and p.order_id = p_order_id and p.status = 'sequestre';
  if exists (select 1 from public.shop_order_payments where order_id = p_order_id and status = 'sequestre') then
    raise exception 'refund_incomplete' using errcode = '22023';
  end if;
  update public.shop_orders
  set status = 'annulee', reason = btrim(p_reason), closed_at = now(), updated_at = now(),
      decided_by = p_actor
  where id = p_order_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Suppression de compte : jamais avec de l'argent en jeu.
-- ---------------------------------------------------------------------------

create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
begin
  -- Achats ouverts du compte, ou commandes ouvertes d'une boutique qu'il
  -- est seul à gérer : les régler (ou les annuler) d'abord.
  if exists (
    select 1 from public.shop_orders o
    where o.status in ('enCours', 'soldee', 'litige')
      and (
        o.customer_id = v_uid
        or exists (
          select 1 from public.group_members moi
          where moi.group_id = o.group_id and moi.user_id = v_uid
            and not exists (
              select 1 from public.group_members autre
              where autre.group_id = o.group_id and autre.user_id is not null and autre.user_id <> v_uid
            )
        )
      )
  ) then
    raise exception 'open_orders' using errcode = '55000';
  end if;

  if exists (
    select 1
    from public.group_members moi
    where moi.user_id = v_uid
      and moi.roles @> array['owner']::public.member_role[]
      and not exists (
        select 1 from public.group_members autre
        where autre.group_id = moi.group_id
          and autre.id <> moi.id
          and autre.active
          and autre.roles @> array['owner']::public.member_role[]
      )
      and exists (
        select 1 from public.group_members autre
        where autre.group_id = moi.group_id
          and autre.id <> moi.id
          and autre.user_id is not null
      )
  ) then
    raise exception 'transfer_ownership_required' using errcode = '55000';
  end if;

  -- Demandes encore en attente : retirées.
  update public.shop_orders
  set status = 'annulee', closed_at = now(), updated_at = now()
  where customer_id = v_uid and status = 'enAttente';

  delete from public.groups g
  where exists (select 1 from public.group_members m where m.group_id = g.id and m.user_id = v_uid)
    and not exists (
      select 1 from public.group_members m
      where m.group_id = g.id and m.user_id is not null and m.user_id <> v_uid
    );

  update public.group_members
  set email = null, whatsapp = null
  where user_id = v_uid;

  delete from auth.users where id = v_uid;
end;
$$;

-- ---------------------------------------------------------------------------
-- Droits d'exécution
-- ---------------------------------------------------------------------------

revoke all on function public.marketplace_shops() from public, anon;
revoke all on function public.request_purchase(uuid, text, text, text) from public, anon;
revoke all on function public.cancel_purchase_request(uuid) from public, anon;
revoke all on function public.declare_order_payment(uuid, bigint, date, text) from public, anon;
revoke all on function public.report_order_problem(uuid, text) from public, anon;
revoke all on function public.withdraw_order_problem(uuid) from public, anon;
revoke all on function public.respond_purchase_request(uuid, boolean, text) from public, anon;
revoke all on function public.review_order_payment(uuid, boolean, text) from public, anon;
revoke all on function public.mark_order_handed_over(uuid) from public, anon;
grant execute on function public.marketplace_shops() to authenticated;
grant execute on function public.request_purchase(uuid, text, text, text) to authenticated;
grant execute on function public.cancel_purchase_request(uuid) to authenticated;
grant execute on function public.declare_order_payment(uuid, bigint, date, text) to authenticated;
grant execute on function public.report_order_problem(uuid, text) to authenticated;
grant execute on function public.withdraw_order_problem(uuid) to authenticated;
grant execute on function public.respond_purchase_request(uuid, boolean, text) to authenticated;
grant execute on function public.review_order_payment(uuid, boolean, text) to authenticated;
grant execute on function public.mark_order_handed_over(uuid) to authenticated;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- Séquestre : rôle service seulement.
revoke all on function public.escrow_check_payment(uuid, uuid, bigint, uuid) from public, anon, authenticated;
revoke all on function public.escrow_record_payment(uuid, uuid, bigint, text, text, text, uuid) from public, anon, authenticated;
revoke all on function public.escrow_prepare_release(uuid, uuid) from public, anon, authenticated;
revoke all on function public.escrow_settle_release(uuid, uuid, text) from public, anon, authenticated;
revoke all on function public.escrow_prepare_refund(uuid, uuid) from public, anon, authenticated;
revoke all on function public.escrow_settle_refund(uuid, uuid, text, jsonb) from public, anon, authenticated;
grant execute on function public.escrow_check_payment(uuid, uuid, bigint, uuid) to service_role;
grant execute on function public.escrow_record_payment(uuid, uuid, bigint, text, text, text, uuid) to service_role;
grant execute on function public.escrow_prepare_release(uuid, uuid) to service_role;
grant execute on function public.escrow_settle_release(uuid, uuid, text) to service_role;
grant execute on function public.escrow_prepare_refund(uuid, uuid) to service_role;
grant execute on function public.escrow_settle_refund(uuid, uuid, text, jsonb) to service_role;

-- Les fonctions privées de calcul ne sont pas appelables par les clients.
revoke all on function private.order_counted(uuid) from public, anon, authenticated;
revoke all on function private.order_payable(uuid) from public, anon, authenticated;
revoke all on function private.refresh_order_status(uuid) from public, anon, authenticated;
revoke all on function private.lock_order(uuid) from public, anon, authenticated;

-- Tout changement de paiement touche sa commande : l'application suit
-- commandes ET paiements par un seul abonnement (sur `shop_orders`).
create or replace function private.touch_order() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.shop_orders set updated_at = now() where id = new.order_id;
  return new;
end;
$$;
revoke all on function private.touch_order() from public, anon, authenticated;
create trigger shop_order_payments_touch_order
  after insert or update on public.shop_order_payments
  for each row execute function private.touch_order();

-- Temps réel : le client et la boutique suivent commandes et paiements.
alter publication supabase_realtime add table public.shop_products, public.shop_orders, public.shop_order_payments;
