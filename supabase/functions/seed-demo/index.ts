// Edge Function : (re)crée les données de démonstration autour du compte
// connecté — PROJET DE DÉVELOPPEMENT SEULEMENT.
//
// Garde-fous :
//   * ne répond que si le secret `DEMO_SEED_ENABLED=true` est posé (jamais
//     en production ; `supabase/deploy.sh` ne déploie cette fonction que sur
//     dev) ;
//   * exige un compte connecté (`auth: 'user'`), qui ne soit pas lui-même un
//     compte fictif ;
//   * ne supprime que les groupes où figure un compte fictif
//     (`@demo.djanguibook.test`) : les vraies données du compte restent.
//
// Les comptes fictifs reçoivent un mot de passe aléatoire jamais conservé :
// ils ne servent qu'à peupler les groupes, personne ne s'y connecte.
import { withSupabase } from 'npm:@supabase/server@1';

import { DOMAINE_DEMO, ORDRE_TABLES, PERSONNES_DEMO, planDemo } from '../_shared/donnees_demo.ts';
import { RECU_DEMO_JPEG_BASE64 } from '../_shared/recu_demo.ts';

function nomDepuis(email: string | undefined, meta: Record<string, unknown> | undefined): string {
  const declare = String(meta?.full_name ?? meta?.name ?? '').trim();
  if (declare.length >= 2) return declare.slice(0, 120);
  const local = (email ?? 'Vous').split('@')[0].replace(/[._-]+/g, ' ').trim();
  const joli = local.split(' ').filter(Boolean).map((m) => m[0].toUpperCase() + m.slice(1)).join(' ');
  return joli.length >= 2 ? joli : 'Moi (démo)';
}

export default {
  fetch: withSupabase({ auth: 'user' }, async (requete, ctx) => {
    if (Deno.env.get('DEMO_SEED_ENABLED') !== 'true') {
      return Response.json({ code: 'demo_disabled' }, { status: 404 });
    }
    if (requete.method !== 'POST') return Response.json({ code: 'method_not_allowed' }, { status: 405 });
    const appelantId = ctx.userClaims?.id;
    if (!appelantId) return Response.json({ code: 'sign_in_required' }, { status: 401 });

    const admin = ctx.supabaseAdmin;
    try {
      const { data: moi, error: erreurMoi } = await admin.auth.admin.getUserById(appelantId);
      if (erreurMoi || !moi.user) throw erreurMoi ?? new Error('appelant introuvable');
      if (moi.user.email?.endsWith(`@${DOMAINE_DEMO}`)) {
        return Response.json({ code: 'forbidden' }, { status: 403 });
      }

      // 1. Comptes fictifs : créés une fois, retrouvés ensuite.
      const existants = new Map<string, string>();
      for (let page = 1; ; page++) {
        const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 1000 });
        if (error) throw error;
        for (const u of data.users) if (u.email?.endsWith(`@${DOMAINE_DEMO}`)) existants.set(u.email, u.id);
        if (data.users.length < 1000) break;
      }
      const comptes: Record<string, string> = {};
      for (const p of PERSONNES_DEMO) {
        let id = existants.get(p.email);
        if (!id) {
          const { data, error } = await admin.auth.admin.createUser({
            email: p.email,
            password: `${crypto.randomUUID()}Aa1!`,
            email_confirm: true,
            user_metadata: { full_name: p.nom, demo: true },
          });
          if (error) throw error;
          id = data.user.id;
        }
        comptes[p.cle] = id;
      }
      const idsFictifs = Object.values(comptes);

      // 2. Purge de la démo précédente.
      const { data: fiches, error: erreurFiches } = await admin
        .from('group_members').select('group_id').in('user_id', idsFictifs);
      if (erreurFiches) throw erreurFiches;
      const groupes = [...new Set((fiches ?? []).map((f: { group_id: string }) => f.group_id))];
      if (groupes.length) {
        const [{ data: preuves }, { data: preuvesAchats }] = await Promise.all([
          admin.from('tontine_proofs').select('storage_path').in('group_id', groupes),
          admin.from('shop_order_payments').select('proof_path').in('group_id', groupes).not('proof_path', 'is', null),
        ]);
        const cheminsTontine = (preuves ?? []).map((p: { storage_path: string }) => p.storage_path);
        const cheminsAchats = (preuvesAchats ?? []).map((p: { proof_path: string }) => p.proof_path);
        if (cheminsTontine.length) await admin.storage.from('proofs').remove(cheminsTontine);
        if (cheminsAchats.length) await admin.storage.from('order-proofs').remove(cheminsAchats);
        // Les clés étrangères entre tables de tontine sont en RESTRICT :
        // enfants d'abord, groupes en dernier.
        for (const table of [...ORDRE_TABLES].reverse()) {
          if (table === 'groups') continue;
          const { error } = await admin.from(table).delete().in('group_id', groupes);
          if (error) throw error;
        }
        const { error } = await admin.from('groups').delete().in('id', groupes);
        if (error) throw error;
      }

      // 3. Nouveau monde de démonstration.
      const { data: profil } = await admin.from('profiles').select('display_name').eq('id', appelantId).maybeSingle();
      const plan = planDemo({
        appelant: {
          id: appelantId,
          nom: nomDepuis(moi.user.email, { full_name: profil?.display_name, ...moi.user.user_metadata }),
          telephone: '690000001',
        },
        comptes,
        aujourdhui: new Date(),
      });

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
      await admin.from('profiles').upsert({ id: appelantId }, { onConflict: 'id', ignoreDuplicates: true });

      return Response.json({
        boutiques: plan.shop_profiles.length,
        produits: plan.shop_products.length,
        commandes: plan.shop_orders.length,
        paiements: plan.shop_order_payments.length,
        tontines: plan.tontine_settings.length,
      });
    } catch (erreur) {
      console.error('seed-demo', erreur);
      return Response.json({ code: 'internal_error' }, { status: 500 });
    }
  }),
};
