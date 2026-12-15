-- Suppression de compte : ce qui l'empêche, en un seul endroit.
--
-- L'application ne propose « Supprimer mon compte » que lorsque rien ne s'y
-- oppose (`my_account_deletion_blockers()` vide) ; `delete_my_account()`
-- applique exactement les mêmes règles, qui ne peuvent donc plus diverger :
--   * `open_orders` : un achat du compte, ou une commande d'une boutique
--     qu'il est seul à gérer, est encore ouvert (argent en jeu) ;
--   * `transfer_ownership_required` : il est le seul propriétaire actif d'un
--     groupe où d'autres personnes ont un compte (nommer un autre
--     propriétaire d'abord : l'approbation du groupe passe par là).

create or replace function private.account_deletion_blockers(p_uid uuid) returns text[]
language sql stable security definer set search_path = '' as $$
  select array_remove(array[
    case when exists (
      select 1 from public.shop_orders o
      where o.status in ('enCours', 'soldee', 'litige')
        and (
          o.customer_id = p_uid
          or exists (
            select 1 from public.group_members moi
            where moi.group_id = o.group_id and moi.user_id = p_uid
              and not exists (
                select 1 from public.group_members autre
                where autre.group_id = o.group_id and autre.user_id is not null and autre.user_id <> p_uid
              )
          )
        )
    ) then 'open_orders' end,
    case when exists (
      select 1
      from public.group_members moi
      where moi.user_id = p_uid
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
    ) then 'transfer_ownership_required' end
  ], null);
$$;

revoke all on function private.account_deletion_blockers(uuid) from public, anon, authenticated;

-- Ce qui empêche le compte connecté d'être supprimé (vide : rien).
create or replace function public.my_account_deletion_blockers() returns text[]
language plpgsql stable security definer set search_path = '' as $$
begin
  return private.account_deletion_blockers(private.require_user());
end;
$$;

revoke all on function public.my_account_deletion_blockers() from public, anon;
grant execute on function public.my_account_deletion_blockers() to authenticated;

create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := private.require_user();
  v_obstacles text[] := private.account_deletion_blockers(v_uid);
begin
  -- Dans l'ordre historique : l'argent en jeu d'abord.
  if 'open_orders' = any(v_obstacles) then
    raise exception 'open_orders' using errcode = '55000';
  end if;
  if 'transfer_ownership_required' = any(v_obstacles) then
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

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
