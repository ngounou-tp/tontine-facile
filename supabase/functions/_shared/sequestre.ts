// Argent qui passe par l'application : achats à crédit (séquestre) et
// cotisations de tontine (cagnotte).
//
//   * encaisser : intention ouverte en base (tous les contrôles) → appel au
//     fournisseur → succès inscrit, échec consigné, « en attente » laissé à la
//     réconciliation ;
//   * verser le séquestre à la boutique (réception), rembourser le client
//     (annulation par la boutique), appliquer la politique d'annulation
//     (abandon) ;
//   * verser la cagnotte d'un tour à son bénéficiaire.
//
// Logique pure : la base ([DepotSequestre], fonctions SQL du rôle service) et
// le fournisseur ([FournisseurPaiement]) sont injectés — les tests les
// remplacent par des doubles en mémoire.
//
// Règles d'or :
//   * on ne débite jamais sans pouvoir inscrire : les contrôles SQL passent
//     AVANT l'encaissement ; si l'inscription échoue quand même ensuite, il
//     est remboursé ;
//   * une même clé d'idempotence ne sollicite le fournisseur qu'une fois.

export type Operateur = 'mtn' | 'orange';

/** Issue d'un encaissement chez le fournisseur. */
export type Issue =
  | { statut: 'reussi'; reference: string }
  | { statut: 'enAttente'; reference: string | null }
  | { statut: 'echoue'; code: string };

export interface FournisseurPaiement {
  /** Débite le client ; [reference] est notre clé (retrouvable chez le fournisseur). */
  encaisser(d: { montant: number; operateur: Operateur; telephone: string; reference: string }): Promise<Issue>;
  /** Statut d'un encaissement, par notre clé et/ou sa référence fournisseur. */
  statut(d: { reference: string; referenceFournisseur: string | null }): Promise<Issue | { statut: 'introuvable' }>;
  /** Envoie de l'argent (versement à la boutique ou au bénéficiaire). */
  verser(d: { montant: number; operateur: Operateur; telephone: string; titulaire: string; reference: string }): Promise<{ reference: string }>;
  /** Rembourse un encaissement, en tout ou en partie. */
  rembourser(d: { referenceEncaissement: string; montant: number }): Promise<{ reference: string }>;
}

/** Intention telle que la base la renvoie. */
export type EtatIntention = { statut: 'nouveau' | 'enCours' | 'reussi' | 'echoue'; paiementId: string | null };

/** Encaissement d'un type donné (commande ou tontine) : ouvrir, inscrire. */
export interface CanalEncaissement {
  ouvrir(d: { cle: string; montant: number; operateur: Operateur; telephone: string }): Promise<EtatIntention>;
  inscrire(d: { cle: string; reference: string }): Promise<string>;
}

export type AbandonPrepare = {
  par: 'client' | 'boutique';
  politique: 'remboursementIntegral' | 'remboursementMoinsFrais' | 'avoir';
  pourcentage: number;
  sequestre: Array<{ paiementId: string; montant: number; reference: string }>;
  horsApplication: number;
  versement: { operateur: Operateur; telephone: string; titulaire: string } | null;
};

export type IntentionEnCours = {
  cle: string;
  type: 'commande' | 'tontine';
  montant: number;
  referenceFournisseur: string | null;
  creeLe: Date;
};

/** Intention lue pour la suivre depuis l'application. */
export type IntentionSuivie = IntentionEnCours & {
  acteur: string | null;
  statut: 'enCours' | 'reussi' | 'echoue';
};

export interface DepotSequestre {
  commande(d: { commandeId: string; acteur: string | null; jeton: string | null }): CanalEncaissement;
  tontine(d: { tourId: string; nomId: string; acteur: string }): CanalEncaissement;
  /** Inscription d'une intention déjà ouverte (réconciliation). */
  inscrireIntention(d: { cle: string; type: 'commande' | 'tontine'; reference: string }): Promise<string>;
  echec(d: { cle: string; code: string }): Promise<void>;
  intentionsEnCours(): Promise<IntentionEnCours[]>;
  /** Une intention par sa clé, ou `null`. */
  intention(cle: string): Promise<IntentionSuivie | null>;
  commandeDuJeton(jeton: string): Promise<string | null>;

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
  preparerAbandon(d: { commandeId: string; acteur: string }): Promise<AbandonPrepare>;
  solderAbandon(d: {
    commandeId: string;
    acteur: string;
    motif: string;
    remboursements: Array<{ paiementId: string; montant: number; reference: string }>;
    retenue: number;
    referenceRetenue: string | null;
    avoir: number;
    remboursementDu: number;
  }): Promise<void>;

