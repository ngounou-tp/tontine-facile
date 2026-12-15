// Preuve de bout en bout des paiements dans l'application (séquestre), sur
// le projet Supabase de DÉVELOPPEMENT, avec le fournisseur qu'il a vraiment :
// simulé (PAIEMENTS_SIMULES=true) ou MeSomb (clés posées).
//
//   cd supabase/functions && npx -y deno run --allow-net --allow-read --allow-write \
//     ../../scripts/preuve_paiement.ts ../../docs/soumission/journal-paiement-dev.md [--argent-reel]
//
// Déroulé, au nom du client de démonstration (scripts/demo.sh on) :
//   1. mode du fournisseur (payment-link, action « etat » : aucun argent) ;
//   2. une échéance du réfrigérateur payée dans l'application → séquestre ;
//   3. la même demande renvoyée avec la même clé d'idempotence → aucun
//      second débit (« deja ») ;
//   4. le smartphone, soldé : réception confirmée → séquestre versé à la
//      boutique (« verse », référence de versement) ;
//   5. le journal (lignes de paiement telles que la base les garde) est écrit
//      en Markdown.
//
// Avec MeSomb branché, les étapes 2 et 4 font bouger de l'argent réel : le
// script refuse sans --argent-reel. Jamais la production : il ne lit que
// env/dev.json et vérifie APP_ENV=dev.
import { createClient } from 'npm:@supabase/supabase-js@2';

const [sortie, ...options] = Deno.args;
if (!sortie) {
  console.error('Usage : preuve_paiement.ts <journal.md> [--argent-reel]');
  Deno.exit(1);
}
const racine = new URL('../', import.meta.url);
const env = JSON.parse(await Deno.readTextFile(new URL('env/dev.json', racine)));
if (env.APP_ENV !== 'dev') throw new Error('env/dev.json doit annoncer APP_ENV=dev');
const URL_PROJET: string = env.SUPABASE_URL;
const CLE_PUBLIQUE: string = env.SUPABASE_ANON_KEY;

const journal: string[] = [];
const noter = (ligne = '') => {
  journal.push(ligne);
  console.log(ligne);
};
const fonction = async (nom: string, corps: unknown, jeton?: string) => {
  const r = await fetch(`${URL_PROJET}/functions/v1/${nom}`, {
    method: 'POST',
    headers: {
      apikey: CLE_PUBLIQUE,
      'Content-Type': 'application/json',
      ...(jeton ? { Authorization: `Bearer ${jeton}` } : {}),
    },
    body: JSON.stringify(corps),
  });
  return { statut: r.status, json: await r.json().catch(() => null) };
};
const fcfa = (n: number) => `${new Intl.NumberFormat('fr-FR').format(n).replace(/ /g, ' ')} FCFA`;

noter('# Journal d’exécution — paiements dans l’application (projet de développement)');
noter();
noter(`Exécuté le ${new Date().toISOString()} contre \`${new URL(URL_PROJET).host}\`.`);
noter();

// 1. Fournisseur actif.
const etat = await fonction('payment-link', { action: 'etat' });
noter('## 1. Fournisseur de paiement actif');
noter();
noter(`\`payment-link\` → \`{"action":"etat"}\` : HTTP ${etat.statut}, \`${JSON.stringify(etat.json)}\``);
noter();
const mode = etat.json?.mode;
if (mode === 'mesomb' && !options.includes('--argent-reel')) {
  console.error('MeSomb est branché : ce script ferait bouger de l’argent réel. Relancez avec --argent-reel.');
  Deno.exit(1);
}
if (mode !== 'simule' && mode !== 'mesomb') throw new Error(`fournisseur indisponible : ${JSON.stringify(etat.json)}`);

// Comptes de démonstration (mot de passe exposé par seed-demo, démo active).
const demo = await fonction('seed-demo', { action: 'status' });
if (demo.statut !== 200) throw new Error('démo inactive : scripts/demo.sh on');
const client = createClient(URL_PROJET, CLE_PUBLIQUE, { auth: { persistSession: false } });
const { data: session, error: erreurConnexion } = await client.auth.signInWithPassword({
  email: (demo.json.comptes as { parcours: string; email: string }[]).find((c) => c.parcours === 'client')!.email,
  password: demo.json.mot_de_passe,
});
if (erreurConnexion) throw erreurConnexion;
const jeton = session.session!.access_token;

