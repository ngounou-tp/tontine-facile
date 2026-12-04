// Edge Function : paiements « dans l'application » des achats à crédit,
// avec séquestre. Appelée par l'application, au nom du compte connecté.
//
// POST { "action": "payer",   "commandeId", "montant", "operateur", "telephone", "cleIdempotence" }
// POST { "action": "liberer", "commandeId" }            (réception confirmée)
// POST { "action": "annuler", "commandeId", "motif" }   (boutique ; rembourse le séquestre)
//
// Le jeton de l'utilisateur est vérifié (`auth: 'user'`) ; son identifiant
// est passé aux fonctions SQL `escrow_*`, réservées au rôle service, qui
// contrôlent qui a le droit de faire quoi, sous verrou.
//
// Secrets :
//   PAIEMENTS_SIMULES  `true` sur le projet de développement : aucun argent
//                      ne bouge (voir `fournisseurSimule`). Absent : le
//                      fournisseur réel (MeSomb) — tant qu'il n'est pas
//                      branché, le paiement dans l'application est refusé
//                      avec `provider_not_configured`.
import { withSupabase } from 'npm:@supabase/server@1';

import { depotSequestre } from '../_shared/depot_sequestre.ts';
import {
  annuler,
  ErreurSequestre,
  fournisseurIndisponible,
  fournisseurSimule,
  liberer,
  payer,
} from '../_shared/sequestre.ts';

const fournisseur = Deno.env.get('PAIEMENTS_SIMULES') === 'true' ? fournisseurSimule() : fournisseurIndisponible();

export default {
  fetch: withSupabase({ auth: 'user' }, async (requete, ctx) => {
    if (requete.method !== 'POST') return Response.json({ code: 'method_not_allowed' }, { status: 405 });
    const acteur = ctx.userClaims?.id;
    if (!acteur) return Response.json({ code: 'sign_in_required' }, { status: 401 });

    let corps: Record<string, unknown>;
    try {
      corps = await requete.json();
    } catch {
      return Response.json({ code: 'invalid_request' }, { status: 400 });
    }

    const depot = depotSequestre(ctx.supabaseAdmin);
    try {
      switch (corps.action) {
        case 'payer':
          return Response.json(await payer(depot, fournisseur, acteur, corps));
        case 'liberer':
          return Response.json(await liberer(depot, fournisseur, acteur, corps));
        case 'annuler':
          return Response.json(await annuler(depot, fournisseur, acteur, corps));
        default:
          return Response.json({ code: 'invalid_request' }, { status: 400 });
      }
    } catch (erreur) {
      if (erreur instanceof ErreurSequestre) {
        return Response.json({ code: erreur.code }, { status: erreur.statut });
      }
      console.error('marketplace-escrow', corps.action, erreur);
      return Response.json({ code: 'internal_error' }, { status: 500 });
    }
  }),
};