  preparerVersementTontine(d: { versementId: string; acteur: string }): Promise<{
    montant: number;
    operateur: Operateur;
    telephone: string;
    titulaire: string;
  }>;
  solderVersementTontine(d: { versementId: string; acteur: string; reference: string }): Promise<void>;
}

/** Refus présentable : [code] est stable, l'application le traduit. */
export class ErreurSequestre extends Error {
  constructor(readonly code: string, readonly statut = 400) {
    super(code);
  }
}

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const jetonLien = /^[0-9a-f]{64}$/;
const mobileCameroun = /^6[0-9]{8}$/;

export function exigerUuid(valeur: unknown): string {
  if (typeof valeur !== 'string' || !uuid.test(valeur)) throw new ErreurSequestre('invalid_request');
  return valeur;
}

export function exigerJeton(valeur: unknown): string {
  if (typeof valeur !== 'string' || !jetonLien.test(valeur)) throw new ErreurSequestre('invalid_request');
  return valeur;
}

/** Montant, opérateur, téléphone, clé : contrôlés avant tout appel. */
export function lireEncaissement(corps: Record<string, unknown>) {
  const cle = exigerUuid(corps.cleIdempotence);
  const montant = corps.montant;
  if (typeof montant !== 'number' || !Number.isInteger(montant) || montant <= 0) {
    throw new ErreurSequestre('invalid_amount');
  }
  const operateur = corps.operateur;
  if (operateur !== 'mtn' && operateur !== 'orange') throw new ErreurSequestre('invalid_operator');
  const telephone = String(corps.telephone ?? '');
  if (!mobileCameroun.test(telephone)) throw new ErreurSequestre('invalid_phone');
  return { cle, montant, operateur: operateur as Operateur, telephone };
}

export type ResultatEncaissement = { paiementId: string | null; deja: boolean; enAttente: boolean };

/**
 * Encaissement générique. La base ouvre l'intention (contrôles) ; le
 * fournisseur n'est sollicité qu'à la première ouverture d'une clé.
 */
export async function encaisser(
  canal: CanalEncaissement,
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  d: { cle: string; montant: number; operateur: Operateur; telephone: string },
): Promise<ResultatEncaissement> {
  const etat = await canal.ouvrir(d);
  switch (etat.statut) {
    case 'reussi':
      return { paiementId: etat.paiementId, deja: true, enAttente: false };
    case 'enCours':
      return { paiementId: null, deja: true, enAttente: true };
    case 'echoue':
      throw new ErreurSequestre('payment_declined', 402);
  }

  let issue: Issue;
  try {
    issue = await fournisseur.encaisser({ ...d, reference: d.cle });
  } catch (erreur) {
    // Refus explicite avant tout débit : l'intention est close.
    if (erreur instanceof ErreurSequestre) {
      await depot.echec({ cle: d.cle, code: erreur.code });
    }
    throw erreur;
  }

  if (issue.statut === 'echoue') {
    await depot.echec({ cle: d.cle, code: issue.code });
    throw new ErreurSequestre('payment_declined', 402);
  }
  if (issue.statut === 'enAttente') {
    // Le client valide encore sur son téléphone : la réconciliation tranchera.
    return { paiementId: null, deja: false, enAttente: true };
  }
  const reference = issue.reference;
  const paiementId = await inscrireOuRembourser(
    depot,
    fournisseur,
    () => canal.inscrire({ cle: d.cle, reference }),
    d.cle,
    reference,
    d.montant,
  );
  return { paiementId, deja: false, enAttente: false };
}

async function inscrireOuRembourser(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  inscrire: () => Promise<string>,
  cle: string,
  reference: string,
  montant: number,
): Promise<string> {
  try {
    return await inscrire();
  } catch (erreur) {
    await fournisseur.rembourser({ referenceEncaissement: reference, montant });
    await depot.echec({ cle, code: 'refunded' });
    throw erreur;
  }
}

/** Échéance d'un achat, payée par son client (compte connecté). */
export async function payer(depot: DepotSequestre, fournisseur: FournisseurPaiement, acteur: string, corps: Record<string, unknown>) {
  const commandeId = exigerUuid(corps.commandeId);
  const d = lireEncaissement(corps);
  return encaisser(depot.commande({ commandeId, acteur, jeton: null }), depot, fournisseur, d);
}

/** Échéance payée depuis un lien de paiement (client sans compte). */
export async function payerParLien(depot: DepotSequestre, fournisseur: FournisseurPaiement, corps: Record<string, unknown>) {
  const jeton = exigerJeton(corps.jeton);
  const d = lireEncaissement(corps);
  const commandeId = await depot.commandeDuJeton(jeton);
  if (!commandeId) throw new ErreurSequestre('order_not_found', 404);
  return encaisser(depot.commande({ commandeId, acteur: null, jeton }), depot, fournisseur, d);
}

