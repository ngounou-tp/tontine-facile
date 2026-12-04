import type { ClientDonnees } from './depot_supabase.ts';
import { type DepotSequestre, ErreurSequestre, type Operateur } from './sequestre.ts';

/** Refus métier des fonctions SQL (`raise exception '<code>'`) : relayés
 * tels quels à l'application ; toute autre erreur reste une erreur. */
const refusConnus = new Set([
  'forbidden',
  'order_not_found',
  'order_not_active',
  'order_not_paid',
  'amount_exceeds_remaining',
  'release_not_yet_allowed',
  'reason_required',
  'refund_incomplete',
  'invalid_phone',
]);

// deno-lint-ignore no-explicit-any
function verifier(error: any): void {
  if (!error) return;
  if (typeof error.message === 'string' && refusConnus.has(error.message)) {
    throw new ErreurSequestre(error.message, error.code === '42501' ? 403 : 400);
  }
  throw error;
}

/** [DepotSequestre] sur la base, avec le client du rôle service. */
export function depotSequestre(db: ClientDonnees): DepotSequestre {
  return {
    async verifierPaiement({ commandeId, acteur, montant, cle }) {
      const { data, error } = await db.rpc('escrow_check_payment', {
        p_order_id: commandeId,
        p_actor: acteur,
        p_amount: montant,
        p_idempotency_key: cle,
      });
      verifier(error);
      return (data as string | null) ?? null;
    },
    async enregistrerPaiement({ commandeId, acteur, montant, operateur, telephone, reference, cle }) {
      const { data, error } = await db.rpc('escrow_record_payment', {
        p_order_id: commandeId,
        p_actor: acteur,
        p_amount: montant,
        p_operator: operateur,
        p_payer_phone: telephone,
        p_provider_reference: reference,
        p_idempotency_key: cle,
      });
      verifier(error);
      return data as string;
    },
    async preparerVersement({ commandeId, acteur }) {
      const { data, error } = await db.rpc('escrow_prepare_release', { p_order_id: commandeId, p_actor: acteur });
      verifier(error);
      const ligne = (Array.isArray(data) ? data[0] : data) ?? {};
      return {
        montant: Number(ligne.amount ?? 0),
        operateur: (ligne.operator ?? null) as Operateur | null,
        telephone: ligne.phone ?? null,
        titulaire: ligne.holder_name ?? null,
      };
    },
    async solderVersement({ commandeId, acteur, reference }) {
      const { error } = await db.rpc('escrow_settle_release', {
        p_order_id: commandeId,
        p_actor: acteur,
        p_payout_reference: reference,
      });
      verifier(error);
    },
    async preparerRemboursement({ commandeId, acteur }) {
      const { data, error } = await db.rpc('escrow_prepare_refund', { p_order_id: commandeId, p_actor: acteur });
      verifier(error);
      // deno-lint-ignore no-explicit-any
      return ((data ?? []) as any[]).map((ligne) => ({
        paiementId: ligne.payment_id,
        montant: Number(ligne.amount),
        reference: ligne.provider_reference,
      }));
    },
    async solderRemboursement({ commandeId, acteur, motif, remboursements }) {
      const { error } = await db.rpc('escrow_settle_refund', {
        p_order_id: commandeId,
        p_actor: acteur,
        p_reason: motif,
        p_refunds: remboursements.map((r) => ({ payment_id: r.paiementId, reference: r.reference })),
      });
      verifier(error);
    },
  };
}
