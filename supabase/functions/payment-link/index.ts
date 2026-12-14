// Edge Function : paiement depuis un lien partagé par la boutique, pour un
// client qui n'a pas l'application (page web publique `/p/<jeton>`).
//
// POST { "action": "payer", "jeton", "montant", "operateur", "telephone", "cleIdempotence" }
//        → { paiementId, deja, enAttente }
// POST { "action": "etat" }
//        → { mode: simule|mesomb|indisponible, joignable, enDirect? } (aucun argent ne bouge)
//
// Accès : clé publishable de l'application (`auth: 'publishable'`) — aucun
// compte. L'autorisation vient du jeton du lien (64 caractères aléatoires,
// propre à une commande) ; la lecture de la commande et l'acceptation des
// conditions passent par les fonctions SQL `link_order` / `link_accept`.
// Le paiement suit exactement les mêmes contrôles qu'un client connecté
// (montant ≤ reste dû, commande en cours, conditions acceptées).
import { withSupabase } from 'npm:@supabase/server@1';

import { depotSequestre } from '../_shared/depot_sequestre.ts';
import { etatFournisseurDepuisEnvironnement, fournisseurDepuisEnvironnement } from '../_shared/fournisseur.ts';
import { lireCorps, repondre } from '../_shared/reponse.ts';
import { payerParLien } from '../_shared/sequestre.ts';

const fournisseur = fournisseurDepuisEnvironnement();
const etatFournisseur = etatFournisseurDepuisEnvironnement();

export default {
  fetch: withSupabase({ auth: 'publishable' }, async (requete, ctx) => {
    const corps = await lireCorps(requete);
    // POST { "action": "etat" } → { mode: simule|mesomb|indisponible, joignable, enDirect? }
    // Affiché par l'application hors production : simulé ou argent réel ?
    if (corps?.action === 'etat') return Response.json(await etatFournisseur());
    if (!corps || corps.action !== 'payer') return Response.json({ code: 'invalid_request' }, { status: 400 });
    return repondre('payment-link', () => payerParLien(depotSequestre(ctx.supabaseAdmin), fournisseur, corps));
  }),
};
