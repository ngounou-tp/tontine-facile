// Choix du fournisseur de paiement d'après les secrets de l'Edge Function.
//
//   PAIEMENTS_SIMULES=true                 projet de développement : aucun argent ne bouge
//   MESOMB_APPLICATION_KEY / _ACCESS_KEY /
//   MESOMB_SECRET_KEY                      MeSomb (sandbox puis production)
//   (rien)                                 paiement dans l'application refusé avec
//                                          `provider_not_configured`
import { type CleMeSomb, type EtatFournisseur, fournisseurMeSomb, verifierMeSomb } from './mesomb.ts';
import { type FournisseurPaiement, fournisseurIndisponible, fournisseurSimule } from './sequestre.ts';

type Env = (nom: string) => string | undefined;

const envDeno: Env = (n) => Deno.env.get(n);

function cleMeSomb(env: Env): CleMeSomb | null {
  const applicationKey = env('MESOMB_APPLICATION_KEY');
  const accessKey = env('MESOMB_ACCESS_KEY');
  const secretKey = env('MESOMB_SECRET_KEY');
  return applicationKey && accessKey && secretKey ? { applicationKey, accessKey, secretKey } : null;
}

export function fournisseurDepuisEnvironnement(env: Env = envDeno): FournisseurPaiement {
  if (env('PAIEMENTS_SIMULES') === 'true') return fournisseurSimule();
  const cle = cleMeSomb(env);
  if (cle) return fournisseurMeSomb(cle);
  return fournisseurIndisponible();
}

/** Mode actif, et pour MeSomb une vérification des clés qui ne fait bouger
 * aucun argent. Le résultat est gardé [dureeCache] ms : la question est
 * publique (clé publishable), elle ne doit pas solliciter MeSomb à chaque appel. */
export function etatFournisseurDepuisEnvironnement(
  env: Env = envDeno,
  appel: typeof fetch = fetch,
  dureeCache = 5 * 60 * 1000,
): () => Promise<EtatFournisseur> {
  let memoire: { etat: EtatFournisseur; le: number } | null = null;
  return async () => {
    if (env('PAIEMENTS_SIMULES') === 'true') return { mode: 'simule', joignable: true };
    const cle = cleMeSomb(env);
    if (!cle) return { mode: 'indisponible', joignable: false, code: 'provider_not_configured' };
    if (memoire && Date.now() - memoire.le < dureeCache) return memoire.etat;
    const etat = await verifierMeSomb(cle, appel);
    memoire = { etat, le: Date.now() };
    return etat;
  };
}
