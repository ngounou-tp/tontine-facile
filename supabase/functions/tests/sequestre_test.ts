import { assertEquals, assertRejects } from 'jsr:@std/assert@1';

import {
  annuler,
  type DepotSequestre,
  ErreurSequestre,
  type FournisseurPaiement,
  fournisseurIndisponible,
  fournisseurSimule,
  liberer,
  payer,
} from '../_shared/sequestre.ts';

const COMMANDE = '11111111-1111-4111-8111-111111111111';
const CLE = '22222222-2222-4222-8222-222222222222';

/** Fournisseur qui consigne ses appels. */
function fournisseurEspion() {
  const appels: string[] = [];
  const fournisseur: FournisseurPaiement = {
    encaisser: async ({ montant }) => {
      appels.push(`encaisser:${montant}`);
      return { reference: 'ENC-1' };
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

function depotFactice(surcharges: Partial<DepotSequestre> = {}): DepotSequestre {
  return {
    verifierPaiement: async () => null,
    enregistrerPaiement: async () => 'paiement-1',
    preparerVersement: async () => ({ montant: 0, operateur: null, telephone: null, titulaire: null }),
    solderVersement: async () => {},
    preparerRemboursement: async () => [],
    solderRemboursement: async () => {},
    ...surcharges,
  };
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
  const resultat = await payer(depotFactice(), fournisseur, 'bruno', corpsPaiement);
  assertEquals(resultat, { paiementId: 'paiement-1', deja: false });
  assertEquals(appels, ['encaisser:20000']);
});

Deno.test("rien n'est débité si la base refuse le paiement", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const depot = depotFactice({
    verifierPaiement: async () => {
      throw new ErreurSequestre('amount_exceeds_remaining');
    },
  });
  await assertRejects(() => payer(depot, fournisseur, 'bruno', corpsPaiement), ErreurSequestre, 'amount_exceeds_remaining');
  assertEquals(appels, []);
});

Deno.test("un nouvel essai avec la même clé ne débite pas deux fois", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const depot = depotFactice({ verifierPaiement: async () => 'paiement-deja' });
  assertEquals(await payer(depot, fournisseur, 'bruno', corpsPaiement), { paiementId: 'paiement-deja', deja: true });
  assertEquals(appels, []);
});

Deno.test("si l'inscription échoue après l'encaissement, le client est remboursé", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  const depot = depotFactice({
    enregistrerPaiement: async () => {
      throw new ErreurSequestre('amount_exceeds_remaining');
    },
  });
  await assertRejects(() => payer(depot, fournisseur, 'bruno', corpsPaiement), ErreurSequestre);
  assertEquals(appels, ['encaisser:20000', 'rembourser:ENC-1:20000']);
});

Deno.test('les données du paiement sont contrôlées avant tout appel', async () => {
  const { fournisseur } = fournisseurEspion();
  for (const [champ, valeur, code] of [
    ['montant', 0, 'invalid_amount'],
    ['montant', 12.5, 'invalid_amount'],
    ['operateur', 'wave', 'invalid_operator'],
    ['telephone', '+237699000111', 'invalid_phone'],
    ['commandeId', 'x', 'invalid_request'],
  ] as const) {
    await assertRejects(
      () => payer(depotFactice(), fournisseur, 'bruno', { ...corpsPaiement, [champ]: valeur }),
      ErreurSequestre,
      code,
    );
  }
});

Deno.test('la libération verse le séquestre sur le compte de la boutique', async () => {
  const { fournisseur, appels } = fournisseurEspion();
  let reference = '';
  const depot = depotFactice({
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
  const depot = depotFactice({
    preparerVersement: async () => ({ montant: 80000, operateur: null, telephone: null, titulaire: null }),
  });
  await assertRejects(() => liberer(depot, fournisseur, 'bruno', { commandeId: COMMANDE }), ErreurSequestre, 'payout_account_missing');
  assertEquals(appels, []);
});

Deno.test("une commande payée hors application se clôt sans versement", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  assertEquals(await liberer(depotFactice(), fournisseur, 'bruno', { commandeId: COMMANDE }), { verse: 0 });
  assertEquals(appels, []);
});

Deno.test("l'annulation rembourse chaque paiement en séquestre", async () => {
  const { fournisseur, appels } = fournisseurEspion();
  let soldes: unknown[] = [];
  const depot = depotFactice({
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

Deno.test('le simulateur refuse les numéros en 0000, la production non branchée refuse tout', async () => {
  await assertRejects(
    () => fournisseurSimule().encaisser({ montant: 1000, operateur: 'mtn', telephone: '670000000', reference: CLE }),
    ErreurSequestre,
    'payment_declined',
  );
  const { reference } = await fournisseurSimule().encaisser({ montant: 1000, operateur: 'mtn', telephone: '699000111', reference: CLE });
  assertEquals(reference.startsWith('SIM-ENC-'), true);
  await assertRejects(
    () => fournisseurIndisponible().encaisser({ montant: 1000, operateur: 'mtn', telephone: '699000111', reference: CLE }),
    ErreurSequestre,
    'provider_not_configured',
  );
});
