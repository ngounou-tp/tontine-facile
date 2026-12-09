// Edge Function : paiements « dans l'application » des achats à crédit,
// avec séquestre. Appelée par l'application, au nom du compte connecté.
//
// POST { "action": "payer",      "commandeId", "montant", "operateur", "telephone", "cleIdempotence" }
//        → { paiementId, deja, enAttente }   (enAttente : le client valide encore sur son téléphone)
// POST { "action": "liberer",    "commandeId" }           (réception confirmée)
// POST { "action": "annuler",    "commandeId", "motif" }  (boutique ; rembourse tout le séquestre)
// POST { "action": "abandonner", "commandeId", "motif" }  (client, ou boutique après 3 échéances
//                                                          impayées : politique d'annulation)
//
// Le jeton de l'utilisateur est vérifié (`auth: 'user'`) ; son identifiant
// est passé aux fonctions SQL du rôle service, qui contrôlent qui a le droit
// de faire quoi, sous verrou.
//
// Fournisseur : voir `_shared/fournisseur.ts` (simulé en dev, MeSomb sinon).
import { withSupabase } from 'npm:@supabase/server@1';

import { depotSequestre } from '../_shared/depot_sequestre.ts';
import { fournisseurDepuisEnvironnement } from '../_shared/fournisseur.ts';
import { lireCorps, repondre } from '../_shared/reponse.ts';
import { abandonner, annuler, liberer, payer } from '../_shared/sequestre.ts';

const fournisseur = fournisseurDepuisEnvironnement();

export default {
  fetch: withSupabase({ auth: 'user' }, async (requete, ctx) => {
    const acteur = ctx.userClaims?.id;
    if (!acteur) return Response.json({ code: 'sign_in_required' }, { status: 401 });
    const corps = await lireCorps(requete);
    if (!corps) return Response.json({ code: 'invalid_request' }, { status: 400 });

    const depot = depotSequestre(ctx.supabaseAdmin);
    switch (corps.action) {
      case 'payer':
        return repondre('payer', () => payer(depot, fournisseur, acteur, corps));
      case 'liberer':
        return repondre('liberer', () => liberer(depot, fournisseur, acteur, corps));
      case 'annuler':
        return repondre('annuler', () => annuler(depot, fournisseur, acteur, corps));
      case 'abandonner':
        return repondre('abandonner', () => abandonner(depot, fournisseur, acteur, corps));
      default:
        return Response.json({ code: 'invalid_request' }, { status: 400 });
    }
  }),
};
