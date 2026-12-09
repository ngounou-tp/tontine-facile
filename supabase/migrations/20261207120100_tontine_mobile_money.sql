-- Tontine : cotiser par Mobile Money dans l'application, et verser la
-- cagnotte au bénéficiaire du tour avec deux validations.
--
--   * Un membre paie sa part du tour en cours : la cotisation est validée
--     d'office (plus de déclaration ni de preuve), l'argent est gardé dans la
--     cagnotte du tour.
--   * Le numéro de versement est saisi par le membre lui-même (le bureau ne
--     peut pas le changer : pas de détournement possible).
--   * Versement : un membre du bureau le prépare ; un SECOND membre du bureau,
--     ou le bénéficiaire lui-même, l'approuve ; l'Edge Function envoie
--     l'argent ; le tour passe à « remis » avec la référence du fournisseur.
--   * La cagnotte se calcule sur les encaissements confirmés par le
--     fournisseur (`payment_intents`, écrits par le rôle service seulement),
--     jamais sur des lignes saisies à la main.

alter table public.tontine_contributions
  add column method text not null default 'manuel' check (method in ('manuel', 'application')),
  add column provider_reference text,
  add column idempotency_key uuid unique,
  add constraint tontine_contributions_application_check
    check (method <> 'application' or (idempotency_key is not null and provider_reference is not null));

-- Une cotisation « payée dans l'application » ne s'écrit que par le rôle
-- service (Edge Function), jamais par un membre du bureau.
create or replace function private.guard_app_contribution() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.method = 'application' and coalesce(auth.role(), '') <> 'service_role' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return new;
end;
$$;
revoke all on function private.guard_app_contribution() from public, anon, authenticated;
create trigger tontine_contributions_guard_app
  before insert or update on public.tontine_contributions
  for each row execute function private.guard_app_contribution();

alter table public.group_members
  add column payout_operator text check (payout_operator is null or payout_operator in ('mtn', 'orange')),
  add column payout_phone text check (payout_phone is null or payout_phone ~ '^6[0-9]{8}$'),
  add column payout_updated_at timestamptz;

-- Le membre enregistre (ou retire) son propre numéro de versement.
create or replace function public.set_my_payout_number(p_group_id uuid, p_operator text, p_phone text)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
begin
  if p_phone is not null and p_operator not in ('mtn', 'orange') then
    raise exception 'invalid_operator' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.tontine_payouts t
    join public.group_members m on m.id = t.beneficiary_member_id
    where m.group_id = p_group_id and m.user_id = v_uid and t.status = 'enAttente'
  ) then
    raise exception 'payout_pending' using errcode = '22023';
  end if;
  update public.group_members
  set payout_operator = case when p_phone is null then null else p_operator end,
      payout_phone = case when p_phone is null then null else private.require_cm_mobile(p_phone) end,
      payout_updated_at = now()
  where group_id = p_group_id and user_id = v_uid;
  if not found then
    raise exception 'forbidden' using errcode = '42501';
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Versements de la cagnotte
-- ---------------------------------------------------------------------------

create table public.tontine_payouts (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups (id) on delete cascade,
  turn_id uuid not null,
  beneficiary_member_id uuid not null,
  amount bigint not null check (amount > 0),
  operator text not null check (operator in ('mtn', 'orange')),
  phone text not null check (phone ~ '^6[0-9]{8}$'),
  status text not null default 'enAttente' check (status in ('enAttente', 'verse', 'annule')),
  requested_by uuid not null references auth.users (id),
  approved_by uuid references auth.users (id),
  payout_reference text,
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  check (status <> 'verse' or (approved_by is not null and payout_reference is not null)),
  foreign key (turn_id, group_id) references public.tontine_turns (id, group_id) on delete restrict,
  foreign key (beneficiary_member_id, group_id) references public.group_members (id, group_id) on delete restrict
);
create unique index tontine_payouts_one_open_idx
  on public.tontine_payouts (turn_id, beneficiary_member_id) where status in ('enAttente', 'verse');

alter table public.tontine_payouts enable row level security;
revoke all on public.tontine_payouts from anon, authenticated;
grant select on public.tontine_payouts to authenticated;
create policy tontine_payouts_select on public.tontine_payouts
  for select to authenticated using (private.is_member(group_id));

-- Cagnotte disponible d'un tour : encaissé dans l'application pour ce tour,
-- moins ce qui est déjà versé ou en attente de versement.
create or replace function private.turn_pot(p_turn_id uuid) returns bigint
language sql stable security definer set search_path = '' as $$
  select coalesce((select sum(i.amount) from public.payment_intents i
                   where i.kind = 'tontine' and i.turn_id = p_turn_id and i.status = 'reussi'), 0)::bigint
       - coalesce((select sum(t.amount) from public.tontine_payouts t
                   where t.turn_id = p_turn_id and t.status in ('enAttente', 'verse')), 0)::bigint
