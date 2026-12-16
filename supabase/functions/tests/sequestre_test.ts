import { assertEquals, assertRejects } from 'jsr:@std/assert@1';

import {
  type AbandonPrepare,
  abandonner,
  annuler,
  type CanalEncaissement,
  type DepotSequestre,
  ErreurSequestre,
  type EtatIntention,
  type FournisseurPaiement,
  fournisseurIndisponible,
  fournisseurSimule,
  type Issue,
  liberer,
  payer,
  payerParLien,
  reconcilier,
  suivrePaiement,
  repartirAbandon,
  verserTontine,
} from '../_shared/sequestre.ts';

const COMMANDE = '11111111-1111-4111-8111-111111111111';
const CLE = '22222222-2222-4222-8222-222222222222';
const JETON = 'a'.repeat(64);

/** Fournisseur qui consigne ses appels ; [issue] règle l'encaissement. */
function fournisseurEspion(issue: Issue = { statut: 'reussi', reference: 'ENC-1' }) {
  const appels: string[] = [];
  const fournisseur: FournisseurPaiement = {
    encaisser: async ({ montant, reference }) => {
      appels.push(`encaisser:${montant}:${reference}`);
      return issue;
    },
    statut: async ({ reference }) => {
      appels.push(`statut:${reference}`);
      return { statut: 'reussi', reference: 'ENC-R' };
    },
    verser: async ({ montant, telephone }) => {
      appels.push(`verser:${montant}:${telephone}`);
      return { reference: 'VER-1' };
    },
    rembourser: async ({ referenceEncaissement, montant }) => {
      appels.push(`rembourser:${referenceEncaissement}:${montant}`);
      return { reference: 'REM-1' };
    },
  };
  return { fournisseur, appels };
}

function depotFactice(
  surcharges: Partial<DepotSequestre> & { etat?: EtatIntention; inscrire?: CanalEncaissement['inscrire'] } = {},
) {
  const journal: string[] = [];
  const canal: CanalEncaissement = {
    ouvrir: async () => surcharges.etat ?? { statut: 'nouveau', paiementId: null },
    inscrire: surcharges.inscrire ?? (async () => 'paiement-1'),
  };
  const depot: DepotSequestre = {
    commande: (d) => {
      journal.push(`commande:${d.commandeId}:${d.acteur}:${d.jeton}`);
      return canal;
    },
    tontine: () => canal,
    inscrireIntention: async ({ cle }) => {
      journal.push(`inscrire:${cle}`);
      return 'paiement-r';
    },
    echec: async ({ cle, code }) => {
      journal.push(`echec:${cle}:${code}`);
    },
    intentionsEnCours: async () => [],
    intention: async () => null,
    commandeDuJeton: async () => COMMANDE,
    preparerVersement: async () => ({ montant: 0, operateur: null, telephone: null, titulaire: null }),
    solderVersement: async () => {},
    preparerRemboursement: async () => [],
    solderRemboursement: async () => {},
    preparerAbandon: async () => {
      throw new Error('non prévu');
    },
    solderAbandon: async () => {},
    preparerVersementTontine: async () => ({ montant: 0, operateur: 'mtn', telephone: '677123456', titulaire: 'Awa' }),
    solderVersementTontine: async () => {},
    ...surcharges,
  };
  return { depot, journal };
}

const corpsPaiement = {
  commandeId: COMMANDE,
  montant: 20000,
  operateur: 'mtn',
  telephone: '699000111',
  cleIdempotence: CLE,
};

Deno.test('un paiement valide est encaissé puis inscrit en séquestre', async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const { depot } = depotFactice();
  assertEquals(await payer(depot, fournisseur, 'bruno', corpsPaiement), {
    paiementId: 'paiement-1',
    deja: false,
    enAttente: false,
  });
  assertEquals(appels, [`encaisser:20000:${CLE}`]);
});

Deno.test("rien n'est débité si la base refuse d'ouvrir le paiement", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const { depot } = depotFactice({
    commande: () => ({
      ouvrir: async () => {
        throw new ErreurSequestre('amount_exceeds_remaining');
      },
      inscrire: async () => 'x',
    }),
  });
  await assertRejects(() => payer(depot, fournisseur, 'bruno', corpsPaiement), ErreurSequestre, 'amount_exceeds_remaining');
  assertEquals(appels, []);
});

