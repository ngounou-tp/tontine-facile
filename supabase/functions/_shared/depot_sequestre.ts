import type { ClientDonnees } from './depot_supabase.ts';
import {
  type AbandonPrepare,
  type CanalEncaissement,
  type DepotSequestre,
  ErreurSequestre,
  type EtatIntention,
  type Operateur,
} from './sequestre.ts';

/** Refus métier des fonctions SQL (`raise exception '<code>'`) : relayés
 * tels quels à l'application ; toute autre erreur reste une erreur. */
const refusConnus = new Set([
  'forbidden',
  'invalid_request',
  'invalid_operator',
  'order_not_found',
  'order_not_active',
  'order_not_paid',
  'amount_exceeds_remaining',
  'release_not_yet_allowed',
  'reason_required',
  'refund_incomplete',
  'invalid_phone',
  'abandon_not_allowed',
  'payment_pending',
  'turn_not_found',
  'turn_closed',
  'payout_not_found',
  'payout_not_pending',
  'payout_account_changed',
  'second_approval_required',
]);

// deno-lint-ignore no-explicit-any
function verifier(error: any): void {
  if (!error) return;
  if (typeof error.message === 'string' && refusConnus.has(error.message)) {
    throw new ErreurSequestre(error.message, error.code === '42501' ? 403 : 400);
  }
  throw error;
}

// deno-lint-ignore no-explicit-any
function premiereLigne(data: any): any {
  return (Array.isArray(data) ? data[0] : data) ?? {};
}

// deno-lint-ignore no-explicit-any
function etat(ligne: any, cleId: string): EtatIntention {
  return { statut: ligne.intent_status, paiementId: ligne[cleId] ?? null };
}

/** [DepotSequestre] sur la base, avec le client du rôle service. */
export function depotSequestre(db: ClientDonnees): DepotSequestre {
  async function inscrireCommande(cle: string, reference: string): Promise<string> {
    const { data, error } = await db.rpc('escrow_record_payment', { p_key: cle, p_provider_reference: reference });
    verifier(error);
    return data as string;
  }
  async function inscrireTontine(cle: string, reference: string): Promise<string> {
    const { data, error } = await db.rpc('tontine_record_payment', { p_key: cle, p_provider_reference: reference });
    verifier(error);
    return data as string;
  }

  return {
    commande({ commandeId, acteur, jeton }): CanalEncaissement {
      return {
        async ouvrir({ cle, montant, operateur, telephone }) {
          const { data, error } = await db.rpc('escrow_open_intent', {
            p_key: cle,
            p_order_id: commandeId,
            p_actor: acteur,
            p_token: jeton,
            p_amount: montant,
            p_operator: operateur,
            p_phone: telephone,
          });
          verifier(error);
          return etat(premiereLigne(data), 'payment_id');
        },
        inscrire: ({ cle, reference }) => inscrireCommande(cle, reference),
      };
    },
    tontine({ tourId, nomId, acteur }): CanalEncaissement {
      return {
        async ouvrir({ cle, montant, operateur, telephone }) {
          const { data, error } = await db.rpc('tontine_open_intent', {
            p_key: cle,
            p_turn_id: tourId,
            p_name_id: nomId,
            p_actor: acteur,
            p_amount: montant,
            p_operator: operateur,
            p_phone: telephone,
          });
          verifier(error);
          return etat(premiereLigne(data), 'contribution_id');
        },
        inscrire: ({ cle, reference }) => inscrireTontine(cle, reference),
      };
    },
    inscrireIntention: ({ cle, type, reference }) =>
      type === 'commande' ? inscrireCommande(cle, reference) : inscrireTontine(cle, reference),
    async echec({ cle, code }) {
      const { error } = await db.rpc('escrow_fail_intent', { p_key: cle, p_code: code });
      verifier(error);
    },
    async intentionsEnCours() {
      const { data, error } = await db.rpc('escrow_pending_intents', { p_older_than_minutes: 2 });
      verifier(error);
      // deno-lint-ignore no-explicit-any
      return ((data ?? []) as any[]).map((ligne) => ({
        cle: ligne.id,
        type: ligne.kind,
        montant: Number(ligne.amount),
        referenceFournisseur: ligne.provider_reference ?? null,
        creeLe: new Date(ligne.created_at),
      }));
    },
    async intention(cle) {
      const { data, error } = await db.from('payment_intents').select().eq('id', cle).maybeSingle();
      verifier(error);
      if (!data) return null;
      return {
        cle: data.id,
        type: data.kind,
        montant: Number(data.amount),
        referenceFournisseur: data.provider_reference ?? null,
        creeLe: new Date(data.created_at),
        acteur: data.actor ?? null,
        statut: data.status,
      };
    },
    async commandeDuJeton(jeton) {
      const { data, error } = await db.rpc('link_order_id', { p_token: jeton });
      verifier(error);
      return (data as string | null) ?? null;
    },

    async preparerVersement({ commandeId, acteur }) {
      const { data, error } = await db.rpc('escrow_prepare_release', { p_order_id: commandeId, p_actor: acteur });
      verifier(error);
      const ligne = premiereLigne(data);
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
    async preparerAbandon({ commandeId, acteur }): Promise<AbandonPrepare> {
      const { data, error } = await db.rpc('escrow_prepare_abandon', { p_order_id: commandeId, p_actor: acteur });
      verifier(error);
      // deno-lint-ignore no-explicit-any
      const d = (data ?? {}) as any;
      return {
        par: d.by,
        politique: d.policy,
        pourcentage: Number(d.fee_percent ?? 0),
        // deno-lint-ignore no-explicit-any
        sequestre: ((d.escrow ?? []) as any[]).map((s) => ({
          paiementId: s.payment_id,
          montant: Number(s.amount),
          reference: s.reference,
        })),
        horsApplication: Number(d.offline ?? 0),
        versement: d.payout
          ? { operateur: d.payout.operator, telephone: d.payout.phone, titulaire: d.payout.holder_name }
          : null,
      };
    },
    async solderAbandon(d) {
      const { error } = await db.rpc('escrow_settle_abandon', {
        p_order_id: d.commandeId,
        p_actor: d.acteur,
        p_reason: d.motif,
        p_refunds: d.remboursements.map((r) => ({ payment_id: r.paiementId, amount: r.montant, reference: r.reference })),
        p_retained: d.retenue,
        p_retained_reference: d.referenceRetenue,
        p_credit: d.avoir,
        p_refund_due: d.remboursementDu,
      });
      verifier(error);
    },

    async preparerVersementTontine({ versementId, acteur }) {
      const { data, error } = await db.rpc('tontine_prepare_payout', { p_payout_id: versementId, p_actor: acteur });
      verifier(error);
      const ligne = premiereLigne(data);
      return {
        montant: Number(ligne.amount),
        operateur: ligne.operator as Operateur,
        telephone: ligne.phone,
        titulaire: ligne.holder_name,
      };
    },
    async solderVersementTontine({ versementId, acteur, reference }) {
      const { error } = await db.rpc('tontine_settle_payout', {
        p_payout_id: versementId,
        p_actor: acteur,
        p_reference: reference,
      });
      verifier(error);
    },
  };
}
