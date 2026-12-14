// Client MeSomb (agrégateur MTN MoMo / Orange Money) pour Deno.
//
// Signature des requêtes reprise À L'IDENTIQUE du SDK officiel
// `@hachther/mesomb` 3.0.2 (dist/signers/canonical.js et WebCryptoSigner) —
// y compris ses particularités : en-tête `host` signé sous forme d'origine
// (`https://…`), horodatage en millisecondes, portée de date avec le mois
// commençant à 0 et sans zéros (`2026117/payment/mesomb_request` pour le
// 7 décembre 2026).
//
// À valider en sandbox MeSomb avant la production (voir le README) : le
// serveur n'a pas pu être interrogé lors de l'écriture.
//
// Secrets de l'Edge Function : MESOMB_APPLICATION_KEY, MESOMB_ACCESS_KEY,
// MESOMB_SECRET_KEY (jamais dans le code ni dans un fichier versionné).

import { ErreurSequestre, type FournisseurPaiement, type Issue, type Operateur } from './sequestre.ts';

export type CleMeSomb = { applicationKey: string; accessKey: string; secretKey: string };

const HOTE = 'https://mesomb.hachther.com';
const VERSION = 'v1.1';
const ALGORITHME = 'HMAC-SHA1';

const encodeur = new TextEncoder();

function hex(octets: ArrayBuffer): string {
  return [...new Uint8Array(octets)].map((o) => o.toString(16).padStart(2, '0')).join('');
}

async function sha1(texte: string): Promise<string> {
  return hex(await crypto.subtle.digest('SHA-1', encodeur.encode(texte)));
}

async function hmacSha1(cle: string, texte: string): Promise<string> {
  const k = await crypto.subtle.importKey('raw', encodeur.encode(cle), { name: 'HMAC', hash: 'SHA-1' }, false, ['sign']);
  return hex(await crypto.subtle.sign('HMAC', k, encodeur.encode(texte)));
}

/** Nonce de 40 caractères alphanumériques (même format que le SDK). */
export function nonce(): string {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  const octets = crypto.getRandomValues(new Uint8Array(40));
  return [...octets].map((o) => alphabet[o % alphabet.length]).join('');
}

/** En-tête `Authorization` d'une requête (SDK : `CryptoJsSigner.signRequest`). */
export async function signer(p: {
  methode: 'GET' | 'POST';
  url: string;
  corps: string | null;
  nonce: string;
  date: Date;
  cle: CleMeSomb;
  service?: string;
}): Promise<string> {
  const url = new URL(p.url);
  const entetes: Record<string, string> = p.methode === 'POST' ? { 'content-type': 'application/json' } : {};
  entetes.host = `${url.protocol}//${url.host}`;
  entetes['x-mesomb-date'] = String(p.date.getTime());
  entetes['x-mesomb-nonce'] = p.nonce;
  const cles = Object.keys(entetes).sort();
  const canoniques = cles.map((c) => `${c}:${entetes[c]}`).join('\n');
  const signes = cles.join(';');
  const requete = url.search ? url.search.substring(1) : '';
  const chemin = encodeURI(url.pathname);
  const portee = `${p.date.getFullYear()}${p.date.getMonth()}${p.date.getDate()}/${p.service ?? 'payment'}/mesomb_request`;
  const empreinteCorps = await sha1(p.corps ?? '{}');
  const canonique = `${p.methode}\n${chemin}\n${requete}\n${canoniques}\n${signes}\n${empreinteCorps}`;
  const aSigner = `${ALGORITHME}\n${p.date.getTime()}\n${portee}\n${await sha1(canonique)}`;
  const signature = await hmacSha1(p.cle.secretKey, aSigner);
  return `${ALGORITHME} Credential=${p.cle.accessKey}/${portee}, SignedHeaders=${signes}, Signature=${signature}`;
}

const service = (o: Operateur) => (o === 'mtn' ? 'MTN' : 'ORANGE');

type Transaction = { pk?: string; status?: string; message?: string; amount?: number };
type Reponse = { success?: boolean; message?: string; status?: string; reference?: string; transaction?: Transaction };

/** Issue d'une transaction MeSomb. Seuls SUCCESS et FAILED sont finaux ;
 * tout le reste (PENDING, ONGOING…) se tranche à la réconciliation. */
export function issueDe(t: Transaction | undefined, repli: string | null): Issue {
  const statut = t?.status?.toUpperCase();
  if (statut === 'SUCCESS' && t?.pk) return { statut: 'reussi', reference: t.pk };
  if (statut === 'FAILED' || statut === 'REFUNDED') return { statut: 'echoue', code: 'declined' };
  return { statut: 'enAttente', reference: t?.pk ?? repli };
}

async function requeteMeSomb(
  cle: CleMeSomb,
  appel: typeof fetch,
  methode: 'GET' | 'POST',
  chemin: string,
  corps: Record<string, unknown> | null,
  options: { trxId?: string; mode?: string } = {},
): Promise<{ statut: number; json: unknown }> {
  const url = `${HOTE}/api/${VERSION}/${chemin}`;
  const date = new Date();
  const n = nonce();
  const texte = corps ? JSON.stringify(corps) : null;
  const entetes: Record<string, string> = {
    'x-mesomb-date': String(date.getTime()),
    'x-mesomb-nonce': n,
    'Content-Type': 'application/json',
    'X-MeSomb-Application': cle.applicationKey,
    'X-MeSomb-OperationMode': options.mode ?? 'asynchronous',
    'X-MeSomb-Source': 'DjanguiBook/1',
    'Accept-Language': 'fr',
    Authorization: await signer({ methode, url, corps: texte, nonce: n, date, cle }),
  };
  if (options.trxId) entetes['X-MeSomb-TrxID'] = options.trxId;
  const reponse = await appel(url, { method: methode, headers: entetes, body: methode === 'POST' ? texte ?? '{}' : undefined });
  const brut = await reponse.text();
  let json: unknown = null;
  try {
    json = brut ? JSON.parse(brut) : null;
  } catch {
    json = null;
  }
  return { statut: reponse.status, json };
}

