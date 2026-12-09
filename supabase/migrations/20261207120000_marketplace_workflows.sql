-- Marché, lot 2 : les parcours qui manquaient au lot 1.
--
--   * Conditions du plan (acompte, pénalité de retard, délai de grâce,
--     politique d'annulation) fixées par produit, copiées sur la commande et
--     acceptées par le client (horodatage) ; photo du produit.
--   * Vente créée par la boutique pour un client sans l'application, avec un
--     lien de paiement à jeton (page web publique, sans compte).
--   * Paiement en espèces saisi par la boutique ; reçus numérotés par boutique.
--   * Paiements dans l'application en deux temps (intention → résultat du
--     fournisseur) : un paiement « en attente » n'est jamais compté deux fois
--     et la réconciliation le clôt.
--   * Pénalités de retard et rappels (tâche quotidienne), notifications.
--   * Rééchelonnement proposé par la boutique, accepté par le client.
--   * Contestation d'une pénalité ; réponse de la boutique à un problème.
--   * Abandon par le client (ou constaté par la boutique après 3 échéances
--     impayées) : politique d'annulation appliquée au séquestre.
--   * Remise du produit avec photo.
--
-- Même principe qu'au lot 1 : toute écriture passe par une fonction SQL
-- SECURITY DEFINER qui verrouille la commande ; l'argent ne bouge que par
-- l'Edge Function (rôle service).

-- ---------------------------------------------------------------------------
-- Produits : conditions du plan et photo
-- ---------------------------------------------------------------------------

alter table public.shop_products
  add column deposit bigint not null default 0,
  add column late_fee bigint not null default 0 check (late_fee between 0 and 1000000),
  add column grace_days integer not null default 3 check (grace_days between 0 and 30),
  add column cancellation_policy text not null default 'remboursementMoinsFrais'
    check (cancellation_policy in ('remboursementIntegral', 'remboursementMoinsFrais', 'avoir')),
  add column cancellation_fee_percent integer not null default 10
    check (cancellation_fee_percent between 0 and 30),
  add column photo_path text;

alter table public.shop_products
  add constraint shop_products_deposit_check check (deposit >= 0 and deposit < price),
  add constraint shop_products_photo_check check (photo_path is null or photo_path like group_id::text || '/%');
-- Échéance minimale de 500 FCFA. NOT VALID : les produits déjà en vente ne
-- sont pas rejetés ; toute création ou modification est contrôlée.
alter table public.shop_products
  add constraint shop_products_min_installment_check
  check (price - deposit >= installments::bigint * 500) not valid;

grant insert (deposit, late_fee, grace_days, cancellation_policy, cancellation_fee_percent, photo_path)
  on public.shop_products to authenticated;
grant update (deposit, late_fee, grace_days, cancellation_policy, cancellation_fee_percent, photo_path)
  on public.shop_products to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-photos', 'product-photos', false, 307200, array['image/jpeg'])
on conflict (id) do nothing;

-- Le catalogue est lisible par tout compte connecté : ses photos aussi.
create policy product_photos_select on storage.objects
  for select to authenticated using (bucket_id = 'product-photos');
create policy product_photos_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'product-photos'
              and private.is_manager(private.try_uuid((storage.foldername(name))[1])));
create policy product_photos_update on storage.objects
  for update to authenticated
  using (bucket_id = 'product-photos'
         and private.is_manager(private.try_uuid((storage.foldername(name))[1])));
create policy product_photos_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'product-photos'
         and private.is_manager(private.try_uuid((storage.foldername(name))[1])));

-- ---------------------------------------------------------------------------
-- Commandes : conditions acceptées, origine, lien de paiement, échéancier
-- ---------------------------------------------------------------------------

alter table public.shop_orders
  add column deposit bigint not null default 0 check (deposit >= 0),
  add column late_fee bigint not null default 0 check (late_fee >= 0),
  add column grace_days integer not null default 0 check (grace_days between 0 and 30),
  add column cancellation_policy text not null default 'remboursementIntegral'
    check (cancellation_policy in ('remboursementIntegral', 'remboursementMoinsFrais', 'avoir')),
  add column cancellation_fee_percent integer not null default 0
    check (cancellation_fee_percent between 0 and 30),
  -- Horodatage de l'acceptation des conditions par le client.
  add column terms_accepted_at timestamptz,
  -- `client` : demande depuis le marché ; `boutique` : vente créée par la
  -- boutique, que le client accepte depuis son lien.
  add column origin text not null default 'client' check (origin in ('client', 'boutique')),
  -- Jeton du lien de paiement (64 caractères hexadécimaux), créé à la demande.
  add column pay_token text unique check (pay_token is null or pay_token ~ '^[0-9a-f]{64}$'),
  -- Rééchelonnement : montant déjà acquis au moment où le nouveau plan part.
  add column schedule_base bigint not null default 0 check (schedule_base >= 0),
  add column rescheduled_at timestamptz,
  add column handover_photo_path text,
  -- Réponse de la boutique à un problème signalé.
  add column problem_answer text check (problem_answer is null or char_length(problem_answer) <= 500),
  -- Abandon : retenue versée à la boutique, avoir accordé, remboursement
  -- d'argent reçu hors application que la boutique doit au client.
  add column retained_amount bigint not null default 0 check (retained_amount >= 0),
  add column credit_amount bigint not null default 0 check (credit_amount >= 0),
  add column refund_due bigint not null default 0 check (refund_due >= 0),
  add column abandoned_by text check (abandoned_by is null or abandoned_by in ('client', 'boutique'));

alter table public.shop_orders
  add constraint shop_orders_deposit_below_total_check check (deposit < total_amount),
  add constraint shop_orders_handover_photo_check
    check (handover_photo_path is null or handover_photo_path like id::text || '/remise-%');

-- Les commandes du lot 1 ont été acceptées avec la demande.
update public.shop_orders set terms_accepted_at = created_at where terms_accepted_at is null;

-- ---------------------------------------------------------------------------
-- Paiements : espèces saisies par la boutique, reçus numérotés
-- ---------------------------------------------------------------------------

do $$
declare
  c record;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.shop_order_payments'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%method%'
  loop
    execute format('alter table public.shop_order_payments drop constraint %I', c.conname);
  end loop;
end;
$$;

alter table public.shop_order_payments
  add column receipt_number integer check (receipt_number is null or receipt_number > 0),
  add column note text check (note is null or char_length(note) <= 200),
  -- Abandon : part remboursée au client (le reste est versé à la boutique).
  add column refunded_amount bigint not null default 0 check (refunded_amount >= 0),
  add constraint shop_order_payments_method_check
    check (method in ('application', 'horsApplication', 'especes')),
  add constraint shop_order_payments_status_by_method_check check (
    (method = 'application' and status in ('sequestre', 'verse', 'rembourse'))
    or (method = 'horsApplication' and status in ('enAttente', 'confirme', 'conteste'))
    or (method = 'especes' and status = 'confirme')
  ),
  add constraint shop_order_payments_proof_check check (method <> 'horsApplication' or proof_path is not null),
  add constraint shop_order_payments_provider_check check (
    method <> 'application' or (operator is not null and payer_phone is not null and provider_reference is not null)
  ),
  add constraint shop_order_payments_refunded_check check (refunded_amount <= amount),
  add constraint shop_order_payments_receipt_unique unique (group_id, receipt_number);

create table public.shop_receipt_counters (
  group_id uuid primary key references public.shop_profiles (group_id) on delete cascade,
  last_number integer not null default 0
);
alter table public.shop_receipt_counters enable row level security;
revoke all on public.shop_receipt_counters from anon, authenticated;

