import { ErreurSequestre } from './sequestre.ts';

/** Exécute une action et la traduit en réponse HTTP : refus métier →
 * `{ code }` avec son statut ; erreur inattendue → 500 sans détail. */
export async function repondre(nom: string, action: () => Promise<unknown>): Promise<Response> {
  try {
    return Response.json(await action());
  } catch (erreur) {
    if (erreur instanceof ErreurSequestre) {
      return Response.json({ code: erreur.code }, { status: erreur.statut });
    }
    console.error(nom, erreur);
    return Response.json({ code: 'internal_error' }, { status: 500 });
  }
}

export async function lireCorps(requete: Request): Promise<Record<string, unknown> | null> {
  if (requete.method !== 'POST') return null;
  try {
    const corps = await requete.json();
    return corps && typeof corps === 'object' ? corps as Record<string, unknown> : null;
  } catch {
    return null;
  }
}