/** Mode de paiement réellement actif, pour l'afficher hors production. */
export type EtatFournisseur = {
  mode: 'simule' | 'mesomb' | 'indisponible';
  /** MeSomb a répondu avec ces clés (sans faire bouger d'argent). */
  joignable: boolean;
  /** Application MeSomb en production (`is_live`) plutôt qu'en sandbox. */
  enDirect?: boolean;
  code?: string;
};

/** Vérifie les clés MeSomb sans aucun mouvement d'argent :
 * `GET payment/status/` renvoie la fiche de l'application. */
export async function verifierMeSomb(cle: CleMeSomb, appel: typeof fetch = fetch): Promise<EtatFournisseur> {
  try {
    const r = await requeteMeSomb(cle, appel, 'GET', 'payment/status/', null);
    if (r.statut === 401 || r.statut === 403) return { mode: 'mesomb', joignable: false, code: 'provider_misconfigured' };
    if (r.statut >= 400) return { mode: 'mesomb', joignable: false, code: 'provider_unavailable' };
    // deno-lint-ignore no-explicit-any
    return { mode: 'mesomb', joignable: true, enDirect: (r.json as any)?.is_live === true };
  } catch {
    return { mode: 'mesomb', joignable: false, code: 'provider_unavailable' };
  }
}

export function fournisseurMeSomb(cle: CleMeSomb, appel: typeof fetch = fetch): FournisseurPaiement {
  const requete = (
    methode: 'GET' | 'POST',
    chemin: string,
    corps: Record<string, unknown> | null,
    options: { trxId?: string; mode?: string } = {},
  ) => requeteMeSomb(cle, appel, methode, chemin, corps, options);

  function erreurHttp(statut: number, json: unknown): ErreurSequestre {
    // deno-lint-ignore no-explicit-any
    const code = (json as any)?.code;
    if (statut === 401 || statut === 403) return new ErreurSequestre('provider_misconfigured', 503);
    if (statut === 400) return new ErreurSequestre(code === 'subscriber-not-found' ? 'invalid_phone' : 'payment_declined', 402);
    return new ErreurSequestre('provider_unavailable', 503);
  }

  return {
    async encaisser({ montant, operateur, telephone, reference }) {
      let r: { statut: number; json: unknown };
      try {
        r = await requete(
          'POST',
          'payment/collect/',
          {
            amount: montant,
            service: service(operateur),
            payer: telephone,
            country: 'CM',
            currency: 'XAF',
            amount_currency: 'XAF',
            // Frais à la charge du payeur : la boutique reçoit le montant entier.
            fees: false,
            conversion: false,
          },
          { trxId: reference, mode: 'synchronous' },
        );
      } catch {
        // Réseau coupé pendant la demande : issue inconnue, la réconciliation
        // la retrouvera par notre référence.
        return { statut: 'enAttente', reference: null };
      }
      if (r.statut >= 500) return { statut: 'enAttente', reference: null };
      if (r.statut >= 400) throw erreurHttp(r.statut, r.json);
      return issueDe((r.json as Reponse)?.transaction, null);
    },

    async statut({ reference, referenceFournisseur }) {
      const chemin = referenceFournisseur
        ? `payment/transactions/check/?ids=${encodeURIComponent(referenceFournisseur)}&source=MESOMB`
        : `payment/transactions/check/?ids=${encodeURIComponent(reference)}&source=EXTERNAL`;
      const r = await requete('GET', chemin, null);
      if (r.statut >= 400) throw erreurHttp(r.statut, r.json);
      const liste = (Array.isArray(r.json) ? r.json : []) as Transaction[];
      if (liste.length === 0) return { statut: 'introuvable' };
      return issueDe(liste[0], referenceFournisseur);
    },

    async verser({ montant, operateur, telephone, reference }) {
      const r = await requete(
        'POST',
        'payment/deposit/',
        {
          amount: montant,
          service: service(operateur),
          receiver: telephone,
          country: 'CM',
          currency: 'XAF',
          amount_currency: 'XAF',
          conversion: false,
        },
        { trxId: reference },
      );
      if (r.statut >= 400) throw erreurHttp(r.statut, r.json);
      const issue = issueDe((r.json as Reponse)?.transaction, null);
      if (issue.statut === 'echoue') throw new ErreurSequestre('payout_failed', 502);
      // En attente : référence conservée, contrôlée par la réconciliation.
      return { reference: issue.reference ?? `en-attente-${reference}` };
    },

    async rembourser({ referenceEncaissement, montant }) {
      const r = await requete('POST', 'payment/refund/', {
        id: referenceEncaissement,
        amount: montant,
        currency: 'XAF',
        amount_currency: 'XAF',
        conversion: false,
      });
      if (r.statut >= 400) throw erreurHttp(r.statut, r.json);
      const issue = issueDe((r.json as Reponse)?.transaction, null);
      if (issue.statut === 'echoue') throw new ErreurSequestre('refund_failed', 502);
      return { reference: issue.reference ?? `remboursement-${referenceEncaissement}` };
    },
  };
}
