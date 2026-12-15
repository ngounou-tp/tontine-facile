import { assert, assertEquals } from 'jsr:@std/assert@1';

import {
  CODE_INVITATION_DEMO,
  COMPTES_GOOGLE_DEMO,
  DOMAINE_DEMO,
  ORDRE_TABLES,
  PERSONNES_DEMO,
  planDemo,
} from '../_shared/donnees_demo.ts';

Deno.test('les comptes Google simulés restent dans le domaine de démonstration', () => {
  const cles = new Set(COMPTES_GOOGLE_DEMO.map((c) => c.cle));
  assertEquals(cles.size, COMPTES_GOOGLE_DEMO.length);
  for (const c of COMPTES_GOOGLE_DEMO) {
    assert(c.email.endsWith(`@${DOMAINE_DEMO}`), c.email);
    const persona = PERSONNES_DEMO.find((p) => p.email === c.email);
    // Une identité « connue » retrouve un compte de parcours ; une neuve n'en
    // recouvre aucun (sinon la réinitialisation l'effacerait du monde démo).
    if (c.neuf) assertEquals(persona, undefined, c.email);
    else assert(persona?.parcours, c.email);
  }
});

let compteur = 0;
const plan = planDemo({
  comptes: Object.fromEntries(PERSONNES_DEMO.map((p) => [p.cle, `uid-${p.cle}`])),
  aujourdhui: new Date(Date.UTC(2026, 11, 4, 9)),
  uuid: () => `id-${++compteur}`,
});

const somme = (ordre: string, statuts: string[]) =>
  plan.shop_order_payments
    .filter((p) => p.order_id === ordre && statuts.includes(String(p.status)))
    .reduce((t, p) => t + Number(p.amount), 0);

const groupesDe = (cle: string) => plan.group_members.filter((m) => m.user_id === `uid-${cle}`);

Deno.test('une boutique par catégorie principale, plus celle de la commerçante ; certaines en vendent plusieurs', () => {
  const categories = new Set(plan.shop_profiles.map((p) => p.category));
  assertEquals(categories.size, 8);
  assertEquals(plan.shop_profiles.length, 9);
  for (const p of plan.shop_profiles) assertEquals((p.categories as string[])[0], p.category, 'la principale en tête');
  assert(plan.shop_profiles.some((p) => (p.categories as string[]).length > 1), 'boutiques multi-catégories');
  assert(plan.shop_products.some((p) => p.availability === 'sur_commande'));
  assert(plan.shop_products.some((p) => p.warranty_months != null && p.delivery != null));
});

Deno.test('chaque compte de démonstration a son parcours', () => {
  const parcours = PERSONNES_DEMO.filter((p) => p.parcours);
  assertEquals(parcours.map((p) => p.parcours), ['presidente', 'tresorier', 'membre', 'commercante', 'client', 'nouveau']);
  for (const p of PERSONNES_DEMO) assert(p.email.endsWith(`@${DOMAINE_DEMO}`), 'retirable d’un coup');

  const amies = plan.groups.find((g) => g.name === 'Tontine des amies (démo)')!.id;
  const role = (cle: string, groupe: unknown) => groupesDe(cle).find((m) => m.group_id === groupe)?.roles as string[] | undefined;
  assertEquals(role('aicha', amies), ['owner'], 'présidente');
  assertEquals(role('paul', amies), ['treasurer'], 'trésorier');
  assertEquals(role('fatou', amies), ['member'], 'membre');
  assertEquals(groupesDe('fatou').length, 2, 'Fatou a deux tontines à basculer');
  assert(plan.tontine_declarations.some((d) => d.created_by === 'uid-fatou' && d.status === 'enAttente'), 'une déclaration à valider');

  const boutiqueGrace = plan.groups.find((g) => g.name === 'Grace Électro (démo)')!.id;
  assertEquals(role('grace', boutiqueGrace), ['owner', 'treasurer'], 'commerçante');
  assert(plan.shop_orders.some((o) => o.group_id === boutiqueGrace && o.status === 'enAttente'), 'des demandes à traiter');

  assertEquals(groupesDe('jean').length, 0, 'le client n’a pas de groupe');
  assertEquals(groupesDe('nadia').length, 0, 'compte neuf');
  const invitation = plan.group_invitations.find((i) => i.code === CODE_INVITATION_DEMO)!;
  assertEquals(invitation.group_id, amies, 'Nadia peut rejoindre avec le code');
});

