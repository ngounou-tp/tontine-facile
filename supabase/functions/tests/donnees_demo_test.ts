import { assert, assertEquals } from 'jsr:@std/assert@1';

import { ORDRE_TABLES, PERSONNES_DEMO, planDemo } from '../_shared/donnees_demo.ts';

let compteur = 0;
const plan = planDemo({
  appelant: { id: 'moi', nom: 'Patricia Demo', telephone: '690000001' },
  comptes: Object.fromEntries(PERSONNES_DEMO.map((p) => [p.cle, `uid-${p.cle}`])),
  aujourdhui: new Date(Date.UTC(2026, 11, 4, 9)),
  uuid: () => `id-${++compteur}`,
});

const somme = (ordre: string, statuts: string[]) =>
  plan.shop_order_payments
    .filter((p) => p.order_id === ordre && statuts.includes(String(p.status)))
    .reduce((t, p) => t + Number(p.amount), 0);

Deno.test('une boutique par catégorie, plus celle du compte appelant', () => {
  const categories = new Set(plan.shop_profiles.map((p) => p.category));
  assertEquals(categories.size, 8);
  assertEquals(plan.shop_profiles.length, 9);
  const miennes = plan.group_members.filter((m) => m.user_id === 'moi');
  assertEquals(miennes.length, 3, 'sa boutique et ses deux tontines');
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

Deno.test("le compte appelant voit chaque état d'une commande", () => {
  const etats = new Set(plan.shop_orders.filter((o) => o.customer_id === 'moi').map((o) => o.status));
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