-- Reçus déjà acquis : numérotés dans l'ordre d'arrivée, par boutique.
with numerotes as (
  select id, row_number() over (partition by group_id order by created_at, id) as numero
  from public.shop_order_payments
  where status in ('confirme', 'sequestre', 'verse')
)
update public.shop_order_payments p set receipt_number = n.numero
from numerotes n where n.id = p.id;
insert into public.shop_receipt_counters (group_id, last_number)
select group_id, max(receipt_number) from public.shop_order_payments
where receipt_number is not null group by group_id
on conflict (group_id) do update set last_number = excluded.last_number;

-- Un numéro de reçu dès qu'un paiement est acquis (confirmé, en séquestre).
create or replace function private.assign_receipt_number() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.receipt_number is null and new.status in ('confirme', 'sequestre', 'verse') then
    insert into public.shop_receipt_counters (group_id, last_number) values (new.group_id, 1)
    on conflict (group_id) do update set last_number = public.shop_receipt_counters.last_number + 1
    returning last_number into new.receipt_number;
  end if;
  return new;
end;
$$;
revoke all on function private.assign_receipt_number() from public, anon, authenticated;
create trigger shop_order_payments_receipt
  before insert or update of status on public.shop_order_payments
  for each row execute function private.assign_receipt_number();

