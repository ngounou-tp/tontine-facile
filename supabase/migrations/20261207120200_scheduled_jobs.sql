-- Tâches planifiées (pg_cron) :
--   * tous les jours à 6 h UTC (7 h à Douala) : pénalités de retard et rappels
--     (`private.daily_jobs()`, migration 20261207120000) ;
--   * toutes les 10 minutes : réconciliation des paiements en attente, par
--     l'Edge Function `reconcile`, appelée via pg_net avec la clé secrète.
--
-- L'adresse de la fonction et la clé viennent du Vault (chiffré), jamais du
-- code : elles diffèrent entre dev et prod. À créer une fois par projet :
--   select vault.create_secret('https://<ref>.supabase.co/functions/v1/reconcile', 'reconcile_url');
--   select vault.create_secret('<clé sb_secret_… du projet>', 'supabase_secret_key');
-- Tant que l'une manque, la réconciliation planifiée ne fait rien (l'appel
-- manuel reste possible).

create or replace function private.call_reconcile() returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_url text;
  v_key text;
begin
  -- Rien à réconcilier : pas d'appel réseau.
  if not exists (select 1 from public.payment_intents where status = 'enCours') then
    return;
  end if;
  select decrypted_secret into v_url from vault.decrypted_secrets where name = 'reconcile_url';
  select decrypted_secret into v_key from vault.decrypted_secrets where name = 'supabase_secret_key';
  if coalesce(v_url, '') = '' or coalesce(v_key, '') = '' then
    return;
  end if;
  perform net.http_post(
    url := v_url,
    body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'apikey', v_key),
    timeout_milliseconds := 30000
  );
end;
$$;
revoke all on function private.call_reconcile() from public, anon, authenticated;

do $$
begin
  perform cron.schedule('djanguibook-reconciliation', '*/10 * * * *', 'select private.call_reconcile()');
exception when others then
  raise notice 'pg_cron indisponible (%), réconciliation planifiée non installée.', sqlerrm;
end;
$$;