$$;

-- Cagnotte de chaque tour, pour l'affichage.
create or replace function public.tontine_pots(p_group_id uuid)
returns table (turn_id uuid, collected bigint, paid_out bigint, pending bigint)
language sql stable security definer set search_path = '' as $$
  select t.id,
         coalesce((select sum(i.amount) from public.payment_intents i
                   where i.kind = 'tontine' and i.turn_id = t.id and i.status = 'reussi'), 0)::bigint,
         coalesce((select sum(p.amount) from public.tontine_payouts p
                   where p.turn_id = t.id and p.status = 'verse'), 0)::bigint,
         coalesce((select sum(p.amount) from public.tontine_payouts p
                   where p.turn_id = t.id and p.status = 'enAttente'), 0)::bigint
  from public.tontine_turns t
  where t.group_id = p_group_id and private.is_member(p_group_id)
$$;

-- Le bureau prépare le versement du tour : une ligne par détenteur du nom,
-- au prorata de sa part. Chaque détenteur doit avoir enregistré son numéro.
create or replace function public.request_turn_payout(p_turn_id uuid) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_turn public.tontine_turns;
  v_pot bigint;
  v_given bigint := 0;
  v_count integer := 0;
  v_total integer;
  r record;
  v_amount bigint;
begin
  select * into v_turn from public.tontine_turns where id = p_turn_id for update;
  if not found then
    raise exception 'turn_not_found' using errcode = '22023';
  end if;
  perform private.require_manager(v_turn.group_id);
  if v_turn.status not in ('aVenir', 'enCours') then
    raise exception 'turn_closed' using errcode = '22023';
  end if;
  v_pot := private.turn_pot(p_turn_id);
  if v_pot <= 0 then
    raise exception 'pot_empty' using errcode = '22023';
  end if;
  select count(*) into v_total from public.tontine_name_shares s where s.name_id = v_turn.name_id;
  if v_total = 0 then
    raise exception 'turn_without_beneficiary' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.tontine_name_shares s
    join public.group_members m on m.id = s.member_id
    where s.name_id = v_turn.name_id and (m.payout_phone is null or m.payout_operator is null)
  ) then
    raise exception 'payout_account_missing' using errcode = '22023';
  end if;

  for r in
    select s.member_id, s.fraction, m.payout_operator, m.payout_phone
    from public.tontine_name_shares s
    join public.group_members m on m.id = s.member_id
    where s.name_id = v_turn.name_id
    order by s.fraction desc, s.member_id
  loop
    v_count := v_count + 1;
    v_amount := case when v_count = v_total then v_pot - v_given else floor(v_pot * r.fraction)::bigint end;
    v_given := v_given + v_amount;
    continue when v_amount <= 0;
    insert into public.tontine_payouts (
      group_id, turn_id, beneficiary_member_id, amount, operator, phone, requested_by
    ) values (
      v_turn.group_id, p_turn_id, r.member_id, v_amount, r.payout_operator, r.payout_phone, v_uid
    );
    perform private.notify(
      (select m.user_id from public.group_members m where m.id = r.member_id),
      'versementTontinePrepare', v_turn.group_id, null,
      (select g.name from public.groups g where g.id = v_turn.group_id), v_amount);
  end loop;
  return v_count;
end;
$$;