Deno.test('les montants des commandes respectent les règles du serveur', () => {
  for (const o of plan.shop_orders) {
    const acquis = somme(String(o.id), ['confirme', 'sequestre', 'verse']);
    const reserve = acquis + somme(String(o.id), ['enAttente']);
    assert(reserve <= Number(o.total_amount), `${o.product_name} : trop payé`);
    if (['soldee', 'livree'].includes(String(o.status))) {
      assertEquals(acquis, Number(o.total_amount), `${o.product_name} (${o.status}) doit être payée en entier`);
    }
    if (o.status === 'enCours') assert(acquis < Number(o.total_amount));
    if (['enCours', 'soldee', 'livree', 'litige'].includes(String(o.status))) assert(o.first_due_date);
    if (['refusee', 'litige'].includes(String(o.status))) assert(String(o.reason ?? '').trim());
  }
});

Deno.test('chaque paiement est cohérent avec son mode', () => {
  for (const p of plan.shop_order_payments) {
    if (p.method === 'application') {
      assert(['sequestre', 'verse', 'rembourse'].includes(String(p.status)));
      assert(p.operator && p.payer_phone && p.provider_reference);
    } else {
      assert(['enAttente', 'confirme', 'conteste'].includes(String(p.status)));
      assert(String(p.proof_path).startsWith(`${p.order_id}/`));
      assert(plan.fichiers.some(([b, c]) => b === 'order-proofs' && c === p.proof_path), 'preuve déposée');
    }
  }
});

Deno.test('une seule commande ouverte par client et par produit', () => {
  const ouvertes = plan.shop_orders.filter((o) => ['enAttente', 'enCours', 'soldee', 'litige'].includes(String(o.status)));
  const cles = ouvertes.map((o) => `${o.customer_id}:${o.product_id}`);
  assertEquals(new Set(cles).size, cles.length);
});

Deno.test("le client voit chaque état d'une commande", () => {
  const etats = new Set(plan.shop_orders.filter((o) => o.customer_id === 'uid-jean').map((o) => o.status));
  for (const e of ['enAttente', 'enCours', 'soldee', 'livree', 'refusee', 'litige']) assert(etats.has(e), e);
});

Deno.test('les tontines sont cohérentes', () => {
  assertEquals(plan.tontine_settings.length, 2);
  for (const r of plan.tontine_settings) {
    const tours = plan.tontine_turns.filter((t) => t.group_id === r.group_id);
    assertEquals(tours.length, r.names_count);
    assertEquals(tours.filter((t) => t.status === 'enCours').length, 1);
    const noms = plan.tontine_names.filter((n) => n.group_id === r.group_id).map((n) => n.id);
    for (const t of tours) assert(noms.includes(t.name_id));
  }
  for (const c of plan.tontine_contributions) assert(Number(c.amount_paid) <= Number(c.amount_due));
  for (const d of plan.tontine_declarations) assert(plan.tontine_proofs.some((p) => p.id === d.proof_id));
  // Aucune ligne n'embarque de champ étranger à sa table.
  for (const m of plan.group_members) assertEquals('nomId' in m, false);
});

Deno.test("l'ordre d'insertion couvre toutes les tables", () => {
  for (const table of ORDRE_TABLES) assert(Array.isArray(plan[table]));
  assertEquals(ORDRE_TABLES.indexOf('groups'), 0);
});
