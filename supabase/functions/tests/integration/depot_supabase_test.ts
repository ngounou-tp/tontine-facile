// Intégration : le dépôt de l'Edge Function contre l'API du projet Supabase
// de DÉVELOPPEMENT en ligne. Lancé par `supabase/tests/run_dev.sh` ; ignoré
// sinon. Crée ses comptes jetables (Auth admin) et les supprime à la fin.
import { assertEquals, assertMatch } from 'jsr:@std/assert@1';
import { PostgrestClient } from 'npm:@supabase/postgrest-js@2';

import { depotSupabase } from '../../_shared/depot_supabase.ts';
import { type Message, traiterNouvelleInvitation } from '../../_shared/traitement.ts';

const url = Deno.env.get('SUPABASE_URL');
const cleAnon = Deno.env.get('SUPABASE_ANON_KEY');
const cleSecrete = Deno.env.get('SUPABASE_SECRET_KEY');
const ignore = !url || !cleAnon || !cleSecrete;

/** Anciennes clés (JWT `eyJ…`) : aussi en `Authorization` ; nouvelles (`sb_…`) : `apikey` seul. */
function entetesCle(cle: string): Record<string, string> {
  return cle.startsWith('eyJ') ? { apikey: cle, Authorization: `Bearer ${cle}` } : { apikey: cle };
}

async function requete(methode: string, chemin: string, cle: string, corps?: unknown) {
  const reponse = await fetch(`${url}${chemin}`, {
    method: methode,
    headers: { ...entetesCle(cle), 'Content-Type': 'application/json' },
    body: corps === undefined ? undefined : JSON.stringify(corps),
  });
  const texte = await reponse.text();
  if (!reponse.ok) throw new Error(`${methode} ${chemin} → ${reponse.status} ${texte}`);
  return texte ? JSON.parse(texte) : null;
}

/** Compte confirmé, connecté : son uid et un client PostgREST à son nom. */
async function compte(prenom: string) {
  const email = `it-${Date.now()}-${prenom}@example.com`;
  const motDePasse = `It-${crypto.randomUUID()}`;
  const { id } = await requete('POST', '/auth/v1/admin/users', cleSecrete!, {
    email, password: motDePasse, email_confirm: true,
  });
  const { access_token: jeton } = await requete('POST', '/auth/v1/token?grant_type=password', cleAnon!, {
    email, password: motDePasse,
  });
  const db = new PostgrestClient(`${url}/rest/v1`, { headers: { apikey: cleAnon!, Authorization: `Bearer ${jeton}` } });
  return { id: id as string, db };
}

const silencieux = { info() {}, warn() {}, error() {} };

Deno.test({
  name: "e-mail d'invitation : envoyé une fois, suivi lisible par le bureau seul, dans la langue de l'inviteur",
  ignore,
  async fn() {
    const { id: ADELE, db: adele } = await compte('adele');
    const { id: BRUNO, db: bruno } = await compte('bruno');
    const serveur = new PostgrestClient(`${url}/rest/v1`, { headers: entetesCle(cleSecrete!) });

    const { data: groupId, error: e1 } = await adele.rpc('create_tontine', {
      p_name: 'Njangi des e-mails',
      p_admin_full_name: 'Adèle Tchoumi',
      p_settings: {
        amount_per_name: 25000, names_count: 3, first_due_date: '2026-11-01',
        periodicity: { type: 'tousLesNJours', jours: 7 }, penalty_rule: 'aucune',
        grace_days: 0, shares_mode: 'FIXED_AMOUNT',
      },
    });
    if (e1) throw e1;
    const { data: invites, error: e2 } = await adele.rpc('invite_member', {
      p_group_id: groupId, p_full_name: 'Dina Mbarga', p_email: 'dina@example.com',
    });
    if (e2) throw e2;
    const { code, member_id: memberId } = invites[0];

    // L'inviteur utilise l'application en anglais.
    const { error: e3 } = await serveur.from('profiles').update({ locale: 'en' }).eq('id', ADELE);
    if (e3) throw e3;

    const envoyes: Message[] = [];
    const envoyer = (message: Message) => {
      envoyes.push(message);
      return Promise.resolve('envoye' as const);
    };
    const depot = depotSupabase(serveur);
    assertEquals(await traiterNouvelleInvitation(depot, code, envoyer, { journal: silencieux }), 'envoye');
    assertEquals(await traiterNouvelleInvitation(depot, code, envoyer, { journal: silencieux }), 'ignore');

    assertEquals(envoyes.length, 1);
    assertEquals(envoyes[0].destinataire, 'dina@example.com');
    assertEquals(envoyes[0].sujet, 'Your code to join "Njangi des e-mails" on DjanguiBook');
    assertMatch(envoyes[0].texte, /Adèle Tchoumi has added you/);
    assertMatch(envoyes[0].texte, /25,000 FCFA/);

    const { data: suivi } = await adele.from('invitation_deliveries').select('status, email').eq('member_id', memberId);
    assertEquals(suivi, [{ status: 'envoye', email: 'dina@example.com' }]);

    const { data: vuParBruno } = await bruno.from('invitation_deliveries').select('*').eq('member_id', memberId);
    assertEquals(vuParBruno, []);

    const { error: falsification } = await adele.from('invitation_deliveries')
      .update({ status: 'echec' }).eq('member_id', memberId);
    assertEquals(falsification?.code, '42501');

    await serveur.from('profiles').update({ locale: null }).eq('id', ADELE);
    // Ménage ; un compte encore référencé peut être refusé, sans gêne en dev.
    for (const id of [ADELE, BRUNO]) {
      await requete('DELETE', `/auth/v1/admin/users/${id}`, cleSecrete!).catch(() => {});
    }
  },
});
