// Edge Function : argent de la tontine qui passe par l'application.
//
// POST { "action": "cotiser", "tourId", "nomId", "montant", "operateur", "telephone", "cleIdempotence" }
//        → { paiementId, deja, enAttente }   (cotisation validée d'office, argent en cagnotte)
// POST { "action": "suivre", "cleIdempotence" }
//        → { statut: 'enCours' | 'reussi' | 'echoue' }   (validation sur le téléphone : inscrite dès confirmation)
// POST { "action": "verser", "versementId" }
//        → { verse }   (second membre du bureau, ou bénéficiaire : envoie la cagnotte)
//
// Compte connecté (`auth: 'user'`) ; les fonctions SQL du rôle service
// contrôlent la part due, le tour, et la double validation des versements.
import { withSupabase } from 'npm:@supabase/server@1';

import { depotSequestre } from '../_shared/depot_sequestre.ts';
import { fournisseurDepuisEnvironnement } from '../_shared/fournisseur.ts';
import { lireCorps, repondre } from '../_shared/reponse.ts';
import { cotiser, suivrePaiement, verserTontine } from '../_shared/sequestre.ts';

const fournisseur = fournisseurDepuisEnvironnement();

export default {
  fetch: withSupabase({ auth: 'user' }, async (requete, ctx) => {
    const acteur = ctx.userClaims?.id;
    if (!acteur) return Response.json({ code: 'sign_in_required' }, { status: 401 });
    const corps = await lireCorps(requete);
    if (!corps) return Response.json({ code: 'invalid_request' }, { status: 400 });

    const depot = depotSequestre(ctx.supabaseAdmin);
    switch (corps.action) {
      case 'cotiser':
        return repondre('cotiser', () => cotiser(depot, fournisseur, acteur, corps));
      case 'suivre':
        return repondre('suivre', () => suivrePaiement(depot, fournisseur, acteur, corps));
      case 'verser':
        return repondre('verser', () => verserTontine(depot, fournisseur, acteur, corps));
      default:
        return Response.json({ code: 'invalid_request' }, { status: 400 });
    }
  }),
};
