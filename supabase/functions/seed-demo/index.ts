// Edge Function : la démo de DjanguiBook — PROJET DE DÉVELOPPEMENT SEULEMENT.
//
//   POST {"action": "status"} la démo est-elle active ? ses comptes, leur
//                             mot de passe et le code d'invitation (écran de
//                             connexion de l'app de dev)
//   POST {"action": "seed"}   (re)crée le monde de démonstration et les
//                             comptes de chaque parcours (voir donnees_demo.ts)
//   POST {"action": "purge"}  retire TOUT ce qui est démo : groupes, fichiers,
//                             et les comptes @demo.djanguibook.test eux-mêmes
//   POST {"action": "google", "compte": "<clé>"}
//                             « Continuer avec Google » simulé : ouvre la
//                             session d'une identité de COMPTES_GOOGLE_DEMO
//                             (créée au premier passage) sans passer par
//                             Google ; renvoie un jeton de lien magique que
//                             l'app échange contre la session (verifyOTP)
//
// Garde-fous :
//   * ne répond que si le secret `DEMO_SEED_ENABLED=true` est posé (jamais
//     en production : `supabase/deploy.sh` ne déploie cette fonction que sur
//     dev, et `scripts/demo.sh` refuse la production) ;
//   * « status » et « seed » : clé secrète (script) ou clé publique (app de
//     dev, bouton « Réinitialiser la démo ») ; « purge » : clé secrète
//     seulement ;
//   * ne touche qu'aux groupes où figure un compte de démonstration, et aux
//     comptes dont l'adresse est en `@demo.djanguibook.test` ;
//   * « google » n'ouvre que les identités de la liste fermée
//     COMPTES_GOOGLE_DEMO, toutes dans ce domaine : jamais un vrai compte.
import { withSupabase } from 'npm:@supabase/server@1';

import {
  CODE_INVITATION_DEMO,
  COMPTES_GOOGLE_DEMO,
  DOMAINE_DEMO,
  MOT_DE_PASSE_DEMO,
  ORDRE_TABLES,
  PERSONNES_DEMO,
  planDemo,
} from '../_shared/donnees_demo.ts';
import { RECU_DEMO_JPEG_BASE64 } from '../_shared/recu_demo.ts';

// deno-lint-ignore no-explicit-any
type Admin = any;

/** Comptes de démonstration existants, par adresse. */
async function comptesDemo(admin: Admin): Promise<Map<string, string>> {
  const trouves = new Map<string, string>();
  for (let page = 1; ; page++) {
    const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) throw error;
    for (const u of data.users) if (u.email?.endsWith(`@${DOMAINE_DEMO}`)) trouves.set(u.email, u.id);
    if (data.users.length < 1000) break;
  }
  return trouves;
}

/** Retire les groupes de démonstration (et leurs fichiers). */
async function purgerGroupes(admin: Admin, idsDemo: string[]) {
  if (!idsDemo.length) return 0;
  const { data: fiches, error: erreurFiches } = await admin.from('group_members').select('group_id').in('user_id', idsDemo);
  if (erreurFiches) throw erreurFiches;
  const groupes = [...new Set((fiches ?? []).map((f: { group_id: string }) => f.group_id))];
  if (!groupes.length) return 0;
  const [{ data: preuves }, { data: preuvesAchats }] = await Promise.all([
    admin.from('tontine_proofs').select('storage_path').in('group_id', groupes),
    admin.from('shop_order_payments').select('proof_path').in('group_id', groupes).not('proof_path', 'is', null),
  ]);
  const cheminsTontine = (preuves ?? []).map((p: { storage_path: string }) => p.storage_path);
  const cheminsAchats = (preuvesAchats ?? []).map((p: { proof_path: string }) => p.proof_path);
  if (cheminsTontine.length) await admin.storage.from('proofs').remove(cheminsTontine);
  if (cheminsAchats.length) await admin.storage.from('order-proofs').remove(cheminsAchats);
  // Les clés étrangères entre tables de tontine sont en RESTRICT : enfants
  // d'abord, groupes en dernier.
  for (const table of [...ORDRE_TABLES].reverse()) {
    if (table === 'groups') continue;
    const { error } = await admin.from(table).delete().in('group_id', groupes);
    if (error) throw new Error(`${table}: ${error.message}`);
  }
  const { error } = await admin.from('groups').delete().in('id', groupes);
  if (error) throw error;
  return groupes.length;
}

