-- Déclenchement de l'e-mail d'invitation depuis la base, sans réglage manuel
-- dans le tableau de bord : à chaque nouvelle invitation, `pg_net` appelle
-- l'Edge Function `send-invitation-email` avec la même charge qu'un Database
-- Webhook Supabase.
--
-- L'adresse de la fonction et le secret partagé viennent du Vault (chiffré),
-- jamais du code : ils diffèrent entre le projet de développement et celui de
-- production.
--   invitation_webhook_url     https://<ref>.supabase.co/functions/v1/send-invitation-email
--   invitation_webhook_secret  même valeur que le secret INVITATION_WEBHOOK_SECRET de la fonction
-- Tant que l'un des deux manque, aucune requête n'est envoyée et
-- l'invitation est créée normalement (le code se partage à la main).

create extension if not exists pg_net with schema extensions;

create or replace function private.notify_invitation_email() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_url text;
  v_secret text;
begin
  select decrypted_secret into v_url from vault.decrypted_secrets where name = 'invitation_webhook_url';
  select decrypted_secret into v_secret from vault.decrypted_secrets where name = 'invitation_webhook_secret';
  if coalesce(v_url, '') = '' or coalesce(v_secret, '') = '' then
    return new;
  end if;

  -- Asynchrone : la requête part après la validation de la transaction, et un
  -- échec réseau n'annule jamais l'invitation.
  perform net.http_post(
    url := v_url,
    body := jsonb_build_object(
      'type', 'INSERT',
      'schema', tg_table_schema,
      'table', tg_table_name,
      'record', to_jsonb(new),
      'old_record', null
    ),
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-webhook-secret', v_secret),
    timeout_milliseconds := 10000
  );
  return new;
end;
$$;

revoke all on function private.notify_invitation_email() from public, anon, authenticated;

create trigger group_invitations_send_email
  after insert on public.group_invitations
  for each row execute function private.notify_invitation_email();
