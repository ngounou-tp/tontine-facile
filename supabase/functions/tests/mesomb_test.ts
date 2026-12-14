import { assertEquals, assertRejects } from 'jsr:@std/assert@1';

import { etatFournisseurDepuisEnvironnement, fournisseurDepuisEnvironnement } from '../_shared/fournisseur.ts';
import { fournisseurMeSomb, issueDe, nonce, signer } from '../_shared/mesomb.ts';
import { ErreurSequestre } from '../_shared/sequestre.ts';

const CLES = { applicationKey: 'app-test', accessKey: 'access-test', secretKey: 'secret-test' };
// 7 décembre 2026, midi UTC : même date locale sous tous les fuseaux usuels.
const DATE = new Date(1796644800000);
const NONCE = 'N'.repeat(40);

// Valeurs attendues calculées indépendamment (Python, hashlib/hmac) en
// suivant l'algorithme du SDK officiel @hachther/mesomb 3.0.2.
Deno.test('signature POST identique à celle du SDK', async () => {
  const autorisation = await signer({
    methode: 'POST',
    url: 'https://mesomb.hachther.com/api/v1.1/payment/collect/',
    corps: JSON.stringify({ amount: 100, service: 'MTN' }),
    nonce: NONCE,
    date: DATE,
    cle: CLES,
  });
  assertEquals(
    autorisation,
    'HMAC-SHA1 Credential=access-test/2026117/payment/mesomb_request, ' +
      'SignedHeaders=content-type;host;x-mesomb-date;x-mesomb-nonce, ' +
      'Signature=3e8fc4cf7f413ef0e1047cd11f19a763814835d5',
  );
});

Deno.test('signature GET : sans content-type, corps « {} », requête signée', async () => {
  const autorisation = await signer({
    methode: 'GET',
    url: 'https://mesomb.hachther.com/api/v1.1/payment/transactions/check/?ids=abc&source=EXTERNAL',
    corps: null,
    nonce: NONCE,
    date: DATE,
    cle: CLES,
  });
  assertEquals(autorisation.includes('SignedHeaders=host;x-mesomb-date;x-mesomb-nonce,'), true);
  assertEquals(autorisation.endsWith('Signature=87ffc7f7c6ee8f0b18859be492c4289c15797fb6'), true);
});

Deno.test('nonce : 40 caractères alphanumériques', () => {
  const n = nonce();
  assertEquals(n.length, 40);
  assertEquals(/^[A-Za-z0-9]+$/.test(n), true);
});

Deno.test('seuls SUCCESS et FAILED sont finaux', () => {
  assertEquals(issueDe({ pk: 'T1', status: 'SUCCESS' }, null), { statut: 'reussi', reference: 'T1' });
  assertEquals(issueDe({ pk: 'T1', status: 'FAILED' }, null), { statut: 'echoue', code: 'declined' });
  assertEquals(issueDe({ pk: 'T1', status: 'PENDING' }, null), { statut: 'enAttente', reference: 'T1' });
  assertEquals(issueDe(undefined, 'R'), { statut: 'enAttente', reference: 'R' });
});

Deno.test("encaissement : en-têtes, corps, et issue inconnue quand le réseau coupe", async () => {
  let recu: Request | null = null;
  const appel = (async (url: string, init: RequestInit) => {
    recu = new Request(url, init);
    return Response.json({ success: true, transaction: { pk: 'MS-1', status: 'SUCCESS' } });
  }) as typeof fetch;
  const issue = await fournisseurMeSomb(CLES, appel).encaisser({
    montant: 5000,
    operateur: 'orange',
    telephone: '655443322',
    reference: 'cle-1',
  });
  assertEquals(issue, { statut: 'reussi', reference: 'MS-1' });
  const requete = recu as unknown as Request;
  assertEquals(requete.url, 'https://mesomb.hachther.com/api/v1.1/payment/collect/');
  assertEquals(requete.headers.get('X-MeSomb-Application'), 'app-test');
  assertEquals(requete.headers.get('X-MeSomb-TrxID'), 'cle-1');
  assertEquals(requete.headers.get('X-MeSomb-OperationMode'), 'synchronous');
  const corps = await requete.json();
  assertEquals([corps.amount, corps.service, corps.payer, corps.fees], [5000, 'ORANGE', '655443322', false]);

  const coupe = (async () => {
    throw new TypeError('network');
  }) as typeof fetch;
  assertEquals(
    await fournisseurMeSomb(CLES, coupe).encaisser({ montant: 5000, operateur: 'mtn', telephone: '677123456', reference: 'k' }),
    { statut: 'enAttente', reference: null },
  );

  const refuse = (async () => Response.json({ detail: 'x' }, { status: 403 })) as typeof fetch;
  await assertRejects(
    () => fournisseurMeSomb(CLES, refuse).encaisser({ montant: 5000, operateur: 'mtn', telephone: '677123456', reference: 'k' }),
    ErreurSequestre,
    'provider_misconfigured',
  );
});

Deno.test('choix du fournisseur selon les secrets', async () => {
  const sim = fournisseurDepuisEnvironnement((n) => (n === 'PAIEMENTS_SIMULES' ? 'true' : undefined));
  assertEquals((await sim.encaisser({ montant: 1, operateur: 'mtn', telephone: '699000111', reference: 'k' })).statut, 'reussi');
  const aucun = fournisseurDepuisEnvironnement(() => undefined);
  await assertRejects(
    () => aucun.encaisser({ montant: 1, operateur: 'mtn', telephone: '699000111', reference: 'k' }),
    ErreurSequestre,
    'provider_not_configured',
  );
});

Deno.test("état du fournisseur : simulé, absent, MeSomb vérifié sans argent puis gardé en cache", async () => {
  const simule = etatFournisseurDepuisEnvironnement((n) => (n === 'PAIEMENTS_SIMULES' ? 'true' : undefined));
  assertEquals(await simule(), { mode: 'simule', joignable: true });
  const aucun = etatFournisseurDepuisEnvironnement(() => undefined);
  assertEquals((await aucun()).mode, 'indisponible');

  const env = (n: string) =>
    ({ MESOMB_APPLICATION_KEY: 'a', MESOMB_ACCESS_KEY: 'b', MESOMB_SECRET_KEY: 'c' } as Record<string, string>)[n];
  const appels: Request[] = [];
  const faux = (statut: number, corps: unknown) => (url: string | URL | Request, init?: RequestInit) => {
    appels.push(new Request(url, init));
    return Promise.resolve(new Response(JSON.stringify(corps), { status: statut }));
  };
  const etat = etatFournisseurDepuisEnvironnement(env, faux(200, { name: 'DjanguiBook', is_live: false }) as typeof fetch);
  assertEquals(await etat(), { mode: 'mesomb', joignable: true, enDirect: false });
  await etat();
  assertEquals(appels.length, 1);
  assertEquals(appels[0].method, 'GET');
  assertEquals(new URL(appels[0].url).pathname, '/api/v1.1/payment/status/');

  const refuse = etatFournisseurDepuisEnvironnement(env, faux(401, { detail: 'x' }) as typeof fetch);
  assertEquals(await refuse(), { mode: 'mesomb', joignable: false, code: 'provider_misconfigured' });
});