Deno.test('une clé déjà vue ne sollicite jamais le fournisseur une seconde fois', async () => {
  for (const [etat, attendu] of [
    [{ statut: 'reussi', paiementId: 'p-deja' }, { paiementId: 'p-deja', deja: true, enAttente: false }],
    [{ statut: 'enCours', paiementId: null }, { paiementId: null, deja: true, enAttente: true }],
  ] as const) {
    const { fournisseur, appels } = fournisseurEspion();
    const { depot } = depotFactice({ etat });
    assertEquals(await payer(depot, fournisseur, 'bruno', corpsPaiement), attendu);
    assertEquals(appels, []);
  }
  const { fournisseur } = fournisseurEspion();
  const { depot } = depotFactice({ etat: { statut: 'echoue', paiementId: null } });
  await assertRejects(() => payer(depot, fournisseur, 'bruno', corpsPaiement), ErreurSequestre, 'payment_declined');
});

Deno.test("si l'inscription échoue après l'encaissement, le client est remboursé et l'intention close", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const { depot, journal } = depotFactice({
    inscrire: async () => {
      throw new ErreurSequestre('amount_exceeds_remaining');
    },
  });
  await assertRejects(() => payer(depot, fournisseur, 'bruno', corpsPaiement), ErreurSequestre);
  assertEquals(appels, [`encaisser:20000:${CLE}`, 'rembourser:ENC-1:20000']);
  assertEquals(journal.includes(`echec:${CLE}:refunded`), true);
});

Deno.test("un refus de l'opérateur clôt l'intention ; une validation tardive reste en attente", async () => {
  {
    const { fournisseur } = fournisseurEspion({ statut: 'echoue', code: 'insufficient_balance' });
    const { depot, journal } = depotFactice();
    await assertRejects(() => payer(depot, fournisseur, 'bruno', corpsPaiement), ErreurSequestre, 'payment_declined');
    assertEquals(journal.includes(`echec:${CLE}:insufficient_balance`), true);
  }
  {
    const { fournisseur } = fournisseurEspion({ statut: 'enAttente', reference: null });
    const { depot, journal } = depotFactice();
    assertEquals(await payer(depot, fournisseur, 'bruno', corpsPaiement), { paiementId: null, deja: false, enAttente: true });
    assertEquals(journal.some((l) => l.startsWith('echec')), false);
  }
});

Deno.test('les données du paiement sont contrôlées avant tout appel', async () => {
  const { fournisseur } = fournisseurEspion();
  const { depot } = depotFactice();
  for (const [champ, valeur, code] of [
    ['montant', 0, 'invalid_amount'],
    ['montant', 12.5, 'invalid_amount'],
    ['operateur', 'wave', 'invalid_operator'],
    ['telephone', '+237699000111', 'invalid_phone'],
    ['commandeId', 'x', 'invalid_request'],
    ['cleIdempotence', 'x', 'invalid_request'],
  ] as const) {
    await assertRejects(
      () => payer(depot, fournisseur, 'bruno', { ...corpsPaiement, [champ]: valeur }),
      ErreurSequestre,
      code,
    );
  }
});

Deno.test('le lien de paiement passe le jeton, sans compte', async () => {
  const { fournisseur } = fournisseurEspion();
  const { depot, journal } = depotFactice();
  const { commandeId: _, ...sansCommande } = corpsPaiement;
  await payerParLien(depot, fournisseur, { ...sansCommande, jeton: JETON });
  assertEquals(journal[0], `commande:${COMMANDE}:null:${JETON}`);
  await assertRejects(() => payerParLien(depot, fournisseur, { ...sansCommande, jeton: 'court' }), ErreurSequestre, 'invalid_request');
  const inconnu = depotFactice({ commandeDuJeton: async () => null }).depot;
  await assertRejects(() => payerParLien(inconnu, fournisseur, { ...sansCommande, jeton: JETON }), ErreurSequestre, 'order_not_found');
});

Deno.test('la libération verse le séquestre sur le compte de la boutique', async () => {
  const { fournisseur, appels } = fournisseurEspion();
  let reference = '';
  const { depot } = depotFactice({
    preparerVersement: async () => ({ montant: 80000, operateur: 'mtn', telephone: '677123456', titulaire: 'Mireille' }),
    solderVersement: async (d) => {
      reference = d.reference;
    },
  });
  assertEquals(await liberer(depot, fournisseur, 'bruno', { commandeId: COMMANDE }), { verse: 80000 });
  assertEquals(appels, ['verser:80000:677123456']);
  assertEquals(reference, 'VER-1');
});

Deno.test('sans compte de versement, le séquestre reste bloqué', async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const { depot } = depotFactice({
    preparerVersement: async () => ({ montant: 80000, operateur: null, telephone: null, titulaire: null }),
  });
  await assertRejects(() => liberer(depot, fournisseur, 'bruno', { commandeId: COMMANDE }), ErreurSequestre, 'payout_account_missing');
  assertEquals(appels, []);
});

