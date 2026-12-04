-- Aides pour les tests pgTAP : créer des comptes et « se connecter » en
-- tant que l'un d'eux (rôle `authenticated` + claims JWT), comme le fait
-- PostgREST pour une vraie requête.
--
-- Installées par `supabase/tests/run_dev.sh` dans le projet de DÉVELOPPEMENT
-- uniquement (schéma `tests`, non exposé par l'API), jamais en production.
-- Chaque fichier de test tourne dans une transaction annulée à la fin : les
-- comptes et groupes qu'il crée ne restent pas dans la base.
create schema if not exists tests;

create or replace function tests.create_user(p_email text) returns uuid
language sql as $$
  -- Sur Supabase, `auth.users.id` n'a pas de valeur par défaut.
  insert into auth.users (id, email, aud, role)
  values (gen_random_uuid(), p_email, 'authenticated', 'authenticated')
  returning id
$$;

create or replace function tests.authenticate_as(p_user_id uuid) returns void
language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config(
    'request.jwt.claims',
    json_build_object('sub', p_user_id, 'role', 'authenticated')::text,
    true
  );
end;
$$;

create or replace function tests.authenticate_as_anon() returns void
language plpgsql as $$
begin
  perform set_config('role', 'anon', true);
  perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
end;
$$;

create or replace function tests.clear_authentication() returns void
language plpgsql as $$
begin
  perform set_config('role', 'postgres', true);
  perform set_config('request.jwt.claims', '', true);
end;
$$;

grant usage on schema tests to anon, authenticated, service_role;
grant execute on all functions in schema tests to anon, authenticated, service_role;

-- Rôle service (fonctions Edge) : contourne la RLS, seul autorisé sur les
-- fonctions `escrow_*`.
create or replace function tests.authenticate_as_service_role() returns void
language plpgsql as $$
begin
  perform set_config('role', 'service_role', true);
  perform set_config('request.jwt.claims', json_build_object('role', 'service_role')::text, true);
end;
$$;

grant execute on function tests.authenticate_as_service_role() to anon, authenticated, service_role;