async function semer(admin: Admin) {
  // 1. Comptes : ceux des parcours avec le mot de passe connu, les figurants
  //    avec un mot de passe aléatoire jamais conservé.
  const existants = await comptesDemo(admin);
  const comptes: Record<string, string> = {};
  for (const p of PERSONNES_DEMO) {
    const motDePasse = p.parcours ? MOT_DE_PASSE_DEMO : `${crypto.randomUUID()}Aa1!`;
    let id = existants.get(p.email);
    if (id) {
      if (p.parcours) {
        const { error } = await admin.auth.admin.updateUserById(id, { password: motDePasse, email_confirm: true });
        if (error) throw error;
      }
    } else {
      const { data, error } = await admin.auth.admin.createUser({
        email: p.email,
        password: motDePasse,
        email_confirm: true,
        user_metadata: { full_name: p.nom, demo: true },
      });
      if (error) throw error;
      id = data.user.id;
    }
    comptes[p.cle] = id!;
  }

  // 2. Purge de la démo précédente (groupes ouverts par les identités Google
  //    simulées compris, qui repartent de zéro), puis nouveau monde.
  const googleNeufs = COMPTES_GOOGLE_DEMO.filter((c) => c.neuf)
    .map((c) => existants.get(c.email))
    .filter((id): id is string => !!id);
  await purgerGroupes(admin, [...Object.values(comptes), ...googleNeufs]);
  for (const id of googleNeufs) {
    const { error } = await admin.auth.admin.deleteUser(id);
    if (error) throw error;
  }
  const plan = planDemo({ comptes, aujourdhui: new Date() });

  const recu = Uint8Array.from(atob(RECU_DEMO_JPEG_BASE64), (c) => c.charCodeAt(0));
  for (const [bucket, chemin] of plan.fichiers) {
    const { error } = await admin.storage.from(bucket).upload(chemin, recu, { contentType: 'image/jpeg', upsert: true });
    if (error) throw error;
  }
  for (const table of ORDRE_TABLES) {
    const lignes = plan[table];
    if (!lignes.length) continue;
    const { error } = await admin.from(table).insert(lignes);
    if (error) throw new Error(`${table}: ${error.message}`);
  }
  const profils = PERSONNES_DEMO.map((p) => ({ id: comptes[p.cle], display_name: p.nom }));
  await admin.from('profiles').upsert(profils, { onConflict: 'id' });

  return {
    comptes: PERSONNES_DEMO.filter((p) => p.parcours).map((p) => ({ parcours: p.parcours, email: p.email, nom: p.nom })),
    code_invitation: CODE_INVITATION_DEMO,
    boutiques: plan.shop_profiles.length,
    produits: plan.shop_products.length,
    commandes: plan.shop_orders.length,
    tontines: plan.tontine_settings.length,
  };
}

/** Session d'une identité Google simulée : jeton de lien magique à usage unique. */
async function connexionGoogle(admin: Admin, cle: unknown) {
  const identite = COMPTES_GOOGLE_DEMO.find((c) => c.cle === cle);
  if (!identite) return Response.json({ code: 'unknown_account' }, { status: 400 });
  const existants = await comptesDemo(admin);
  if (!existants.has(identite.email)) {
    // Un compte de parcours n'existe qu'une fois la démo semée.
    if (!identite.neuf) return Response.json({ code: 'demo_not_seeded' }, { status: 409 });
    // Premier passage par Google : compte créé à la volée, sans mot de
    // passe, avec le nom que Google aurait transmis.
    const { error } = await admin.auth.admin.createUser({
      email: identite.email,
      email_confirm: true,
      user_metadata: { full_name: identite.nom, name: identite.nom, demo: true, google_simule: true },
    });
    if (error) throw error;
  }
  const { data, error } = await admin.auth.admin.generateLink({ type: 'magiclink', email: identite.email });
  if (error) throw error;
  return Response.json({ email: identite.email, token_hash: data.properties.hashed_token });
}

async function purger(admin: Admin) {
  const existants = await comptesDemo(admin);
  const groupes = await purgerGroupes(admin, [...existants.values()]);
  for (const id of existants.values()) {
    const { error } = await admin.auth.admin.deleteUser(id);
    if (error) throw error;
  }
  return { groupes, comptes: existants.size };
}

export default {
  fetch: withSupabase({ auth: ['secret', 'publishable'] }, async (requete, ctx) => {
    if (Deno.env.get('DEMO_SEED_ENABLED') !== 'true') {
      return Response.json({ code: 'demo_disabled' }, { status: 404 });
    }
    if (requete.method !== 'POST') return Response.json({ code: 'method_not_allowed' }, { status: 405 });
    const corps = await requete.json().catch(() => ({}));
    const action = corps?.action ?? 'seed';
    try {
      if (action === 'status') {
        return Response.json({
          active: true,
          mot_de_passe: MOT_DE_PASSE_DEMO,
          code_invitation: CODE_INVITATION_DEMO,
          comptes: PERSONNES_DEMO.filter((p) => p.parcours).map((p) => ({ parcours: p.parcours, email: p.email, nom: p.nom })),
          google: COMPTES_GOOGLE_DEMO,
        });
      }
      if (action === 'seed') return Response.json(await semer(ctx.supabaseAdmin));
      if (action === 'google') return await connexionGoogle(ctx.supabaseAdmin, corps?.compte);
      if (action === 'purge') {
        // Retirer la démo est réservé au script (clé secrète).
        if (ctx.authMode !== 'secret') return Response.json({ code: 'forbidden' }, { status: 403 });
        return Response.json(await purger(ctx.supabaseAdmin));
      }
      return Response.json({ code: 'invalid_action' }, { status: 400 });
    } catch (erreur) {
      console.error('seed-demo', erreur);
      return Response.json({ code: 'internal_error' }, { status: 500 });
    }
  }),
};