Deno.test("l'annulation par la boutique rembourse chaque paiement en séquestre", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  let soldes: unknown[] = [];
  const { depot } = depotFactice({
    preparerRemboursement: async () => [
      { paiementId: 'p1', montant: 30000, reference: 'ENC-A' },
      { paiementId: 'p2', montant: 10000, reference: 'ENC-B' },
    ],
    solderRemboursement: async (d) => {
      soldes = d.remboursements;
    },
  });
  assertEquals(await annuler(depot, fournisseur, 'mireille', { commandeId: COMMANDE, motif: 'Rupture' }), { rembourse: 40000 });
  assertEquals(appels, ['rembourser:ENC-A:30000', 'rembourser:ENC-B:10000']);
  assertEquals(soldes.length, 2);
  await assertRejects(() => annuler(depot, fournisseur, 'mireille', { commandeId: COMMANDE, motif: ' ' }), ErreurSequestre, 'reason_required');
});

const abandonBase: AbandonPrepare = {
  par: 'client',
  politique: 'remboursementMoinsFrais',
  pourcentage: 10,
  sequestre: [
    { paiementId: 'p1', montant: 30000, reference: 'ENC-A' },
    { paiementId: 'p2', montant: 10000, reference: 'ENC-B' },
  ],
  horsApplication: 20000,
  versement: { operateur: 'mtn', telephone: '677123456', titulaire: 'Mireille' },
};

Deno.test("politique d'annulation : intégral, moins les frais, avoir", () => {
  assertEquals(repartirAbandon({ ...abandonBase, politique: 'remboursementIntegral' }), {
    retenue: 0,
    remboursements: [
      { paiementId: 'p1', montant: 30000, reference: 'ENC-A' },
      { paiementId: 'p2', montant: 10000, reference: 'ENC-B' },
    ],
    remboursementDu: 20000,
    avoir: 0,
  });
  // 10 % de 60 000 = 6 000, pris sur le séquestre (le plus récent d'abord).
  assertEquals(repartirAbandon(abandonBase), {
    retenue: 6000,
    remboursements: [
      { paiementId: 'p1', montant: 30000, reference: 'ENC-A' },
      { paiementId: 'p2', montant: 4000, reference: 'ENC-B' },
    ],
    remboursementDu: 20000,
    avoir: 0,
  });
  // Frais plus élevés que le séquestre : le reste est déduit de ce que la
  // boutique doit rendre.
  assertEquals(
    repartirAbandon({ ...abandonBase, pourcentage: 30, sequestre: [{ paiementId: 'p1', montant: 5000, reference: 'E' }] }),
    { retenue: 5000, remboursements: [{ paiementId: 'p1', montant: 0, reference: 'E' }], remboursementDu: 17500, avoir: 0 },
  );
  assertEquals(repartirAbandon({ ...abandonBase, politique: 'avoir' }).avoir, 60000);
  assertEquals(repartirAbandon({ ...abandonBase, politique: 'avoir' }).retenue, 40000);
});

Deno.test("l'abandon verse la retenue puis rembourse le reste ; sans compte, rien ne bouge", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  let solde: unknown = null;
  const { depot } = depotFactice({
    preparerAbandon: async () => abandonBase,
    solderAbandon: async (d) => {
      solde = d;
    },
  });
  await abandonner(depot, fournisseur, 'bruno', { commandeId: COMMANDE, motif: 'Je déménage' });
  assertEquals(appels, ['verser:6000:677123456', 'rembourser:ENC-A:30000', 'rembourser:ENC-B:4000']);
  assertEquals((solde as { retenue: number }).retenue, 6000);

  const espion = fournisseurEspion();
  const sansCompte = depotFactice({ preparerAbandon: async () => ({ ...abandonBase, versement: null }) }).depot;
  await assertRejects(
    () => abandonner(sansCompte, espion.fournisseur, 'bruno', { commandeId: COMMANDE, motif: 'x' }),
    ErreurSequestre,
    'payout_account_missing',
  );
  assertEquals(espion.appels, []);
});

Deno.test('la cagnotte est versée au numéro figé dans la demande', async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const { depot } = depotFactice({
    preparerVersementTontine: async () => ({ montant: 250000, operateur: 'orange', telephone: '655443322', titulaire: 'Awa' }),
  });
  assertEquals(
    await verserTontine(depot, fournisseur, 'paul', { versementId: COMMANDE }),
    { verse: 250000 },
  );
  assertEquals(appels, ['verser:250000:655443322']);
});

