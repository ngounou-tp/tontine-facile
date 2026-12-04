// Séquestre des achats à crédit : encaisser une échéance, verser l'argent à
// la boutique après la remise, rembourser le client si la boutique annule.
//
// Logique pure : la base ([DepotSequestre], fonctions SQL `escrow_*` du rôle
// service) et le fournisseur de paiement ([FournisseurPaiement]) sont
// injectés — les tests les remplacent par des doubles en mémoire.
//
// Règle d'or : on ne débite jamais le client sans pouvoir l'inscrire. Les
// contrôles SQL passent AVANT l'encaissement ; si l'inscription échoue quand
// même ensuite (course entre deux paiements), l'encaissement est remboursé.

export type Operateur = 'mtn' | 'orange';

export interface FournisseurPaiement {
  /** Débite le client. Résout seulement sur un statut final de succès. */
  encaisser(d: { montant: number; operateur: Operateur; telephone: string; reference: string }): Promise<{ reference: string }>;
  /** Envoie de l'argent (versement à la boutique). */
  verser(d: { montant: number; operateur: Operateur; telephone: string; titulaire: string; reference: string }): Promise<{ reference: string }>;
  /** Rembourse un encaissement. */
  rembourser(d: { referenceEncaissement: string; montant: number }): Promise<{ reference: string }>;
}

export interface DepotSequestre {
  verifierPaiement(d: { commandeId: string; acteur: string; montant: number; cle: string }): Promise<string | null>;
  enregistrerPaiement(d: {
    commandeId: string;
    acteur: string;
    montant: number;
    operateur: Operateur;
    telephone: string;
    reference: string;
    cle: string;
  }): Promise<string>;
  preparerVersement(d: { commandeId: string; acteur: string }): Promise<{
    montant: number;
    operateur: Operateur | null;
    telephone: string | null;
    titulaire: string | null;
  }>;
  solderVersement(d: { commandeId: string; acteur: string; reference: string }): Promise<void>;
  preparerRemboursement(d: { commandeId: string; acteur: string }): Promise<
    Array<{ paiementId: string; montant: number; reference: string }>
  >;
  solderRemboursement(d: {
    commandeId: string;
    acteur: string;
    motif: string;
    remboursements: Array<{ paiementId: string; reference: string }>;
  }): Promise<void>;
}

/** Refus présentable : [code] est stable, l'application le traduit. */
export class ErreurSequestre extends Error {
  constructor(readonly code: string, readonly statut = 400) {
    super(code);
  }
}

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const mobileCameroun = /^6[0-9]{8}$/;

function exigerUuid(valeur: unknown): string {
  if (typeof valeur !== 'string' || !uuid.test(valeur)) throw new ErreurSequestre('invalid_request');
  return valeur;
}

export async function payer(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  acteur: string,
  corps: Record<string, unknown>,
): Promise<{ paiementId: string; deja: boolean }> {
  const commandeId = exigerUuid(corps.commandeId);
  const cle = exigerUuid(corps.cleIdempotence);
  const montant = corps.montant;
  if (typeof montant !== 'number' || !Number.isInteger(montant) || montant <= 0) {
    throw new ErreurSequestre('invalid_amount');
  }
  const operateur = corps.operateur;
  if (operateur !== 'mtn' && operateur !== 'orange') throw new ErreurSequestre('invalid_operator');
  const telephone = String(corps.telephone ?? '');
  if (!mobileCameroun.test(telephone)) throw new ErreurSequestre('invalid_phone');

  const existant = await depot.verifierPaiement({ commandeId, acteur, montant, cle });
  if (existant) return { paiementId: existant, deja: true };

  const encaissement = await fournisseur.encaisser({ montant, operateur, telephone, reference: cle });
  try {
    const paiementId = await depot.enregistrerPaiement({
      commandeId,
      acteur,
      montant,
      operateur,
      telephone,
      reference: encaissement.reference,
      cle,
    });
    return { paiementId, deja: false };
  } catch (erreur) {
    await fournisseur.rembourser({ referenceEncaissement: encaissement.reference, montant });
    throw erreur;
  }
}

export async function liberer(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  acteur: string,
  corps: Record<string, unknown>,
): Promise<{ verse: number }> {
  const commandeId = exigerUuid(corps.commandeId);
  const versement = await depot.preparerVersement({ commandeId, acteur });
  let reference = 'aucun-sequestre';
  if (versement.montant > 0) {
    if (!versement.operateur || !versement.telephone || !versement.titulaire) {
      throw new ErreurSequestre('payout_account_missing');
    }
    ({ reference } = await fournisseur.verser({
      montant: versement.montant,
      operateur: versement.operateur,
      telephone: versement.telephone,
      titulaire: versement.titulaire,
      reference: `versement-${commandeId}`,
    }));
  }
  await depot.solderVersement({ commandeId, acteur, reference });
  return { verse: versement.montant };
}

export async function annuler(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  acteur: string,
  corps: Record<string, unknown>,
): Promise<{ rembourse: number }> {
  const commandeId = exigerUuid(corps.commandeId);
  const motif = String(corps.motif ?? '').trim();
  if (!motif) throw new ErreurSequestre('reason_required');

  const aRembourser = await depot.preparerRemboursement({ commandeId, acteur });
  const remboursements: Array<{ paiementId: string; reference: string }> = [];
  let total = 0;
  for (const paiement of aRembourser) {
    const { reference } = await fournisseur.rembourser({
      referenceEncaissement: paiement.reference,
      montant: paiement.montant,
    });
    remboursements.push({ paiementId: paiement.paiementId, reference });
    total += paiement.montant;
  }
  await depot.solderRemboursement({ commandeId, acteur, motif, remboursements });
  return { rembourse: total };
}

/**
 * Fournisseur simulé (projet de développement, `PAIEMENTS_SIMULES=true`) :
 * aucun argent ne bouge. Un numéro qui finit par `0000` simule un refus de
 * l'opérateur (solde insuffisant), pour tester ce parcours.
 */
export function fournisseurSimule(): FournisseurPaiement {
  const ref = (prefixe: string) => `SIM-${prefixe}-${crypto.randomUUID().slice(0, 8).toUpperCase()}`;
  return {
    encaisser: async ({ telephone }) => {
      if (telephone.endsWith('0000')) throw new ErreurSequestre('payment_declined', 402);
      return { reference: ref('ENC') };
    },
    verser: async () => ({ reference: ref('VER') }),
    rembourser: async () => ({ reference: ref('REM') }),
  };
}

/**
 * Production tant que MeSomb n'est pas branché : le paiement dans
 * l'application est refusé proprement, l'application propose alors le
 * paiement hors application. Le branchement (signature des requêtes, statuts
 * finaux) se fera avec une clé sandbox MeSomb et leur support, pas à
 * l'aveugle.
 */
export function fournisseurIndisponible(): FournisseurPaiement {
  const refus = async (): Promise<never> => {
    throw new ErreurSequestre('provider_not_configured', 503);
  };
  return { encaisser: refus, verser: refus, rembourser: refus };
}