type Paiement = { id: string; payment_date: string; amount: number; method: string; status: string; operator: string | null; provider_reference: string | null; payout_reference: string | null; idempotency_key: string | null; created_at: string };
type Commande = { id: string; product_name: string; status: string; total_amount: number; installments: number; shop_order_payments: Paiement[] };
const commandes = async (): Promise<Commande[]> => {
  const { data, error } = await client.from('shop_orders').select('*, shop_order_payments(*)').eq('customer_id', session.user!.id);
  if (error) throw error;
  return data as Commande[];
};
const tableau = (c: Commande) => {
  noter('| Montant | Moyen | Statut | Opérateur | Référence fournisseur | Référence de versement |');
  noter('|---:|---|---|---|---|---|');
  const ordre = (p: Paiement) => `${p.payment_date} ${p.created_at}`;
  for (const p of [...c.shop_order_payments].sort((a, b) => ordre(a).localeCompare(ordre(b)))) {
    noter(`| ${fcfa(p.amount)} | ${p.method} | ${p.status} | ${p.operator ?? '—'} | ${p.provider_reference ?? '—'} | ${p.payout_reference ?? '—'} |`);
  }
  noter();
};

const avant = await commandes();
const frigo = avant.find((c) => c.status === 'enCours' && c.product_name.startsWith('Réfrigérateur'));
const telephone = avant.find((c) => c.status === 'soldee' && c.product_name.startsWith('Smartphone'));
if (!frigo || !telephone) throw new Error('commandes de démonstration introuvables : scripts/demo.sh reset');

// 2. Échéance payée dans l'application.
const echeance = Math.round(frigo.total_amount / frigo.installments);
const cle = crypto.randomUUID();
const demande = { action: 'payer', commandeId: frigo.id, montant: echeance, operateur: 'mtn', telephone: '691002233', cleIdempotence: cle };
noter(`## 2. Échéance payée dans l’application — « ${frigo.product_name} »`);
noter();
const paye = await fonction('marketplace-escrow', demande, jeton);
noter(`\`marketplace-escrow\` → \`payer\` ${fcfa(echeance)}, MTN MoMo, clé \`${cle}\` : HTTP ${paye.statut}, \`${JSON.stringify(paye.json)}\``);
noter();

// 3. Même clé : aucun second débit.
noter('## 3. Même demande renvoyée (double appui, réseau qui reprend)');
noter();
const rejoue = await fonction('marketplace-escrow', demande, jeton);
noter(`Même clé \`${cle}\` : HTTP ${rejoue.statut}, \`${JSON.stringify(rejoue.json)}\``);
noter();
const lignes = (await commandes()).find((c) => c.id === frigo.id)!;
const avecCle = lignes.shop_order_payments.filter((p) => p.idempotency_key === cle);
noter(`Lignes de paiement portant cette clé : **${avecCle.length}** (le fournisseur n’a été sollicité qu’une fois).`);
noter();
tableau(lignes);

// 4. Réception confirmée : séquestre versé à la boutique.
noter(`## 4. Réception confirmée — « ${telephone.product_name} » (commande soldée)`);
noter();
noter('Avant :');
noter();
tableau(telephone);
const libere = await fonction('marketplace-escrow', { action: 'liberer', commandeId: telephone.id }, jeton);
noter(`\`marketplace-escrow\` → \`liberer\` : HTTP ${libere.statut}, \`${JSON.stringify(libere.json)}\``);
noter();
noter('Après :');
noter();
const apres = (await commandes()).find((c) => c.id === telephone.id)!;
noter(`Statut de la commande : \`${telephone.status}\` → \`${apres.status}\``);
noter();
tableau(apres);

const ok = paye.statut === 200 && rejoue.statut === 200 && rejoue.json?.deja === true && avecCle.length === 1 &&
  libere.statut === 200 && apres.shop_order_payments.filter((p) => p.method === 'application').every((p) => p.status === 'verse');
noter(`## Résultat : ${ok ? '✅ conforme' : '❌ écart, voir ci-dessus'}`);
await Deno.writeTextFile(sortie, journal.join('\n') + '\n');
await client.auth.signOut();
Deno.exit(ok ? 0 : 2);