Deno.test('la réconciliation inscrit les réussites et clôt les intentions perdues', async () => {
  const maintenant = new Date('2026-12-07T10:00:00Z');
  const intentions = [
    { cle: 'k-ok', type: 'commande' as const, montant: 5000, referenceFournisseur: null, creeLe: new Date('2026-12-07T09:55:00Z') },
    { cle: 'k-perdue', type: 'tontine' as const, montant: 5000, referenceFournisseur: null, creeLe: new Date('2026-12-07T09:00:00Z') },
    { cle: 'k-recente', type: 'commande' as const, montant: 5000, referenceFournisseur: null, creeLe: new Date('2026-12-07T09:58:00Z') },
  ];
  const fournisseur: FournisseurPaiement = {
    ...fournisseurEspion().fournisseur,
    statut: async ({ reference }) => (reference === 'k-ok' ? { statut: 'reussi', reference: 'ENC-OK' } : { statut: 'introuvable' }),
  };
  const { depot, journal } = depotFactice({ intentionsEnCours: async () => intentions });
  assertEquals(await reconcilier(depot, fournisseur, maintenant), { inscrits: 1, echoues: 1, enAttente: 1 });
  assertEquals(journal, ['inscrire:k-ok', 'echec:k-perdue:not_found']);
});

Deno.test('simulateur : …0000 refusé, …1111 en attente ; sans fournisseur tout est refusé proprement', async () => {
  const sim = fournisseurSimule();
  assertEquals((await sim.encaisser({ montant: 1000, operateur: 'mtn', telephone: '670000000', reference: CLE })).statut, 'echoue');
  assertEquals((await sim.encaisser({ montant: 1000, operateur: 'mtn', telephone: '670001111', reference: CLE })).statut, 'enAttente');
  const ok = await sim.encaisser({ montant: 1000, operateur: 'mtn', telephone: '699000111', reference: CLE });
  assertEquals(ok.statut === 'reussi' && ok.reference.startsWith('SIM-ENC-'), true);

  const { depot, journal } = depotFactice();
  await assertRejects(() => payer(depot, fournisseurIndisponible(), 'bruno', corpsPaiement), ErreurSequestre, 'provider_not_configured');
  assertEquals(journal.includes(`echec:${CLE}:provider_not_configured`), true);
});

Deno.test('suivi : la cotisation est inscrite dès que le fournisseur confirme, pour son seul auteur', async () => {
  const maintenant = new Date('2026-12-16T10:00:00Z');
  const intention = {
    cle: CLE,
    type: 'tontine' as const,
    montant: 25000,
    referenceFournisseur: null,
    creeLe: new Date('2026-12-16T09:59:30Z'),
    acteur: 'awa',
    statut: 'enCours' as const,
  };
  let statutFournisseur: 'reussi' | 'introuvable' = 'introuvable';
  const fournisseur: FournisseurPaiement = {
    ...fournisseurEspion().fournisseur,
    statut: async () => (statutFournisseur === 'reussi' ? { statut: 'reussi', reference: 'ENC-7' } : { statut: 'introuvable' }),
  };
  const { depot, journal } = depotFactice({ intention: async () => intention });

  // Pas encore validé sur le téléphone : toujours en cours, rien d'inscrit.
  assertEquals(await suivrePaiement(depot, fournisseur, 'awa', { cleIdempotence: CLE }, maintenant), { statut: 'enCours' });
  assertEquals(journal, []);

  statutFournisseur = 'reussi';
  assertEquals(await suivrePaiement(depot, fournisseur, 'awa', { cleIdempotence: CLE }, maintenant), { statut: 'reussi' });
  assertEquals(journal, [`inscrire:${CLE}`]);

  // Le paiement d'un autre : refusé comme une clé inconnue.
  await assertRejects(() => suivrePaiement(depot, fournisseur, 'paul', { cleIdempotence: CLE }, maintenant), ErreurSequestre, 'payment_not_found');
});

Deno.test('suivi : une intention déjà tranchée renvoie son statut sans solliciter le fournisseur', async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const { depot } = depotFactice({
    intention: async () => ({
      cle: CLE, type: 'tontine', montant: 25000, referenceFournisseur: 'ENC-1', creeLe: new Date(), acteur: 'awa', statut: 'reussi',
    }),
  });
  assertEquals(await suivrePaiement(depot, fournisseur, 'awa', { cleIdempotence: CLE }), { statut: 'reussi' });
  assertEquals(appels, []);
});