/** Part d'un membre pour un tour de tontine. */
export function cotiser(depot: DepotSequestre, fournisseur: FournisseurPaiement, acteur: string, corps: Record<string, unknown>) {
  const tourId = exigerUuid(corps.tourId);
  const nomId = exigerUuid(corps.nomId);
  const d = lireEncaissement(corps);
  return encaisser(depot.tontine({ tourId, nomId, acteur }), depot, fournisseur, d);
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

export type RepartitionAbandon = {
  /** Part du séquestre versée à la boutique. */
  retenue: number;
  /** Part de chaque paiement en séquestre rendue au client. */
  remboursements: Array<{ paiementId: string; montant: number; reference: string }>;
  /** Argent reçu hors application que la boutique doit rendre elle-même. */
  remboursementDu: number;
  /** Avoir accordé chez la boutique. */
  avoir: number;
};

/**
 * Politique d'annulation appliquée à un abandon.
 *
 *   * remboursementIntegral : tout le séquestre est rendu ; la boutique rend
 *     elle-même ce qu'elle a reçu hors application ;
 *   * remboursementMoinsFrais : la boutique garde [pourcentage] de tout ce qui
 *     a été payé, prélevé d'abord sur le séquestre ; le reste est rendu ;
 *   * avoir : rien n'est rendu, le séquestre est versé à la boutique et tout
 *     ce qui a été payé devient un avoir chez elle.
 *
 * Le séquestre est rendu dans l'ordre des paiements (les plus anciens
 * d'abord) ; la retenue porte sur les plus récents.
 */
export function repartirAbandon(p: AbandonPrepare): RepartitionAbandon {
  const sequestre = p.sequestre.reduce((total, s) => total + s.montant, 0);
  const paye = sequestre + p.horsApplication;
  let retenue = 0;
  let remboursementDu = 0;
  let avoir = 0;
  switch (p.politique) {
    case 'remboursementIntegral':
      remboursementDu = p.horsApplication;
      break;
    case 'remboursementMoinsFrais': {
      const frais = Math.floor((paye * p.pourcentage) / 100);
      retenue = Math.min(frais, sequestre);
      remboursementDu = Math.max(0, p.horsApplication - (frais - retenue));
      break;
    }
    case 'avoir':
      retenue = sequestre;
      avoir = paye;
      break;
  }
  let aRendre = sequestre - retenue;
  const remboursements = p.sequestre.map((s) => {
    const montant = Math.min(s.montant, aRendre);
    aRendre -= montant;
    return { paiementId: s.paiementId, montant, reference: s.reference };
  });
  return { retenue, remboursements, remboursementDu, avoir };
}

export async function abandonner(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  acteur: string,
  corps: Record<string, unknown>,
): Promise<RepartitionAbandon> {
  const commandeId = exigerUuid(corps.commandeId);
  const motif = String(corps.motif ?? '').trim();
  if (!motif) throw new ErreurSequestre('reason_required');

  const prepare = await depot.preparerAbandon({ commandeId, acteur });
  const repartition = repartirAbandon(prepare);
  // Le compte de la boutique est vérifié AVANT de rendre quoi que ce soit.
  if (repartition.retenue > 0 && !prepare.versement) throw new ErreurSequestre('payout_account_missing');

  let referenceRetenue: string | null = null;
  if (repartition.retenue > 0 && prepare.versement) {
    ({ reference: referenceRetenue } = await fournisseur.verser({
      montant: repartition.retenue,
      ...prepare.versement,
      reference: `retenue-${commandeId}`,
    }));
  }
  const remboursements: Array<{ paiementId: string; montant: number; reference: string }> = [];
  for (const r of repartition.remboursements) {
    if (r.montant <= 0) continue;
    const { reference } = await fournisseur.rembourser({ referenceEncaissement: r.reference, montant: r.montant });
    remboursements.push({ paiementId: r.paiementId, montant: r.montant, reference });
  }
  await depot.solderAbandon({
    commandeId,
    acteur,
    motif,
    remboursements,
    retenue: repartition.retenue,
    referenceRetenue,
    avoir: repartition.avoir,
    remboursementDu: repartition.remboursementDu,
  });
  return { ...repartition, remboursements };
}

/** Versement de la cagnotte d'un tour (second approbateur ou bénéficiaire). */
export async function verserTontine(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  acteur: string,
  corps: Record<string, unknown>,
): Promise<{ verse: number }> {
  const versementId = exigerUuid(corps.versementId);
  const v = await depot.preparerVersementTontine({ versementId, acteur });
  const { reference } = await fournisseur.verser({ ...v, reference: `tontine-${versementId}` });
  await depot.solderVersementTontine({ versementId, acteur, reference });
  return { verse: v.montant };
}

/**
 * Réconciliation : chaque intention restée en cours est tranchée d'après le
 * fournisseur. Une intention introuvable chez lui après 30 minutes n'a jamais
 * débité personne : elle est close.
 */
/**
 * Tranche une intention encore en cours d'après le fournisseur : inscrite
 * si l'encaissement a réussi, close s'il a échoué (ou reste introuvable
 * plus de 30 minutes), laissée en cours sinon.
 */
async function trancher(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  intention: IntentionEnCours,
  maintenant: Date,
): Promise<'reussi' | 'echoue' | 'enCours'> {
  const issue = await fournisseur.statut({
    reference: intention.cle,
    referenceFournisseur: intention.referenceFournisseur,
  });
  if (issue.statut === 'reussi') {
    await inscrireOuRembourser(
      depot,
      fournisseur,
      () => depot.inscrireIntention({ cle: intention.cle, type: intention.type, reference: issue.reference }),
      intention.cle,
      issue.reference,
      intention.montant,
    );
    return 'reussi';
  }
  if (
    issue.statut === 'echoue' ||
    (issue.statut === 'introuvable' && maintenant.getTime() - intention.creeLe.getTime() > 30 * 60 * 1000)
  ) {
    await depot.echec({ cle: intention.cle, code: issue.statut === 'echoue' ? issue.code : 'not_found' });
    return 'echoue';
  }
  return 'enCours';
}

export async function reconcilier(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  maintenant = new Date(),
): Promise<{ inscrits: number; echoues: number; enAttente: number }> {
  const bilan = { inscrits: 0, echoues: 0, enAttente: 0 };
  for (const intention of await depot.intentionsEnCours()) {
    try {
      const issue = await trancher(depot, fournisseur, intention, maintenant);
      if (issue === 'reussi') bilan.inscrits++;
      else if (issue === 'echoue') bilan.echoues++;
      else bilan.enAttente++;
    } catch (erreur) {
      // Une intention qui pose problème n'empêche pas les suivantes.
      console.error('reconcilier', intention.cle, erreur);
      bilan.enAttente++;
    }
  }
  return bilan;
}

/**
 * Suivi d'un paiement par celui qui l'a lancé, pendant qu'il valide sur son
 * téléphone : l'application interroge toutes les quelques secondes, la
 * cotisation est inscrite dès que le fournisseur confirme — sans attendre
 * la réconciliation planifiée.
 */
export async function suivrePaiement(
  depot: DepotSequestre,
  fournisseur: FournisseurPaiement,
  acteur: string,
  corps: Record<string, unknown>,
  maintenant = new Date(),
): Promise<{ statut: 'enCours' | 'reussi' | 'echoue' }> {
  const cle = exigerUuid(corps.cleIdempotence);
  const intention = await depot.intention(cle);
  // Pas la sienne : même réponse qu'une clé inconnue.
  if (!intention || intention.acteur !== acteur) throw new ErreurSequestre('payment_not_found', 404);
  if (intention.statut !== 'enCours') return { statut: intention.statut };
  return { statut: await trancher(depot, fournisseur, intention, maintenant) };
}

/**
 * Fournisseur simulé (projet de développement, `PAIEMENTS_SIMULES=true`) :
 * aucun argent ne bouge. Numéros de test :
 *   * …0000 : refus de l'opérateur (solde insuffisant) ;
 *   * …1111 : le client tarde à valider — « en attente », réussi à la
 *     réconciliation suivante.
 */
export function fournisseurSimule(): FournisseurPaiement {
  const ref = (prefixe: string) => `SIM-${prefixe}-${crypto.randomUUID().slice(0, 8).toUpperCase()}`;
  return {
    encaisser: async ({ telephone }) => {
      if (telephone.endsWith('0000')) return { statut: 'echoue', code: 'insufficient_balance' };
      if (telephone.endsWith('1111')) return { statut: 'enAttente', reference: null };
      return { statut: 'reussi', reference: ref('ENC') };
    },
    statut: async () => ({ statut: 'reussi', reference: ref('ENC') }),
    verser: async () => ({ reference: ref('VER') }),
    rembourser: async () => ({ reference: ref('REM') }),
  };
}

/** Aucun fournisseur configuré : le paiement dans l'application est refusé
 * proprement, l'application propose alors le paiement hors application. */
export function fournisseurIndisponible(): FournisseurPaiement {
  const refus = async (): Promise<never> => {
    throw new ErreurSequestre('provider_not_configured', 503);
  };
  return { encaisser: refus, statut: refus, verser: refus, rembourser: refus };
}