-- ---------------------------------------------------------------------------
-- Intentions de paiement (dans l'application) : avant l'appel au fournisseur
-- ---------------------------------------------------------------------------

create table public.payment_intents (
  -- = clé d'idempotence envoyée par l'application.
  id uuid primary key,
  kind text not null check (kind in ('commande', 'tontine')),
  group_id uuid not null references public.groups (id) on delete cascade,
  order_id uuid references public.shop_orders (id) on delete cascade,
  turn_id uuid,
  name_id uuid,
  member_id uuid,
  -- NULL : paiement depuis un lien (client sans compte).
  actor uuid references auth.users (id) on delete set null,
  via_link boolean not null default false,
  amount bigint not null check (amount > 0),
  operator text not null check (operator in ('mtn', 'orange')),
  payer_phone text not null check (payer_phone ~ '^6[0-9]{8}$'),
  status text not null default 'enCours' check (status in ('enCours', 'reussi', 'echoue')),
  provider_reference text,
  failure_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((kind = 'commande') = (order_id is not null)),
  check (kind <> 'tontine' or (turn_id is not null and name_id is not null and member_id is not null))
);
create index payment_intents_order_idx on public.payment_intents (order_id) where order_id is not null;
create index payment_intents_pending_idx on public.payment_intents (created_at) where status = 'enCours';

alter table public.payment_intents enable row level security;
revoke all on public.payment_intents from anon, authenticated;
grant select on public.payment_intents to authenticated;
create policy payment_intents_select on public.payment_intents
  for select to authenticated
  using (actor = auth.uid() or private.is_manager(group_id));

-- ---------------------------------------------------------------------------
-- Pénalités de retard
-- ---------------------------------------------------------------------------

create table public.shop_order_fees (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null,
  group_id uuid not null,
  installment integer not null check (installment > 0),
  amount bigint not null check (amount > 0),
  -- due → contestee → due (maintenue) | annulee (levée par la boutique)
  status text not null default 'due' check (status in ('due', 'contestee', 'annulee')),
  dispute_reason text check (dispute_reason is null or char_length(dispute_reason) <= 280),
  answer text check (answer is null or char_length(answer) <= 280),
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  unique (order_id, installment),
  check (status <> 'contestee' or nullif(btrim(dispute_reason), '') is not null),
  foreign key (order_id, group_id) references public.shop_orders (id, group_id) on delete cascade
);

alter table public.shop_order_fees enable row level security;
revoke all on public.shop_order_fees from anon, authenticated;
grant select on public.shop_order_fees to authenticated;
create policy shop_order_fees_select on public.shop_order_fees
  for select to authenticated
  using (private.is_manager(group_id) or private.is_order_customer(order_id));

-- ---------------------------------------------------------------------------
-- Rééchelonnements
-- ---------------------------------------------------------------------------

create table public.shop_order_reschedules (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null,
  group_id uuid not null,
  installments integer not null check (installments between 1 and 52),
  periodicity text not null check (periodicity in ('hebdomadaire', 'mensuelle')),
  first_due_date date not null,
  note text check (note is null or char_length(note) <= 280),
  status text not null default 'propose' check (status in ('propose', 'accepte', 'refuse', 'retire')),
  -- Plan remplacé (archivé à l'acceptation).
  old_installments integer,
  old_periodicity text,
  old_first_due_date date,
  old_schedule_base bigint,
  proposed_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  foreign key (order_id, group_id) references public.shop_orders (id, group_id) on delete cascade
);
create unique index shop_order_reschedules_one_pending_idx
  on public.shop_order_reschedules (order_id) where status = 'propose';

alter table public.shop_order_reschedules enable row level security;
revoke all on public.shop_order_reschedules from anon, authenticated;
grant select on public.shop_order_reschedules to authenticated;
create policy shop_order_reschedules_select on public.shop_order_reschedules
  for select to authenticated
  using (private.is_manager(group_id) or private.is_order_customer(order_id));

-- ---------------------------------------------------------------------------
-- Notifications (boîte de réception dans l'application)
-- ---------------------------------------------------------------------------

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (char_length(kind) between 2 and 40),
  group_id uuid references public.groups (id) on delete cascade,
  order_id uuid references public.shop_orders (id) on delete cascade,
  label text,
  amount bigint,
  due_date date,
  -- Évite qu'une tâche quotidienne relancée envoie deux fois le même rappel.
  dedup_key text unique,
  created_at timestamptz not null default now(),
  read_at timestamptz
);
create index notifications_user_idx on public.notifications (user_id, created_at desc);

alter table public.notifications enable row level security;
revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;
create policy notifications_select_own on public.notifications
  for select to authenticated using (user_id = auth.uid());

create or replace function private.notify(
  p_user uuid,
  p_kind text,
  p_group uuid,
  p_order uuid,
  p_label text,
  p_amount bigint default null,
  p_due date default null,
  p_dedup text default null
) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_user is null then
    return;
  end if;
  insert into public.notifications (user_id, kind, group_id, order_id, label, amount, due_date, dedup_key)
  values (p_user, p_kind, p_group, p_order, p_label, p_amount, p_due, p_dedup)
  on conflict (dedup_key) do nothing;
end;
$$;

-- Bureau actif de la boutique (propriétaire, président, trésorier).
create or replace function private.notify_managers(
  p_group uuid,
  p_kind text,
  p_order uuid,
  p_label text,
  p_amount bigint default null,
  p_due date default null,
  p_dedup text default null
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid;
begin
  for v_user in
    select m.user_id from public.group_members m
    where m.group_id = p_group and m.active and m.user_id is not null
      and m.roles && array['owner', 'president', 'treasurer']::public.member_role[]
  loop
    perform private.notify(v_user, p_kind, p_group, p_order, p_label, p_amount, p_due,
                           case when p_dedup is null then null else p_dedup || ':' || v_user end);
  end loop;
end;
$$;

-- Marque des notifications comme lues (toutes si [p_ids] est NULL).
create or replace function public.mark_notifications_read(p_ids uuid[] default null) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
begin
  update public.notifications
  set read_at = now()
  where user_id = v_uid and read_at is null and (p_ids is null or id = any (p_ids));
end;
$$;

-- ---------------------------------------------------------------------------
-- Calculs : échéancier, montant dû, montant payable
-- ---------------------------------------------------------------------------

-- Plan de paiement de la commande. Sans rééchelonnement : l'acompte (s'il y
-- en a un) à la première date, puis les échéances une période plus tard
-- chacune ; après un rééchelonnement : le reste dû, réparti à partir de la
-- nouvelle première date. Le montant financé est réparti à l'unité près :
-- les premières échéances portent l'unité de plus. Même règle que
-- `Commande.plan` dans l'application.
create or replace function private.order_schedule(p_order_id uuid)
returns table (installment integer, due_date date, amount bigint)
language plpgsql stable security definer set search_path = '' as $$
declare
  v public.shop_orders;
  v_with_deposit boolean;
  v_offset integer;
  v_financed bigint;
  v_base bigint;
  v_rest bigint;
  k integer;
begin
  select * into v from public.shop_orders o where o.id = p_order_id;
  if not found or v.first_due_date is null then
    return;
  end if;
  v_with_deposit := v.rescheduled_at is null and v.deposit > 0;
  v_offset := case when v_with_deposit then 1 else 0 end;
  v_financed := v.total_amount - v.schedule_base - case when v_with_deposit then v.deposit else 0 end;
  v_base := v_financed / v.installments;
  v_rest := v_financed - v_base * v.installments;

  if v_with_deposit then
    installment := 1;
    due_date := v.first_due_date;
    amount := v.deposit;
    return next;
  end if;
  for k in 0 .. v.installments - 1 loop
    installment := k + 1 + v_offset;
    due_date := case v.periodicity
      when 'hebdomadaire' then v.first_due_date + 7 * (k + v_offset)
      else (v.first_due_date + make_interval(months => k + v_offset))::date
    end;
    amount := v_base + case when k < v_rest then 1 else 0 end;
    return next;
  end loop;
end;
$$;

-- Prix + pénalités dues (une pénalité contestée ne compte pas tant qu'elle
-- n'est pas maintenue).
create or replace function private.order_due(p_order_id uuid) returns bigint
language sql stable security definer set search_path = '' as $$
  select o.total_amount + coalesce((
    select sum(f.amount) from public.shop_order_fees f where f.order_id = o.id and f.status = 'due'
  ), 0)::bigint
  from public.shop_orders o where o.id = p_order_id
$$;

-- Montant encore payable : ni acquis, ni déclaré en attente, ni en cours
-- chez le fournisseur.
create or replace function private.order_payable(p_order_id uuid) returns bigint
language sql stable security definer set search_path = '' as $$
  select private.order_due(p_order_id)
    - coalesce((select sum(p.amount) from public.shop_order_payments p
                where p.order_id = p_order_id
                  and p.status in ('confirme', 'sequestre', 'verse', 'enAttente')), 0)::bigint
    - coalesce((select sum(i.amount) from public.payment_intents i
                where i.order_id = p_order_id and i.status = 'enCours'), 0)::bigint
$$;

create or replace function private.refresh_order_status(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.shop_orders o
  set status = 'soldee', paid_at = now(), updated_at = now()
  where o.id = p_order_id
    and o.status = 'enCours'
    and private.order_counted(o.id) >= private.order_due(o.id);
end;
$$;

-- Échéances passées (délai de grâce compris) pas entièrement couvertes.
create or replace function private.order_overdue_count(p_order_id uuid) returns integer
language sql stable security definer set search_path = '' as $$
  with s as (
    select sc.due_date, sum(sc.amount) over (order by sc.installment) as cumul
    from private.order_schedule(p_order_id) sc
  )
  select count(*)::integer
  from s, public.shop_orders o
  where o.id = p_order_id
    and s.due_date + o.grace_days < (now() at time zone 'Africa/Douala')::date
    and private.order_counted(o.id) - o.schedule_base < s.cumul
$$;

-- ---------------------------------------------------------------------------
-- Création des commandes
-- ---------------------------------------------------------------------------

create or replace function private.insert_order(
  p_product_id uuid,
  p_customer_id uuid,
  p_customer_name text,
  p_customer_phone text,
  p_message text,
  p_origin text
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_product public.shop_products;
  v_shop_name text;
  v_shop_phone text;
  v_order_id uuid;
begin
  select pr.* into v_product from public.shop_products pr where pr.id = p_product_id and pr.active;
  if not found then
    raise exception 'product_unavailable' using errcode = '22023';
  end if;
  if char_length(btrim(coalesce(p_customer_name, ''))) not between 2 and 120 then
    raise exception 'name_required' using errcode = '22023';
  end if;
  select g.name, p.contact_phone into v_shop_name, v_shop_phone
  from public.groups g join public.shop_profiles p on p.group_id = g.id
  where g.id = v_product.group_id;

  begin
    insert into public.shop_orders (
      group_id, product_id, customer_id, customer_name, customer_phone,
      shop_name, shop_phone, product_name, total_amount, installments, periodicity, message,
      deposit, late_fee, grace_days, cancellation_policy, cancellation_fee_percent,
      origin, terms_accepted_at
    ) values (
      v_product.group_id, v_product.id, p_customer_id, btrim(p_customer_name),
      private.require_cm_mobile(p_customer_phone),
      v_shop_name, v_shop_phone, v_product.name, v_product.price,
      v_product.installments, v_product.periodicity, nullif(btrim(p_message), ''),
      v_product.deposit, v_product.late_fee, v_product.grace_days,
      v_product.cancellation_policy, v_product.cancellation_fee_percent,
      p_origin, case when p_origin = 'client' then now() end
    )
    returning id into v_order_id;
  exception when unique_violation then
    raise exception 'order_already_open' using errcode = '23505';
  end;
  return v_order_id;
end;
$$;

-- Demande depuis le marché : le client accepte les conditions du plan.
drop function public.request_purchase(uuid, text, text, text);
create or replace function public.request_purchase(
  p_product_id uuid,
  p_customer_name text,
  p_customer_phone text,
  p_message text default null,
  p_accept_terms boolean default false
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_group uuid;
  v_order_id uuid;
begin
  select pr.group_id into v_group
  from public.shop_products pr join public.shop_profiles p on p.group_id = pr.group_id
  where pr.id = p_product_id and pr.active and p.listed;
  if not found then
    raise exception 'product_unavailable' using errcode = '22023';
  end if;
  if private.is_manager(v_group) then
    raise exception 'own_shop' using errcode = '22023';
  end if;
  if not coalesce(p_accept_terms, false) then
    raise exception 'terms_required' using errcode = '22023';
  end if;
  if (select count(*) from public.shop_orders
      where customer_id = v_uid and status in ('enAttente', 'enCours', 'soldee', 'litige')) >= 10 then
    raise exception 'too_many_open_orders' using errcode = '22023';
  end if;

  v_order_id := private.insert_order(p_product_id, v_uid, p_customer_name, p_customer_phone, p_message, 'client');
  insert into public.profiles (id) values (v_uid) on conflict (id) do nothing;
  return v_order_id;
end;
$$;

-- Vente créée par la boutique pour un client (avec ou sans l'application) :
-- elle attend que le client accepte les conditions depuis son lien.
create or replace function public.create_shop_sale(
  p_product_id uuid,
  p_customer_name text,
  p_customer_phone text,
  p_message text default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_group uuid;
  v_order_id uuid;
begin
  select pr.group_id into v_group from public.shop_products pr where pr.id = p_product_id;
  if not found then
    raise exception 'product_unavailable' using errcode = '22023';
  end if;
  perform private.require_manager(v_group);
  v_order_id := private.insert_order(p_product_id, null, p_customer_name, p_customer_phone, p_message, 'boutique');
  update public.shop_orders
  set pay_token = replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')
  where id = v_order_id;
  return v_order_id;
end;
$$;

-- Jeton du lien de paiement d'une commande ouverte (créé au premier appel).
create or replace function public.share_payment_link(p_order_id uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_token text;
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status not in ('enAttente', 'enCours', 'soldee', 'litige') then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  v_token := coalesce(
    v_order.pay_token,
    replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')
  );
  update public.shop_orders set pay_token = v_token where id = p_order_id;
  return v_token;
end;
$$;

-- La boutique retire une vente que le client n'a pas encore acceptée.
create or replace function public.cancel_shop_sale(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.origin <> 'boutique' or v_order.status <> 'enAttente' then
    raise exception 'order_not_pending' using errcode = '22023';
  end if;
  update public.shop_orders
  set status = 'annulee', closed_at = now(), updated_at = now(), decided_by = v_uid
  where id = p_order_id;
end;
$$;

-- Le titulaire d'un lien de paiement, connecté, rattache la commande à son
-- compte (il la retrouve dans « Mes achats »).
create or replace function public.claim_order(p_token text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders;
begin
  select * into v_order from public.shop_orders where pay_token = p_token for update;
  if not found then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  if v_order.customer_id is not null and v_order.customer_id <> v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if private.is_manager(v_order.group_id) then
    raise exception 'own_shop' using errcode = '22023';
  end if;
  begin
    update public.shop_orders set customer_id = v_uid, updated_at = now() where id = v_order.id;
  exception when unique_violation then
    raise exception 'order_already_open' using errcode = '23505';
  end;
  insert into public.profiles (id) values (v_uid) on conflict (id) do nothing;
  return v_order.id;
end;
$$;

-- La boutique répond à une demande du marché (pas à ses propres ventes).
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
  if v_order.status <> 'enAttente' or v_order.origin <> 'client' then
    raise exception 'order_not_pending' using errcode = '22023';
  end if;
  if not p_accept and nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;

  update public.shop_orders
  set status = case when p_accept then 'enCours' else 'refusee' end,
      reason = case when p_accept then null else btrim(p_reason) end,
      first_due_date = case when p_accept then (now() at time zone 'Africa/Douala')::date end,
      decided_at = now(),
      decided_by = v_uid,
      closed_at = case when p_accept then null else now() end,
      updated_at = now()
  where id = p_order_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Lien de paiement (page web publique) : lecture et acceptation
-- ---------------------------------------------------------------------------

-- Ce que voit le titulaire du lien : sa commande, ses conditions, son plan.
create or replace function public.link_order(p_token text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v public.shop_orders;
  v_reschedule public.shop_order_reschedules;
begin
  if p_token is null or p_token !~ '^[0-9a-f]{64}$' then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  select * into v from public.shop_orders where pay_token = p_token;
  if not found then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  select * into v_reschedule from public.shop_order_reschedules r
  where r.order_id = v.id and r.status = 'propose';

  return jsonb_build_object(
    'id', v.id,
    'status', v.status,
    'origin', v.origin,
    'shop_name', v.shop_name,
    'shop_phone', v.shop_phone,
    'product_name', v.product_name,
    'customer_name', v.customer_name,
    'total_amount', v.total_amount,
    'deposit', v.deposit,
    'installments', v.installments,
    'periodicity', v.periodicity,
    'late_fee', v.late_fee,
    'grace_days', v.grace_days,
    'cancellation_policy', v.cancellation_policy,
    'cancellation_fee_percent', v.cancellation_fee_percent,
    'terms_accepted_at', v.terms_accepted_at,
    'first_due_date', v.first_due_date,
    'schedule_base', v.schedule_base,
    'rescheduled_at', v.rescheduled_at,
    'due', private.order_due(v.id),
    'paid', private.order_counted(v.id),
    'payable', greatest(private.order_payable(v.id), 0),
    'pending', coalesce((select sum(i.amount) from public.payment_intents i
                         where i.order_id = v.id and i.status = 'enCours'), 0),
    'schedule', coalesce((select jsonb_agg(jsonb_build_object(
                    'installment', s.installment, 'due_date', s.due_date, 'amount', s.amount)
                    order by s.installment) from private.order_schedule(v.id) s), '[]'::jsonb),
    'reschedule', case when v_reschedule.id is null then null else jsonb_build_object(
                    'id', v_reschedule.id,
                    'installments', v_reschedule.installments,
                    'periodicity', v_reschedule.periodicity,
                    'first_due_date', v_reschedule.first_due_date,
                    'note', v_reschedule.note) end
  );
end;
$$;

-- Le client accepte les conditions d'une vente créée par la boutique :
-- l'échéancier démarre.
create or replace function public.link_accept(p_token text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v public.shop_orders;
begin
  select * into v from public.shop_orders where pay_token = p_token for update;
  if not found or p_token !~ '^[0-9a-f]{64}$' then
    raise exception 'order_not_found' using errcode = '22023';
  end if;
  if v.status <> 'enAttente' or v.origin <> 'boutique' then
    raise exception 'order_not_pending' using errcode = '22023';
  end if;
  update public.shop_orders
  set status = 'enCours',
      terms_accepted_at = now(),
      first_due_date = (now() at time zone 'Africa/Douala')::date,
      decided_at = now(),
      updated_at = now()
  where id = v.id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Boutique : espèces, remise, réponses
-- ---------------------------------------------------------------------------

-- La boutique saisit un paiement reçu en main propre : acquis tout de suite,
-- avec un reçu numéroté.
create or replace function public.record_cash_payment(
  p_order_id uuid,
  p_amount bigint,
  p_payment_date date,
  p_note text default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_id uuid;
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount > private.order_payable(p_order_id) then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;
  if p_payment_date is null or p_payment_date > (now() at time zone 'Africa/Douala')::date
     or p_payment_date < (coalesce(v_order.decided_at, v_order.created_at) at time zone 'Africa/Douala')::date then
    raise exception 'invalid_payment_date' using errcode = '22023';
  end if;

  insert into public.shop_order_payments (
    order_id, group_id, amount, method, status, payment_date, note, created_by, decided_by, decided_at
  ) values (
    p_order_id, v_order.group_id, p_amount, 'especes', 'confirme', p_payment_date,
    nullif(btrim(p_note), ''), v_uid, v_uid, now()
  )
  returning id into v_id;

  perform private.refresh_order_status(p_order_id);
  return v_id;
end;
$$;

-- La boutique peut déposer une photo de la remise (avant de la signaler).
create policy order_proofs_insert_handover on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'order-proofs'
    and storage.filename(name) like 'remise-%'
    and exists (
      select 1 from public.shop_orders o
      where o.id = private.try_uuid((storage.foldername(name))[1])
        and o.status = 'soldee'
        and private.is_manager(o.group_id)
    )
  );

drop function public.mark_order_handed_over(uuid);
create or replace function public.mark_order_handed_over(p_order_id uuid, p_photo_path text default null)
returns void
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
  if p_photo_path is not null and (
       p_photo_path not like p_order_id::text || '/remise-%'
       or not exists (select 1 from storage.objects where bucket_id = 'order-proofs' and name = p_photo_path)) then
    raise exception 'proof_required' using errcode = '22023';
  end if;
  update public.shop_orders
  set handed_over_at = coalesce(handed_over_at, now()),
      handover_photo_path = coalesce(p_photo_path, handover_photo_path),
      updated_at = now()
  where id = p_order_id;
end;
$$;

-- Le client lève son signalement : la commande reprend son cours.
create or replace function public.withdraw_order_problem(p_order_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_paid boolean;
begin
  if v_order.customer_id is distinct from v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'litige' then
    raise exception 'order_not_disputed' using errcode = '22023';
  end if;
  v_paid := private.order_counted(p_order_id) >= private.order_due(p_order_id);
  update public.shop_orders
  set status = case when v_paid then 'soldee' else 'enCours' end,
      reason = null,
      problem_answer = null,
      paid_at = case when v_paid then coalesce(paid_at, now()) end,
      updated_at = now()
  where id = p_order_id;
end;
$$;

-- La boutique répond au problème signalé (le client garde la main pour le
-- lever).
create or replace function public.answer_order_problem(p_order_id uuid, p_answer text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'litige' then
    raise exception 'order_not_disputed' using errcode = '22023';
  end if;
  if nullif(btrim(p_answer), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  update public.shop_orders set problem_answer = btrim(p_answer), updated_at = now() where id = p_order_id;
  perform private.notify(v_order.customer_id, 'reponseProbleme', v_order.group_id, v_order.id, v_order.product_name);
end;
$$;

-- ---------------------------------------------------------------------------
-- Pénalités : contestation par le client, décision de la boutique
-- ---------------------------------------------------------------------------

create or replace function public.contest_fee(p_fee_id uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_fee public.shop_order_fees;
  v_order public.shop_orders;
begin
  select * into v_fee from public.shop_order_fees where id = p_fee_id;
  if not found then
    raise exception 'fee_not_found' using errcode = '22023';
  end if;
  v_order := private.lock_order(v_fee.order_id);
  if v_order.customer_id is distinct from v_uid then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  update public.shop_order_fees
  set status = 'contestee', dispute_reason = btrim(p_reason), answer = null
  where id = p_fee_id and status = 'due';
  if not found then
    raise exception 'fee_not_due' using errcode = '22023';
  end if;
end;
$$;

create or replace function public.resolve_fee(p_fee_id uuid, p_waive boolean, p_answer text default null)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_fee public.shop_order_fees;
begin
  select * into v_fee from public.shop_order_fees where id = p_fee_id;
  if not found then
    raise exception 'fee_not_found' using errcode = '22023';
  end if;
  if not private.is_manager(v_fee.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform private.lock_order(v_fee.order_id);
  if not p_waive and nullif(btrim(p_answer), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  -- Une pénalité due peut aussi être levée d'office.
  update public.shop_order_fees
  set status = case when p_waive then 'annulee' else 'due' end,
      answer = nullif(btrim(p_answer), ''),
      decided_at = now()
  where id = p_fee_id and status in ('due', 'contestee');
  if not found then
    raise exception 'fee_not_due' using errcode = '22023';
  end if;
  perform private.refresh_order_status(v_fee.order_id);
end;
$$;

-- ---------------------------------------------------------------------------
-- Rééchelonnement
-- ---------------------------------------------------------------------------

create or replace function public.propose_reschedule(
  p_order_id uuid,
  p_installments integer,
  p_periodicity text,
  p_first_due_date date,
  p_note text default null
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_remaining bigint;
  v_id uuid;
begin
  if not private.is_manager(v_order.group_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if p_installments is null or p_installments not between 1 and 52
     or p_periodicity not in ('hebdomadaire', 'mensuelle') then
    raise exception 'invalid_plan' using errcode = '22023';
  end if;
  if p_first_due_date is null or p_first_due_date < (now() at time zone 'Africa/Douala')::date then
    raise exception 'invalid_payment_date' using errcode = '22023';
  end if;
  v_remaining := v_order.total_amount - private.order_counted(p_order_id);
  if v_remaining < p_installments::bigint * 500 then
    raise exception 'invalid_plan' using errcode = '22023';
  end if;

  -- Une proposition précédente encore ouverte est remplacée.
  update public.shop_order_reschedules set status = 'retire', decided_at = now()
  where order_id = p_order_id and status = 'propose';

  insert into public.shop_order_reschedules (
    order_id, group_id, installments, periodicity, first_due_date, note, proposed_by
  ) values (
    p_order_id, v_order.group_id, p_installments, p_periodicity, p_first_due_date,
    nullif(btrim(p_note), ''), v_uid
  ) returning id into v_id;
  return v_id;
end;
$$;

create or replace function private.apply_reschedule(p_reschedule_id uuid, p_accept boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_r public.shop_order_reschedules;
  v_order public.shop_orders;
begin
  select * into v_r from public.shop_order_reschedules where id = p_reschedule_id;
  if not found then
    raise exception 'reschedule_not_found' using errcode = '22023';
  end if;
  v_order := private.lock_order(v_r.order_id);
  select * into v_r from public.shop_order_reschedules where id = p_reschedule_id for update;
  if v_r.status <> 'propose' then
    raise exception 'reschedule_not_pending' using errcode = '22023';
  end if;
  if p_accept and v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;

  if p_accept then
    update public.shop_order_reschedules
    set status = 'accepte', decided_at = now(),
        old_installments = v_order.installments,
        old_periodicity = v_order.periodicity,
        old_first_due_date = v_order.first_due_date,
        old_schedule_base = v_order.schedule_base
    where id = p_reschedule_id;
    update public.shop_orders
    set installments = v_r.installments,
        periodicity = v_r.periodicity,
        first_due_date = v_r.first_due_date,
        schedule_base = private.order_counted(v_order.id),
        rescheduled_at = now(),
        updated_at = now()
    where id = v_order.id;
  else
    update public.shop_order_reschedules set status = 'refuse', decided_at = now() where id = p_reschedule_id;
  end if;
end;
$$;

create or replace function public.respond_reschedule(p_reschedule_id uuid, p_accept boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
begin
  if not exists (
    select 1 from public.shop_order_reschedules r
    join public.shop_orders o on o.id = r.order_id
    where r.id = p_reschedule_id and o.customer_id = v_uid
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform private.apply_reschedule(p_reschedule_id, p_accept);
end;
$$;

-- Même réponse depuis le lien de paiement (client sans compte).
create or replace function public.link_respond_reschedule(p_token text, p_reschedule_id uuid, p_accept boolean)
returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_token is null or p_token !~ '^[0-9a-f]{64}$' or not exists (
    select 1 from public.shop_order_reschedules r
    join public.shop_orders o on o.id = r.order_id
    where r.id = p_reschedule_id and o.pay_token = p_token
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform private.apply_reschedule(p_reschedule_id, p_accept);
end;
$$;

-- ---------------------------------------------------------------------------
-- Séquestre en deux temps — rôle service uniquement
-- ---------------------------------------------------------------------------

drop function public.escrow_check_payment(uuid, uuid, bigint, uuid);
drop function public.escrow_record_payment(uuid, uuid, bigint, text, text, text, uuid);

-- Ouvre l'intention de paiement après tous les contrôles (rien n'est encore
-- débité). Rejouée avec la même clé : renvoie l'état de la première.
-- Autorisé : le client de la commande, ou le titulaire du lien [p_token].
create or replace function public.escrow_open_intent(
  p_key uuid,
  p_order_id uuid,
  p_actor uuid,
  p_token text,
  p_amount bigint,
  p_operator text,
  p_phone text
) returns table (intent_status text, payment_id uuid, provider_reference text)
language plpgsql security definer set search_path = '' as $$
declare
  v_intent public.payment_intents;
  v_order public.shop_orders;
begin
  select * into v_intent from public.payment_intents where id = p_key;
  if found then
    if v_intent.order_id is distinct from p_order_id then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    return query select v_intent.status,
      (select p.id from public.shop_order_payments p where p.idempotency_key = p_key),
      v_intent.provider_reference;
    return;
  end if;

  v_order := private.lock_order(p_order_id);
  if not (v_order.customer_id = p_actor
          or (p_token is not null and v_order.pay_token = p_token)) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_order.status <> 'enCours' or v_order.terms_accepted_at is null then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount > private.order_payable(p_order_id) then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;
  if p_operator not in ('mtn', 'orange') then
    raise exception 'invalid_operator' using errcode = '22023';
  end if;

  insert into public.payment_intents (
    id, kind, group_id, order_id, actor, via_link, amount, operator, payer_phone
  ) values (
    p_key, 'commande', v_order.group_id, p_order_id, p_actor, p_token is not null, p_amount,
    p_operator, private.require_cm_mobile(p_phone)
  );
  -- « nouveau » : première ouverture, l'appelant peut solliciter le fournisseur.
  return query select 'nouveau'::text, null::uuid, null::text;
end;
$$;

-- Le fournisseur a confirmé l'encaissement : le paiement entre en séquestre.
-- Refait les contrôles sous verrou ; un refus ici fait rembourser
-- l'encaissement par l'Edge Function.
create or replace function public.escrow_record_payment(p_key uuid, p_provider_reference text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_intent public.payment_intents;
  v_order public.shop_orders;
  v_id uuid;
begin
  select * into v_intent from public.payment_intents where id = p_key and kind = 'commande';
  if not found then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_order := private.lock_order(v_intent.order_id);
  select id into v_id from public.shop_order_payments where idempotency_key = p_key;
  if v_id is not null then
    return v_id;
  end if;

  update public.payment_intents
  set status = 'reussi', provider_reference = p_provider_reference, updated_at = now()
  where id = p_key;
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if v_intent.amount > private.order_payable(v_order.id) then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;

  insert into public.shop_order_payments (
    order_id, group_id, amount, method, status, operator, payer_phone,
    provider_reference, idempotency_key, created_by
  ) values (
    v_order.id, v_order.group_id, v_intent.amount, 'application', 'sequestre', v_intent.operator,
    v_intent.payer_phone, p_provider_reference, p_key, v_intent.actor
  )
  returning id into v_id;

  perform private.refresh_order_status(v_order.id);
  return v_id;
end;
$$;

-- Échec final chez le fournisseur (ou encaissement remboursé).
create or replace function public.escrow_fail_intent(p_key uuid, p_code text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.payment_intents
  set status = 'echoue', failure_code = left(coalesce(p_code, 'failed'), 60), updated_at = now()
  where id = p_key and status <> 'reussi';
end;
$$;

-- Intentions restées en cours (réconciliation).
create or replace function public.escrow_pending_intents(p_older_than_minutes integer default 2)
returns setof public.payment_intents
language sql stable security definer set search_path = '' as $$
  select * from public.payment_intents
  where status = 'enCours' and created_at < now() - make_interval(mins => p_older_than_minutes)
  order by created_at
  limit 200
$$;

-- Paiements récents (pour comparer avec le relevé du fournisseur).
create or replace function public.escrow_recent_references(p_hours integer default 48)
returns table (key uuid, kind text, amount bigint, provider_reference text, status text)
language sql stable security definer set search_path = '' as $$
  select i.id, i.kind, i.amount, i.provider_reference, i.status
  from public.payment_intents i
  where i.created_at > now() - make_interval(hours => p_hours) and i.provider_reference is not null
$$;

-- Clé d'idempotence liée à un lien : la commande du jeton.
create or replace function public.link_order_id(p_token text) returns uuid
language sql stable security definer set search_path = '' as $$
  select id from public.shop_orders where pay_token = p_token and p_token ~ '^[0-9a-f]{64}$'
$$;

-- ---------------------------------------------------------------------------
-- Abandon : politique d'annulation appliquée — rôle service uniquement
-- ---------------------------------------------------------------------------

-- Qui peut abandonner : le client (commande en cours), ou la boutique après
-- 3 échéances impayées au-delà du délai de grâce. Renvoie ce qu'il faut pour
-- calculer la répartition (Edge Function, `repartirAbandon`).
create or replace function public.escrow_prepare_abandon(p_order_id uuid, p_actor uuid)
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
  v_is_manager boolean;
  v_payout public.shop_payout_accounts;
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

  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if v_order.customer_id is distinct from p_actor then
    if not v_is_manager then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if private.order_overdue_count(p_order_id) < 3 then
      raise exception 'abandon_not_allowed' using errcode = '22023';
    end if;
  end if;
  if exists (select 1 from public.payment_intents i where i.order_id = p_order_id and i.status = 'enCours') then
    raise exception 'payment_pending' using errcode = '22023';
  end if;

  select * into v_payout from public.shop_payout_accounts where group_id = v_order.group_id;

  return jsonb_build_object(
    'by', case when v_order.customer_id = p_actor then 'client' else 'boutique' end,
    'policy', v_order.cancellation_policy,
    'fee_percent', v_order.cancellation_fee_percent,
    'escrow', coalesce((select jsonb_agg(jsonb_build_object(
        'payment_id', p.id, 'amount', p.amount, 'reference', p.provider_reference) order by p.created_at)
        from public.shop_order_payments p
        where p.order_id = p_order_id and p.status = 'sequestre'), '[]'::jsonb),
    'offline', coalesce((select sum(p.amount) from public.shop_order_payments p
        where p.order_id = p_order_id and p.status = 'confirme'), 0),
    'payout', case when v_payout.group_id is null then null else jsonb_build_object(
        'operator', v_payout.operator, 'phone', v_payout.phone, 'holder_name', v_payout.holder_name) end
  );
end;
$$;

-- Clôt l'abandon une fois l'argent réparti.
-- `p_refunds` : `[{"payment_id", "amount", "reference"}]` (part remboursée de
-- chaque paiement en séquestre ; le reste est versé à la boutique).
create or replace function public.escrow_settle_abandon(
  p_order_id uuid,
  p_actor uuid,
  p_reason text,
  p_refunds jsonb,
  p_retained bigint,
  p_retained_reference text,
  p_credit bigint,
  p_refund_due bigint
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders := private.lock_order(p_order_id);
  v_escrow bigint;
  v_refunded bigint;
begin
  if v_order.status <> 'enCours' then
    raise exception 'order_not_active' using errcode = '22023';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  select coalesce(sum(amount), 0) into v_escrow from public.shop_order_payments
  where order_id = p_order_id and status = 'sequestre';
  select coalesce(sum((r ->> 'amount')::bigint), 0) into v_refunded
  from jsonb_array_elements(coalesce(p_refunds, '[]'::jsonb)) r;
  if v_refunded + coalesce(p_retained, 0) <> v_escrow then
    raise exception 'refund_incomplete' using errcode = '22023';
  end if;

  update public.shop_order_payments p
  set refunded_amount = (r ->> 'amount')::bigint,
      status = 'rembourse',
      payout_reference = r ->> 'reference'
  from jsonb_array_elements(coalesce(p_refunds, '[]'::jsonb)) r
  where p.id = (r ->> 'payment_id')::uuid and p.order_id = p_order_id and p.status = 'sequestre'
    and (r ->> 'amount')::bigint > 0;
  -- Ce qui reste en séquestre est la retenue : versée à la boutique.
  update public.shop_order_payments
  set status = 'verse', payout_reference = p_retained_reference
  where order_id = p_order_id and status = 'sequestre';

  update public.shop_orders
  set status = 'annulee',
      reason = btrim(p_reason),
      abandoned_by = case when customer_id = p_actor then 'client' else 'boutique' end,
      retained_amount = coalesce(p_retained, 0),
      credit_amount = coalesce(p_credit, 0),
      refund_due = coalesce(p_refund_due, 0),
      closed_at = now(),
      updated_at = now(),
      decided_by = p_actor
  where id = p_order_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Notifications d'évènements
-- ---------------------------------------------------------------------------

create or replace function private.on_order_event() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if new.status = 'enAttente' and new.origin = 'client' then
      perform private.notify_managers(new.group_id, 'nouvelleDemande', new.id, new.product_name);
    end if;
    return new;
  end if;
  if new.status is distinct from old.status then
    case new.status
      when 'enCours' then
        if old.status = 'enAttente' and new.origin = 'client' then
          perform private.notify(new.customer_id, 'demandeAcceptee', new.group_id, new.id, new.product_name);
        elsif old.status = 'enAttente' then
          perform private.notify_managers(new.group_id, 'venteAcceptee', new.id, new.product_name);
        end if;
      when 'refusee' then
        perform private.notify(new.customer_id, 'demandeRefusee', new.group_id, new.id, new.product_name);
      when 'annulee' then
        if new.abandoned_by = 'client' then
          perform private.notify_managers(new.group_id, 'abandonClient', new.id, new.product_name);
        elsif old.status <> 'enAttente' then
          perform private.notify(new.customer_id, 'commandeAnnulee', new.group_id, new.id, new.product_name);
        end if;
      when 'litige' then
        perform private.notify_managers(new.group_id, 'problemeSignale', new.id, new.product_name);
      when 'soldee' then
        perform private.notify_managers(new.group_id, 'commandeSoldee', new.id, new.product_name);
        perform private.notify(new.customer_id, 'achatSolde', new.group_id, new.id, new.product_name);
      when 'livree' then
        perform private.notify_managers(new.group_id, 'receptionConfirmee', new.id, new.product_name);
      else
        null;
    end case;
  end if;
  if new.handed_over_at is not null and old.handed_over_at is null then
    perform private.notify(new.customer_id, 'remiseSignalee', new.group_id, new.id, new.product_name);
  end if;
  return new;
end;
$$;
create trigger shop_orders_notify
  after insert or update on public.shop_orders
  for each row execute function private.on_order_event();

create or replace function private.on_payment_event() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
begin
  select * into v_order from public.shop_orders where id = new.order_id;
  if tg_op = 'INSERT' then
    if new.method = 'horsApplication' then
      perform private.notify_managers(new.group_id, 'paiementAVerifier', new.order_id, v_order.product_name, new.amount);
    elsif new.method = 'application' then
      perform private.notify_managers(new.group_id, 'paiementRecu', new.order_id, v_order.product_name, new.amount);
    elsif new.method = 'especes' then
      perform private.notify(v_order.customer_id, 'paiementEnregistre', new.group_id, new.order_id,
                             v_order.product_name, new.amount);
    end if;
  elsif new.status is distinct from old.status then
    if new.status = 'conteste' then
      perform private.notify(v_order.customer_id, 'paiementConteste', new.group_id, new.order_id,
                             v_order.product_name, new.amount);
    elsif new.status = 'confirme' then
      perform private.notify(v_order.customer_id, 'paiementConfirme', new.group_id, new.order_id,
                             v_order.product_name, new.amount);
    end if;
  end if;
  return new;
end;
$$;
create trigger shop_order_payments_notify
  after insert or update on public.shop_order_payments
  for each row execute function private.on_payment_event();

create or replace function private.on_fee_event() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
begin
  select * into v_order from public.shop_orders where id = new.order_id;
  if tg_op = 'INSERT' then
    perform private.notify(v_order.customer_id, 'penalite', new.group_id, new.order_id, v_order.product_name, new.amount);
  elsif new.status is distinct from old.status then
    if new.status = 'contestee' then
      perform private.notify_managers(new.group_id, 'penaliteContestee', new.order_id, v_order.product_name, new.amount);
    elsif old.status = 'contestee' then
      perform private.notify(v_order.customer_id,
        case when new.status = 'annulee' then 'penaliteLevee' else 'penaliteMaintenue' end,
        new.group_id, new.order_id, v_order.product_name, new.amount);
    end if;
  end if;
  update public.shop_orders set updated_at = now() where id = new.order_id;
  return new;
end;
$$;
create trigger shop_order_fees_notify
  after insert or update on public.shop_order_fees
  for each row execute function private.on_fee_event();

create or replace function private.on_reschedule_event() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_order public.shop_orders;
begin
  select * into v_order from public.shop_orders where id = new.order_id;
  if tg_op = 'INSERT' then
    perform private.notify(v_order.customer_id, 'reechelonnementPropose', new.group_id, new.order_id, v_order.product_name);
  elsif new.status is distinct from old.status and new.status in ('accepte', 'refuse') then
    perform private.notify_managers(new.group_id,
      case when new.status = 'accepte' then 'reechelonnementAccepte' else 'reechelonnementRefuse' end,
      new.order_id, v_order.product_name);
  end if;
  update public.shop_orders set updated_at = now() where id = new.order_id;
  return new;
end;
$$;
create trigger shop_order_reschedules_notify
  after insert or update on public.shop_order_reschedules
  for each row execute function private.on_reschedule_event();

-- Une intention qui change touche sa commande (même abonnement temps réel).
create or replace function private.touch_intent_order() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.order_id is not null then
    update public.shop_orders set updated_at = now() where id = new.order_id;
  end if;
  return new;
end;
$$;
create trigger payment_intents_touch_order
  after insert or update on public.payment_intents
  for each row execute function private.touch_intent_order();

-- ---------------------------------------------------------------------------
-- Tâche quotidienne : pénalités de retard et rappels
-- ---------------------------------------------------------------------------

create or replace function private.apply_late_fees() returns integer
language plpgsql security definer set search_path = '' as $$
declare
  v_today date := (now() at time zone 'Africa/Douala')::date;
  v_count integer := 0;
  r record;
begin
  for r in
    select o.id, o.group_id, o.late_fee, o.grace_days, o.schedule_base, s.installment, s.due_date,
           sum(s.amount) over (partition by o.id order by s.installment) as cumul,
           private.order_counted(o.id) as counted
    from public.shop_orders o
    cross join lateral private.order_schedule(o.id) s
    where o.status = 'enCours' and o.late_fee > 0
  loop
    if r.due_date + r.grace_days < v_today and r.counted - r.schedule_base < r.cumul then
      insert into public.shop_order_fees (order_id, group_id, installment, amount)
      values (r.id, r.group_id, r.installment, r.late_fee)
      on conflict (order_id, installment) do nothing;
      if found then
        v_count := v_count + 1;
      end if;
    end if;
  end loop;
  return v_count;
end;
$$;

-- Rappels : J-3 et jour J au client ; au-delà du délai de grâce, retard au
-- client et alerte à la boutique. Une seule fois par échéance (dedup_key).
create or replace function private.daily_reminders() returns integer
language plpgsql security definer set search_path = '' as $$
declare
  v_today date := (now() at time zone 'Africa/Douala')::date;
  v_count integer := 0;
  v_left bigint;
  r record;
begin
  for r in
    select o.id, o.group_id, o.customer_id, o.product_name, o.grace_days, o.schedule_base,
           s.installment, s.due_date, s.amount,
           sum(s.amount) over (partition by o.id order by s.installment) as cumul,
           private.order_counted(o.id) as counted
    from public.shop_orders o
    cross join lateral private.order_schedule(o.id) s
    where o.status = 'enCours'
  loop
    v_left := least(r.amount, r.cumul - (r.counted - r.schedule_base));
    continue when v_left <= 0;
    if r.due_date = v_today + 3 then
      perform private.notify(r.customer_id, 'echeanceProche', r.group_id, r.id, r.product_name, v_left, r.due_date,
                             'J3:' || r.id || ':' || r.due_date);
      v_count := v_count + 1;
    elsif r.due_date = v_today then
      perform private.notify(r.customer_id, 'echeanceAujourdhui', r.group_id, r.id, r.product_name, v_left, r.due_date,
                             'J0:' || r.id || ':' || r.due_date);
      v_count := v_count + 1;
    elsif r.due_date + r.grace_days < v_today then
      perform private.notify(r.customer_id, 'retard', r.group_id, r.id, r.product_name, v_left, r.due_date,
                             'RET:' || r.id || ':' || r.due_date);
      perform private.notify_managers(r.group_id, 'retardClient', r.id, r.product_name, v_left, r.due_date,
                                      'RETB:' || r.id || ':' || r.due_date);
      v_count := v_count + 1;
    end if;
  end loop;
  return v_count;
end;
$$;

create or replace function private.daily_jobs() returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.apply_late_fees();
  perform private.daily_reminders();
  delete from public.notifications where read_at is not null and read_at < now() - interval '90 days';
end;
$$;

-- pg_cron (si disponible sur le projet) : tous les jours à 7 h, heure de
-- Douala (6 h UTC).
do $$
begin
  create extension if not exists pg_cron;
  perform cron.schedule('djanguibook-quotidien', '0 6 * * *', 'select private.daily_jobs()');
exception when others then
  raise notice 'pg_cron indisponible (%), lancer private.daily_jobs() autrement.', sqlerrm;
end;
$$;

-- ---------------------------------------------------------------------------
-- Droits d'exécution
-- ---------------------------------------------------------------------------

revoke all on function private.notify(uuid, text, uuid, uuid, text, bigint, date, text) from public, anon, authenticated;
revoke all on function private.notify_managers(uuid, text, uuid, text, bigint, date, text) from public, anon, authenticated;
revoke all on function private.order_schedule(uuid) from public, anon, authenticated;
revoke all on function private.order_due(uuid) from public, anon, authenticated;
revoke all on function private.order_payable(uuid) from public, anon, authenticated;
revoke all on function private.refresh_order_status(uuid) from public, anon, authenticated;
revoke all on function private.order_overdue_count(uuid) from public, anon, authenticated;
revoke all on function private.insert_order(uuid, uuid, text, text, text, text) from public, anon, authenticated;
revoke all on function private.apply_reschedule(uuid, boolean) from public, anon, authenticated;
revoke all on function private.on_order_event() from public, anon, authenticated;
revoke all on function private.on_payment_event() from public, anon, authenticated;
revoke all on function private.on_fee_event() from public, anon, authenticated;
revoke all on function private.on_reschedule_event() from public, anon, authenticated;
revoke all on function private.touch_intent_order() from public, anon, authenticated;
revoke all on function private.apply_late_fees() from public, anon, authenticated;
revoke all on function private.daily_reminders() from public, anon, authenticated;
revoke all on function private.daily_jobs() from public, anon, authenticated;

revoke all on function public.request_purchase(uuid, text, text, text, boolean) from public, anon;
revoke all on function public.create_shop_sale(uuid, text, text, text) from public, anon;
revoke all on function public.share_payment_link(uuid) from public, anon;
revoke all on function public.cancel_shop_sale(uuid) from public, anon;
revoke all on function public.claim_order(text) from public, anon;
revoke all on function public.respond_purchase_request(uuid, boolean, text) from public, anon;
revoke all on function public.record_cash_payment(uuid, bigint, date, text) from public, anon;
revoke all on function public.mark_order_handed_over(uuid, text) from public, anon;
revoke all on function public.withdraw_order_problem(uuid) from public, anon;
revoke all on function public.answer_order_problem(uuid, text) from public, anon;
revoke all on function public.contest_fee(uuid, text) from public, anon;
revoke all on function public.resolve_fee(uuid, boolean, text) from public, anon;
revoke all on function public.propose_reschedule(uuid, integer, text, date, text) from public, anon;
revoke all on function public.respond_reschedule(uuid, boolean) from public, anon;
revoke all on function public.mark_notifications_read(uuid[]) from public, anon;
grant execute on function public.request_purchase(uuid, text, text, text, boolean) to authenticated;
grant execute on function public.create_shop_sale(uuid, text, text, text) to authenticated;
grant execute on function public.share_payment_link(uuid) to authenticated;
grant execute on function public.cancel_shop_sale(uuid) to authenticated;
grant execute on function public.claim_order(text) to authenticated;
grant execute on function public.respond_purchase_request(uuid, boolean, text) to authenticated;
grant execute on function public.record_cash_payment(uuid, bigint, date, text) to authenticated;
grant execute on function public.mark_order_handed_over(uuid, text) to authenticated;
grant execute on function public.withdraw_order_problem(uuid) to authenticated;
grant execute on function public.answer_order_problem(uuid, text) to authenticated;
grant execute on function public.contest_fee(uuid, text) to authenticated;
grant execute on function public.resolve_fee(uuid, boolean, text) to authenticated;
grant execute on function public.propose_reschedule(uuid, integer, text, date, text) to authenticated;
grant execute on function public.respond_reschedule(uuid, boolean) to authenticated;
grant execute on function public.mark_notifications_read(uuid[]) to authenticated;

-- Lien de paiement : lisible sans compte, avec le jeton (64 caractères
-- aléatoires). Le paiement lui-même passe par l'Edge Function.
revoke all on function public.link_order(text) from public;
revoke all on function public.link_accept(text) from public;
revoke all on function public.link_respond_reschedule(text, uuid, boolean) from public;
grant execute on function public.link_order(text) to anon, authenticated;
grant execute on function public.link_accept(text) to anon, authenticated;
grant execute on function public.link_respond_reschedule(text, uuid, boolean) to anon, authenticated;

-- Séquestre : rôle service seulement.
revoke all on function public.escrow_open_intent(uuid, uuid, uuid, text, bigint, text, text) from public, anon, authenticated;
revoke all on function public.escrow_record_payment(uuid, text) from public, anon, authenticated;
revoke all on function public.escrow_fail_intent(uuid, text) from public, anon, authenticated;
revoke all on function public.escrow_pending_intents(integer) from public, anon, authenticated;
revoke all on function public.escrow_recent_references(integer) from public, anon, authenticated;
revoke all on function public.link_order_id(text) from public, anon, authenticated;
revoke all on function public.escrow_prepare_abandon(uuid, uuid) from public, anon, authenticated;
revoke all on function public.escrow_settle_abandon(uuid, uuid, text, jsonb, bigint, text, bigint, bigint) from public, anon, authenticated;
grant execute on function public.escrow_open_intent(uuid, uuid, uuid, text, bigint, text, text) to service_role;
grant execute on function public.escrow_record_payment(uuid, text) to service_role;
grant execute on function public.escrow_fail_intent(uuid, text) to service_role;
grant execute on function public.escrow_pending_intents(integer) to service_role;
grant execute on function public.escrow_recent_references(integer) to service_role;
grant execute on function public.link_order_id(text) to service_role;
grant execute on function public.escrow_prepare_abandon(uuid, uuid) to service_role;
grant execute on function public.escrow_settle_abandon(uuid, uuid, text, jsonb, bigint, text, bigint, bigint) to service_role;

-- Temps réel.
alter publication supabase_realtime add table
  public.shop_order_fees, public.shop_order_reschedules, public.payment_intents, public.notifications;
