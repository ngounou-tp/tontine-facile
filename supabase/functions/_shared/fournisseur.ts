// Choix du fournisseur de paiement d'après les secrets de l'Edge Function.
//
//   PAIEMENTS_SIMULES=true                 projet de développement : aucun argent ne bouge
//   MESOMB_APPLICATION_KEY / _ACCESS_KEY /
//   MESOMB_SECRET_KEY                      MeSomb (sandbox puis production)
//   (rien)                                 paiement dans l'application refusé avec
//                                          `provider_not_configured`
import { fournisseurMeSomb } from './mesomb.ts';
import { type FournisseurPaiement, fournisseurIndisponible, fournisseurSimule } from './sequestre.ts';

export function fournisseurDepuisEnvironnement(env: (nom: string) => string | undefined = (n) => Deno.env.get(n)):
  FournisseurPaiement {
  if (env('PAIEMENTS_SIMULES') === 'true') return fournisseurSimule();
  const applicationKey = env('MESOMB_APPLICATION_KEY');
  const accessKey = env('MESOMB_ACCESS_KEY');
  const secretKey = env('MESOMB_SECRET_KEY');
  if (applicationKey && accessKey && secretKey) return fournisseurMeSomb({ applicationKey, accessKey, secretKey });
  return fournisseurIndisponible();
}