create or replace function public.cancel_turn_payout(p_payout_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_payout public.tontine_payouts;
begin
  select * into v_payout from public.tontine_payouts where id = p_payout_id for update;
  if not found then
    raise exception 'payout_not_found' using errcode = '22023';
  end if;
  perform private.require_manager(v_payout.group_id);
  if v_payout.status <> 'enAttente' then
    raise exception 'payout_not_pending' using errcode = '22023';
  end if;
  update public.tontine_payouts set status = 'annule', decided_at = now() where id = p_payout_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Rôle service : cotisation dans l'application, approbation du versement
-- ---------------------------------------------------------------------------

-- Part due par ce membre pour ce nom sur ce tour, et déjà réglée (validée,
-- déclarée en attente, ou en cours chez le fournisseur).
create or replace function private.tontine_share_left(p_turn_id uuid, p_name_id uuid, p_member_id uuid)
returns table (due bigint, settled bigint)
language sql stable security definer set search_path = '' as $$
  select round(st.amount_per_name * s.fraction)::bigint,
         (coalesce((select sum(c.amount_paid) from public.tontine_contributions c
                    where c.turn_id = p_turn_id and c.name_id = p_name_id and c.member_id = p_member_id
                      and c.status = 'validee'), 0)
          + coalesce((select sum(d.amount_declared) from public.tontine_declarations d
                      where d.turn_id = p_turn_id and d.name_id = p_name_id and d.member_id = p_member_id
                        and d.status = 'enAttente'), 0)
          + coalesce((select sum(i.amount) from public.payment_intents i
                      where i.turn_id = p_turn_id and i.name_id = p_name_id and i.member_id = p_member_id
                        and i.status = 'enCours'), 0))::bigint
  from public.tontine_name_shares s
  join public.tontine_settings st on st.group_id = s.group_id
  where s.name_id = p_name_id and s.member_id = p_member_id
$$;

create or replace function public.tontine_open_intent(
  p_key uuid,
  p_turn_id uuid,
  p_name_id uuid,
  p_actor uuid,
  p_amount bigint,
  p_operator text,
  p_phone text
) returns table (intent_status text, contribution_id uuid, provider_reference text)
language plpgsql security definer set search_path = '' as $$
declare
  v_intent public.payment_intents;
  v_turn public.tontine_turns;
  v_member uuid;
  v_due bigint;
  v_settled bigint;
begin
  select * into v_intent from public.payment_intents where id = p_key;
  if found then
    if v_intent.turn_id is distinct from p_turn_id then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    return query select v_intent.status,
      (select c.id from public.tontine_contributions c where c.idempotency_key = p_key),
      v_intent.provider_reference;
    return;
  end if;

  select * into v_turn from public.tontine_turns where id = p_turn_id for update;
  if not found then
    raise exception 'turn_not_found' using errcode = '22023';
  end if;
  if v_turn.status not in ('aVenir', 'enCours') then
    raise exception 'turn_closed' using errcode = '22023';
  end if;
  select m.id into v_member from public.group_members m
  where m.group_id = v_turn.group_id and m.user_id = p_actor and m.active;
  if v_member is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select l.due, l.settled into v_due, v_settled from private.tontine_share_left(p_turn_id, p_name_id, v_member) l;
  if v_due is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount > v_due - v_settled then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;
  if p_operator not in ('mtn', 'orange') then
    raise exception 'invalid_operator' using errcode = '22023';
  end if;

  insert into public.payment_intents (
    id, kind, group_id, turn_id, name_id, member_id, actor, amount, operator, payer_phone
  ) values (
    p_key, 'tontine', v_turn.group_id, p_turn_id, p_name_id, v_member, p_actor, p_amount,
    p_operator, private.require_cm_mobile(p_phone)
  );
  -- « nouveau » : première ouverture, l'appelant peut solliciter le fournisseur.
  return query select 'nouveau'::text, null::uuid, null::text;
end;
$$;

-- Encaissement confirmé : cotisation validée d'office, argent en cagnotte.
create or replace function public.tontine_record_payment(p_key uuid, p_provider_reference text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_intent public.payment_intents;
  v_turn public.tontine_turns;
  v_due bigint;
  v_settled bigint;
  v_id uuid;
begin
  select * into v_intent from public.payment_intents where id = p_key and kind = 'tontine';
  if not found then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  select * into v_turn from public.tontine_turns where id = v_intent.turn_id for update;
  select c.id into v_id from public.tontine_contributions c where c.idempotency_key = p_key;
  if v_id is not null then
    return v_id;
  end if;

  update public.payment_intents
  set status = 'reussi', provider_reference = p_provider_reference, updated_at = now()
  where id = p_key;
  if v_turn.status not in ('aVenir', 'enCours') then
    raise exception 'turn_closed' using errcode = '22023';
  end if;
  select l.due, l.settled into v_due, v_settled
  from private.tontine_share_left(v_intent.turn_id, v_intent.name_id, v_intent.member_id) l;
  if v_intent.amount > v_due - v_settled then
    raise exception 'amount_exceeds_remaining' using errcode = '22023';
  end if;

  insert into public.tontine_contributions (
    group_id, turn_id, name_id, member_id, amount_due, amount_paid, payment_date,
    origin, status, author_id, method, provider_reference, idempotency_key
  ) values (
    v_intent.group_id, v_intent.turn_id, v_intent.name_id, v_intent.member_id, v_due, v_intent.amount,
    (now() at time zone 'Africa/Douala')::date, 'membre', 'validee', v_intent.actor,
    'application', p_provider_reference, p_key
  ) returning id into v_id;
  return v_id;
end;
$$;

-- Avant d'envoyer l'argent : le versement est en attente et l'approbateur
-- est un SECOND membre du bureau (pas celui qui l'a préparé), ou le
-- bénéficiaire lui-même.
create or replace function public.tontine_prepare_payout(p_payout_id uuid, p_actor uuid)
returns table (amount bigint, operator text, phone text, holder_name text)
language plpgsql security definer set search_path = '' as $$
declare
  v_payout public.tontine_payouts;
  v_beneficiary public.group_members;
  v_is_manager boolean;
begin
  select * into v_payout from public.tontine_payouts where id = p_payout_id;
  if not found then
    raise exception 'payout_not_found' using errcode = '22023';
  end if;
  if v_payout.status <> 'enAttente' then
    raise exception 'payout_not_pending' using errcode = '22023';
  end if;
  select * into v_beneficiary from public.group_members where id = v_payout.beneficiary_member_id;
  select exists (
    select 1 from public.group_members m
    where m.group_id = v_payout.group_id and m.user_id = p_actor and m.active
      and m.roles && array['owner', 'president', 'treasurer']::public.member_role[]
  ) into v_is_manager;

  if not ((v_is_manager and p_actor <> v_payout.requested_by) or v_beneficiary.user_id = p_actor) then
    raise exception 'second_approval_required' using errcode = '42501';
  end if;
  -- Le numéro a pu changer depuis la préparation : on verse au numéro figé
  -- dans la demande, et seulement s'il est toujours celui du membre.
  if v_beneficiary.payout_phone is distinct from v_payout.phone then
    raise exception 'payout_account_changed' using errcode = '22023';
  end if;
  return query select v_payout.amount, v_payout.operator, v_payout.phone, v_beneficiary.full_name;
end;
$$;

create or replace function public.tontine_settle_payout(p_payout_id uuid, p_actor uuid, p_reference text)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_payout public.tontine_payouts;
begin
  select * into v_payout from public.tontine_payouts where id = p_payout_id for update;
  if v_payout.status <> 'enAttente' then
    raise exception 'payout_not_pending' using errcode = '22023';
  end if;
  update public.tontine_payouts
  set status = 'verse', approved_by = p_actor, payout_reference = p_reference, decided_at = now()
  where id = p_payout_id;
  -- Plus rien en attente pour ce tour : il est remis.
  if not exists (select 1 from public.tontine_payouts where turn_id = v_payout.turn_id and status = 'enAttente') then
    update public.tontine_turns
    set status = 'remis',
        amount_paid_out = (select sum(t.amount) from public.tontine_payouts t
                           where t.turn_id = v_payout.turn_id and t.status = 'verse')
    where id = v_payout.turn_id;
  end if;
  perform private.notify(
    (select m.user_id from public.group_members m where m.id = v_payout.beneficiary_member_id),
    'versementTontineEffectue', v_payout.group_id, null,
    (select g.name from public.groups g where g.id = v_payout.group_id), v_payout.amount);
end;
$$;

-- ---------------------------------------------------------------------------
-- Droits
-- ---------------------------------------------------------------------------

revoke all on function private.turn_pot(uuid) from public, anon, authenticated;
revoke all on function private.tontine_share_left(uuid, uuid, uuid) from public, anon, authenticated;

revoke all on function public.set_my_payout_number(uuid, text, text) from public, anon;
revoke all on function public.tontine_pots(uuid) from public, anon;
revoke all on function public.request_turn_payout(uuid) from public, anon;
revoke all on function public.cancel_turn_payout(uuid) from public, anon;
grant execute on function public.set_my_payout_number(uuid, text, text) to authenticated;
grant execute on function public.tontine_pots(uuid) to authenticated;
grant execute on function public.request_turn_payout(uuid) to authenticated;
grant execute on function public.cancel_turn_payout(uuid) to authenticated;

revoke all on function public.tontine_open_intent(uuid, uuid, uuid, uuid, bigint, text, text) from public, anon, authenticated;
revoke all on function public.tontine_record_payment(uuid, text) from public, anon, authenticated;
revoke all on function public.tontine_prepare_payout(uuid, uuid) from public, anon, authenticated;
revoke all on function public.tontine_settle_payout(uuid, uuid, text) from public, anon, authenticated;
grant execute on function public.tontine_open_intent(uuid, uuid, uuid, uuid, bigint, text, text) to service_role;
grant execute on function public.tontine_record_payment(uuid, text) to service_role;
grant execute on function public.tontine_prepare_payout(uuid, uuid) to service_role;
grant execute on function public.tontine_settle_payout(uuid, uuid, text) to service_role;

alter publication supabase_realtime add table public.tontine_payouts;
