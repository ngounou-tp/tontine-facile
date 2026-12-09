// Edge Function : réconciliation des paiements dans l'application.
//
// Chaque intention restée « en cours » (le client tardait à valider, réseau
// coupé…) est tranchée d'après le fournisseur : inscrite si l'encaissement a
// réussi, close sinon. C'est la source de vérité ; aucun webhook n'est
// nécessaire pour ne rien perdre.
//
// Appelée par la base (pg_cron + pg_net, toutes les 10 minutes, voir la
// migration `20261207120200_scheduled_jobs.sql`) avec la clé secrète du
// projet : `auth: 'secret'`, jamais par l'application.
import { withSupabase } from 'npm:@supabase/server@1';

import { depotSequestre } from '../_shared/depot_sequestre.ts';
import { fournisseurDepuisEnvironnement } from '../_shared/fournisseur.ts';
import { repondre } from '../_shared/reponse.ts';
import { reconcilier } from '../_shared/sequestre.ts';

const fournisseur = fournisseurDepuisEnvironnement();

export default {
  fetch: withSupabase({ auth: 'secret' }, (_requete, ctx) =>
    repondre('reconcile', () => reconcilier(depotSequestre(ctx.supabaseAdmin), fournisseur))),
};
