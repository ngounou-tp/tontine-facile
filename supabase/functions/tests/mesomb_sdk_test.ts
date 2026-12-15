// Conformité au SDK officiel MeSomb (@hachther/mesomb 3.0.2).
//
// Un faux serveur MeSomb reçoit chaque requête de notre client et en vérifie
// la signature avec le signataire du SDK lui-même, à partir de ce qui
// circule réellement (méthode, adresse, en-têtes date et nonce, corps) : si
// la vérification passe, le vrai serveur, qui applique le même algorithme,
// accepte la requête. Le corps et les en-têtes d'un encaissement sont aussi
// comparés à ceux que le SDK envoie pour le même paiement.
import { assert, assertEquals } from 'jsr:@std/assert@1';
import { PaymentOperation, Signature } from 'npm:@hachther/mesomb@3.0.2';

import { fournisseurMeSomb, verifierMeSomb } from '../_shared/mesomb.ts';

const CLES = { applicationKey: 'app-djanguibook', accessKey: 'acces-test', secretKey: 'secret-test-1234' };

type Recue = { methode: string; url: string; entetes: Headers; corps: string | null };

/** Vérification côté serveur, avec le signataire du SDK. */
async function signatureValide(r: Recue, secret = CLES.secretKey): Promise<boolean> {
  const date = new Date(Number(r.entetes.get('x-mesomb-date')));
  const nonce = r.entetes.get('x-mesomb-nonce') ?? '';
  const corps = r.corps ? JSON.parse(r.corps) : undefined;
  const avecCorps = r.methode !== 'GET' && corps;
  const attendue = await Signature.signRequestAsync(
    'payment',
    r.methode,
    r.url,
    date,
    nonce,
    { accessKey: CLES.accessKey, secretKey: secret },
    avecCorps ? { 'content-type': 'application/json' } : {},
    corps || {},
  );
  return r.entetes.get('authorization') === attendue;
}

/** Faux serveur MeSomb : enregistre la requête, répond [reponse]. */
function serveur(reponse: unknown, recues: Recue[]) {
  return (async (url: string | URL | Request, init?: RequestInit) => {
    const requete = new Request(url, init);
    recues.push({
      methode: requete.method,
      url: requete.url,
      entetes: requete.headers,
      corps: requete.method === 'GET' ? null : await requete.text(),
    });
    return Response.json(reponse);
  }) as typeof fetch;
}

const SUCCES = { success: true, status: 'SUCCESS', transaction: { pk: 'MS-42', status: 'SUCCESS', amount: 15000 } };

Deno.test('MeSomb accepterait chaque requête : signature vérifiée avec le SDK officiel', async () => {
  const recues: Recue[] = [];
  const client = fournisseurMeSomb(CLES, serveur(SUCCES, recues));
  await client.encaisser({ montant: 15000, operateur: 'mtn', telephone: '677123456', reference: 'paiement-7f3a' });
  await client.verser({ montant: 14250, operateur: 'orange', telephone: '655443322', titulaire: 'Grace Mbarga', reference: 'versement-7f3a' });
  await client.rembourser({ referenceEncaissement: 'MS-42', montant: 15000 });
  const verification = fournisseurMeSomb(CLES, serveur([{ pk: 'MS-42', status: 'SUCCESS' }], recues));
  await verification.statut({ reference: 'paiement-7f3a', referenceFournisseur: null });
  await verification.statut({ reference: 'paiement-7f3a', referenceFournisseur: 'MS-42' });
  await verifierMeSomb(CLES, serveur({ name: 'DjanguiBook', is_live: false }, recues));

  assertEquals(
    recues.map((r) => `${r.methode} ${new URL(r.url).pathname}`),
    [
      'POST /api/v1.1/payment/collect/',
      'POST /api/v1.1/payment/deposit/',
      'POST /api/v1.1/payment/refund/',
      'GET /api/v1.1/payment/transactions/check/',
      'GET /api/v1.1/payment/transactions/check/',
      'GET /api/v1.1/payment/status/',
    ],
  );
  for (const r of recues) assert(await signatureValide(r), `${r.methode} ${r.url}`);
});

Deno.test('la vérification est réelle : corps modifié ou mauvaise clé, signature refusée', async () => {
  const recues: Recue[] = [];
  await fournisseurMeSomb(CLES, serveur(SUCCES, recues)).encaisser({
    montant: 15000,
    operateur: 'mtn',
    telephone: '677123456',
    reference: 'paiement-7f3a',
  });
  const [r] = recues;
  assert(await signatureValide(r));
  assertEquals(await signatureValide({ ...r, corps: r.corps!.replace('15000', '150000') }), false);
  assertEquals(await signatureValide(r, 'autre-secret'), false);
});

Deno.test('encaissement : même corps et mêmes en-têtes MeSomb que le SDK officiel', async () => {
  // Requête du SDK pour le même paiement, interceptée.
  const duSdk: Recue[] = [];
  const fetchOriginal = globalThis.fetch;
  globalThis.fetch = serveur(SUCCES, duSdk);
  try {
    await new PaymentOperation({
      applicationKey: CLES.applicationKey,
      accessKey: CLES.accessKey,
      secretKey: CLES.secretKey,
      language: 'fr',
    }).makeCollect({
      amount: 15000,
      service: 'MTN',
      payer: '677123456',
      trxID: 'paiement-7f3a',
      fees: false,
      mode: 'synchronous',
    });
  } finally {
    globalThis.fetch = fetchOriginal;
  }
  const notre: Recue[] = [];
  await fournisseurMeSomb(CLES, serveur(SUCCES, notre)).encaisser({
    montant: 15000,
    operateur: 'mtn',
    telephone: '677123456',
    reference: 'paiement-7f3a',
  });

  const [sdk] = duSdk;
  const [nous] = notre;
  assertEquals(nous.url, sdk.url);
  assertEquals(JSON.parse(nous.corps!), JSON.parse(sdk.corps!));
  for (const entete of ['content-type', 'x-mesomb-application', 'x-mesomb-trxid', 'x-mesomb-operationmode', 'accept-language']) {
    assertEquals(nous.entetes.get(entete), sdk.entetes.get(entete), entete);
  }
  // Les deux portent une signature valide (date et nonce propres à chacune).
  assert(await signatureValide(sdk));
  assert(await signatureValide(nous));
});
