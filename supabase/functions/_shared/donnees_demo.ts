// Données de démonstration (projet de développement seulement) : un monde
// complet, et un compte de démonstration par parcours à tester. Chaque
// compte se connecte avec MOT_DE_PASSE_DEMO :
//
// * Aïcha — présidente de la « Tontine des amies » : membres, échéancier,
//   déclaration à valider, cagnotte, réglages ;
// * Paul — trésorier de cette tontine (bureau), propriétaire du Njangi et de
//   deux boutiques ;
// * Fatou — simple membre : sa déclaration attend la validation, elle est
//   bénéficiaire du tour en cours du Njangi ;
// * Grace — commerçante : sa boutique multi-catégories, ses produits, des
//   demandes à traiter, un paiement à confirmer, six mois d'historique ;
// * Jean — client : une commande dans chaque état (demandée, en cours,
//   soldée, livrée, refusée, en litige) ;
// * Nadia — compte neuf, sans groupe : la page « Bienvenue », la création
//   d'une tontine ou d'une boutique, et une invitation (CODE_INVITATION_DEMO)
//   pour rejoindre la tontine des amies.
//
// Les autres personnes (commerçants, membres) n'ont pas de mot de passe
// connu : elles peuplent les groupes. Toutes ont une adresse
// `@demo.djanguibook.test` : c'est ce qui permet de tout retirer d'un coup.
//
// Fonction pure : elle décrit les lignes à insérer ; `seed-demo` les écrit.

export const DOMAINE_DEMO = 'demo.djanguibook.test';

/** Mot de passe des comptes de démonstration (projet dev, données fictives). */
export const MOT_DE_PASSE_DEMO = 'Demo-Djangui-2026';

/** Invitation en attente dans la tontine des amies, pour le compte neuf. */
export const CODE_INVITATION_DEMO = 'DEMO24';

export type PersonneDemo = {
  cle: string;
  email: string;
  nom: string;
  telephone: string;
  /** Compte de démonstration : on s'y connecte pour tester ce parcours. */
  parcours?: string;
};

export const PERSONNES_DEMO: PersonneDemo[] = [
  // Comptes de démonstration (connexion avec MOT_DE_PASSE_DEMO).
  { cle: 'aicha', email: `presidente@${DOMAINE_DEMO}`, nom: 'Aïcha Ndiaye', telephone: '690112233', parcours: 'presidente' },
  { cle: 'paul', email: `tresorier@${DOMAINE_DEMO}`, nom: 'Paul Essomba', telephone: '699112233', parcours: 'tresorier' },
  { cle: 'fatou', email: `membre@${DOMAINE_DEMO}`, nom: 'Fatou Diallo', telephone: '655001122', parcours: 'membre' },
  { cle: 'grace', email: `commercante@${DOMAINE_DEMO}`, nom: 'Grace Mbarga', telephone: '677001122', parcours: 'commercante' },
  { cle: 'jean', email: `client@${DOMAINE_DEMO}`, nom: 'Jean Fouda', telephone: '691002233', parcours: 'client' },
  { cle: 'nadia', email: `nouveau@${DOMAINE_DEMO}`, nom: 'Nadia Kotto', telephone: '656003344', parcours: 'nouveau' },
  // Figurants : ils peuplent les groupes, personne ne s'y connecte.
  { cle: 'mireille', email: `mireille@${DOMAINE_DEMO}`, nom: 'Mireille Ngo', telephone: '677123456' },
  { cle: 'awa', email: `awa@${DOMAINE_DEMO}`, nom: 'Awa Bello', telephone: '655443322' },
  { cle: 'serge', email: `serge@${DOMAINE_DEMO}`, nom: 'Serge Kamga', telephone: '691234567' },
  { cle: 'bruno', email: `bruno@${DOMAINE_DEMO}`, nom: 'Bruno Ekotto', telephone: '699000111' },
  { cle: 'chantal', email: `chantal@${DOMAINE_DEMO}`, nom: 'Chantal Mvondo', telephone: '677889900' },
  { cle: 'rose', email: `rose@${DOMAINE_DEMO}`, nom: 'Rose Fotso', telephone: '656778899' },
  { cle: 'ibrahim', email: `ibrahim@${DOMAINE_DEMO}`, nom: 'Ibrahim Moussa', telephone: '694556677' },
];

/**
 * « Continuer avec Google » simulé (projet de dev) : le sélecteur de comptes
 * de l'app propose ces identités, la fonction `seed-demo` ouvre la session
 * sans passer par Google. Une identité neuve (premier passage par Google :
 * le compte est créé à la volée, recréé à chaque réinitialisation) et une
 * déjà connue (même adresse qu'un compte existant : on retrouve ce compte).
 * Liste fermée : la fonction refuse toute autre adresse.
 */
export type CompteGoogleDemo = { cle: string; email: string; nom: string; neuf: boolean };

export const COMPTES_GOOGLE_DEMO: CompteGoogleDemo[] = [
  { cle: 'kevin', email: `google.kevin@${DOMAINE_DEMO}`, nom: 'Kevin Tchoupo', neuf: true },
  { cle: 'aicha', email: `presidente@${DOMAINE_DEMO}`, nom: 'Aïcha Ndiaye', neuf: false },
];

type Ligne = Record<string, unknown>;

export type PlanDemo = {
  groups: Ligne[];
  group_members: Ligne[];
  group_invitations: Ligne[];
  shop_profiles: Ligne[];
  shop_payout_accounts: Ligne[];
  shop_products: Ligne[];
  shop_orders: Ligne[];
  shop_order_payments: Ligne[];
  tontine_settings: Ligne[];
  tontine_names: Ligne[];
  tontine_name_shares: Ligne[];
  tontine_turns: Ligne[];
  tontine_proofs: Ligne[];
  tontine_contributions: Ligne[];
  tontine_declarations: Ligne[];
  /** Fichiers de preuve à déposer : `[bucket, chemin]`. */
  fichiers: Array<[string, string]>;
};

export type ContexteDemo = {
  /** Identifiant du compte de chaque personne, par `cle`. */
  comptes: Record<string, string>;
  aujourdhui: Date;
  /** Générateur d'identifiants (remplaçable en test). */
  uuid?: () => string;
};

const jour = 24 * 60 * 60 * 1000;

function iso(date: Date): string {
  return date.toISOString();
}

function dateSeule(date: Date): string {
  return date.toISOString().slice(0, 10);
}

function decaler(date: Date, jours: number): Date {
  return new Date(date.getTime() + jours * jour);
}

function moisPlus(date: Date, mois: number, jourDuMois?: number): Date {
  const d = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + mois, 1, 10));
  const dernier = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 0)).getUTCDate();
  d.setUTCDate(Math.min(jourDuMois ?? date.getUTCDate(), dernier));
  return d;
}

type Produit = {
  nom: string; description: string; prix: number; echeances: number; periodicite: 'hebdomadaire' | 'mensuelle'; actif?: boolean;
  /** Catégorie du produit, si la boutique en a plusieurs. */
  categorie?: string;
  surCommande?: boolean;
  garantieMois?: number;
  livraison?: string;
};

const BOUTIQUES: Array<{
  cle: string;
  proprietaire: string;
  nom: string;
  categorie: string;
  /** Autres catégories vendues. */
  autres?: string[];
  ville: string;
  quartier?: string;
  description: string;
  operateur: 'mtn' | 'orange';
  produits: Produit[];
}> = [
  {
    cle: 'electro', proprietaire: 'mireille', nom: 'Électro Mireille', categorie: 'electromenager', ville: 'Douala', quartier: 'Akwa',
    description: 'Réfrigérateurs, congélateurs et climatiseurs garantis 12 mois, livrés à domicile.', operateur: 'mtn',
    produits: [
      { nom: 'Réfrigérateur 250 L', description: 'Classe A+, deux portes.', prix: 180000, echeances: 6, periodicite: 'mensuelle', garantieMois: 12, livraison: 'Douala, sous 48 h' },
      { nom: 'Climatiseur split 1,5 CV', description: 'Installation comprise à Douala.', prix: 265000, echeances: 8, periodicite: 'mensuelle', garantieMois: 24, surCommande: true, livraison: 'Douala, sous 7 jours' },
      { nom: 'Mixeur multifonction', description: '600 W, bol en verre 1,5 L.', prix: 32000, echeances: 4, periodicite: 'hebdomadaire' },
    ],
  },
  {
    cle: 'maison', proprietaire: 'mireille', nom: 'Maison Confort', categorie: 'maison', ville: 'Douala',
    description: 'Literie, salons et rangements pour toute la maison.', operateur: 'mtn',
    produits: [
      { nom: 'Matelas orthopédique 2 places', description: '160 × 200, mousse haute densité.', prix: 75000, echeances: 3, periodicite: 'mensuelle' },
      { nom: 'Salon 5 places', description: 'Tissu lavable, livraison offerte.', prix: 320000, echeances: 10, periodicite: 'mensuelle' },
      { nom: 'Armoire 3 portes', description: 'Bois massif, montage compris.', prix: 145000, echeances: 6, periodicite: 'mensuelle' },
    ],
  },
  {
    cle: 'phone', proprietaire: 'paul', nom: 'Phone City', categorie: 'telephonie', autres: ['electromenager'], ville: 'Yaoundé', quartier: 'Mokolo',
    description: 'Smartphones neufs et accessoires, échange possible.', operateur: 'orange',
    produits: [
      { nom: 'Smartphone 128 Go', description: 'Double SIM, 6,6 pouces, chargeur rapide.', prix: 85000, echeances: 4, periodicite: 'hebdomadaire', garantieMois: 6 },
      { nom: 'Téléviseur LED 43 pouces', description: 'Full HD, deux ports HDMI.', prix: 165000, echeances: 6, periodicite: 'mensuelle', categorie: 'electromenager', garantieMois: 12, livraison: 'Yaoundé, sous 72 h' },
      { nom: 'Tablette 10 pouces', description: '64 Go, idéale pour les études.', prix: 120000, echeances: 6, periodicite: 'mensuelle' },
      { nom: 'Écouteurs sans fil', description: 'Autonomie 24 h avec le boîtier.', prix: 18000, echeances: 2, periodicite: 'hebdomadaire' },
    ],
  },
  {
    cle: 'bati', proprietaire: 'paul', nom: 'Bâti Plus', categorie: 'materiaux', ville: 'Yaoundé',
    description: 'Ciment, fer et tôles pour vos chantiers, livrés sur site.', operateur: 'orange',
    produits: [
      { nom: 'Ciment — 50 sacs', description: 'CPJ 42,5, livraison sur chantier.', prix: 260000, echeances: 5, periodicite: 'mensuelle' },
      { nom: 'Tôles bac alu — lot de 20', description: 'Épaisseur 4/10.', prix: 190000, echeances: 4, periodicite: 'mensuelle' },
    ],
  },
  {
    cle: 'couture', proprietaire: 'awa', nom: 'Awa Couture', categorie: 'mode_beaute', ville: 'Garoua', quartier: 'Roumdé Adjia',
    description: 'Tenues sur mesure, pagnes et coiffure pour vos cérémonies.', operateur: 'mtn',
    produits: [
      { nom: 'Tenue de mariage sur mesure', description: 'Deux essayages compris.', prix: 60000, echeances: 3, periodicite: 'hebdomadaire', surCommande: true },
      { nom: 'Pagne wax — 6 yards', description: 'Coton imprimé, plusieurs motifs.', prix: 15000, echeances: 2, periodicite: 'hebdomadaire' },
      { nom: 'Kit beauté', description: 'Soins visage et cheveux, marques locales.', prix: 22000, echeances: 2, periodicite: 'hebdomadaire' },
    ],
  },
  {
    cle: 'grenier', proprietaire: 'awa', nom: "Le Grenier d'Awa", categorie: 'alimentation', ville: 'Garoua',
    description: 'Vivres en gros pour la famille : riz, huile, sucre.', operateur: 'mtn',
    produits: [
      { nom: 'Sac de riz 25 kg', description: 'Riz parfumé long grain.', prix: 18000, echeances: 2, periodicite: 'hebdomadaire' },
      { nom: 'Huile de palme — 20 L', description: 'Production locale.', prix: 24000, echeances: 2, periodicite: 'hebdomadaire' },
      { nom: 'Panier de fête', description: 'Riz, huile, sucre, lait, pour 10 personnes.', prix: 55000, echeances: 4, periodicite: 'hebdomadaire' },
    ],
  },
  {
    cle: 'services', proprietaire: 'serge', nom: 'Kamga Services', categorie: 'services', ville: 'Bafoussam',
    description: 'Formations et installations solaires à la carte.', operateur: 'orange',
    produits: [
      { nom: 'Kit solaire 200 W', description: 'Panneau, batterie, 4 ampoules, installation.', prix: 150000, echeances: 6, periodicite: 'mensuelle' },
      { nom: "Formation bureautique — 1 mois", description: 'Word, Excel et Internet, 3 séances par semaine.', prix: 40000, echeances: 2, periodicite: 'mensuelle' },
    ],
  },
  {
    cle: 'bazar', proprietaire: 'serge', nom: 'Bazar Kamga', categorie: 'autre', autres: ['electromenager', 'maison'], ville: 'Bafoussam',
    description: 'Un peu de tout : motos, vélos, cuisinières.', operateur: 'orange',
    produits: [
      { nom: 'Moto 125 cm³', description: 'Neuve, carte grise comprise.', prix: 650000, echeances: 12, periodicite: 'mensuelle', garantieMois: 12, surCommande: true },
      { nom: 'Cuisinière 4 feux', description: 'Gaz, avec four.', prix: 95000, echeances: 5, periodicite: 'mensuelle', categorie: 'electromenager', garantieMois: 6 },
      { nom: 'Matelas 1 place', description: '90 × 190, mousse ferme.', prix: 38000, echeances: 3, periodicite: 'hebdomadaire', categorie: 'maison' },
    ],
  },
];

/** La boutique de Grace (compte commerçante) : électroménager et téléphonie. */
const PRODUITS_GRACE: Produit[] = [
  { nom: 'Smartphone 64 Go', description: 'Double SIM, écran 6,5 pouces.', prix: 95000, echeances: 4, periodicite: 'mensuelle', categorie: 'telephonie', garantieMois: 6 },
  { nom: 'Téléviseur 32 pouces', description: 'HD, port USB, support mural offert.', prix: 110000, echeances: 5, periodicite: 'mensuelle', garantieMois: 12, livraison: 'Douala, sous 48 h' },
  { nom: 'Congélateur 200 L', description: 'Coffre, faible consommation.', prix: 240000, echeances: 8, periodicite: 'mensuelle', garantieMois: 24, surCommande: true, livraison: 'Douala et Kribi, sous 5 jours' },
  { nom: 'Ventilateur sur pied', description: '3 vitesses, télécommande.', prix: 25000, echeances: 2, periodicite: 'hebdomadaire' },
  { nom: 'Fer à repasser', description: 'Vapeur, semelle céramique.', prix: 15000, echeances: 2, periodicite: 'hebdomadaire', garantieMois: 0 },
  { nom: 'Radio solaire', description: 'Ancien modèle, plus en vente.', prix: 12000, echeances: 2, periodicite: 'hebdomadaire', actif: false },
];

export function planDemo(ctx: ContexteDemo): PlanDemo {
  const uuid = ctx.uuid ?? (() => crypto.randomUUID());
  const auj = ctx.aujourdhui;
  const personne = (cle: string) => PERSONNES_DEMO.find((p) => p.cle === cle)!;
  const compte = (cle: string) => ctx.comptes[cle];

  const plan: PlanDemo = {
    groups: [], group_members: [], group_invitations: [], shop_profiles: [], shop_payout_accounts: [], shop_products: [],
    shop_orders: [], shop_order_payments: [], tontine_settings: [], tontine_names: [], tontine_name_shares: [],
    tontine_turns: [], tontine_proofs: [], tontine_contributions: [], tontine_declarations: [], fichiers: [],
  };

  // ------------------------------------------------------------- boutiques
  const produits = new Map<string, Ligne>();
  const boutiques = new Map<string, { id: string; nom: string; telephone: string }>();

  function ouvrirBoutique(
    cle: string, nom: string, categories: string[], ville: string, quartier: string | null, description: string,
    gerants: Array<{ userId: string; nom: string; roles: string[] }>, versement: { operateur: string; telephone: string; titulaire: string },
    liste: Produit[], creePar: string,
  ) {
    const id = uuid();
    boutiques.set(cle, { id, nom, telephone: versement.telephone });
    plan.groups.push({ id, kind: 'commerce', name: nom, created_by: creePar, created_at: iso(decaler(auj, -200)) });
    for (const g of gerants) {
      plan.group_members.push({ id: uuid(), group_id: id, user_id: g.userId, full_name: g.nom, roles: g.roles, joined_at: iso(decaler(auj, -200)) });
    }
    plan.shop_profiles.push({
      group_id: id, category: categories[0], categories, town: ville, neighborhood: quartier, description,
      contact_phone: versement.telephone, listed: true,
    });
    plan.shop_payout_accounts.push({ group_id: id, operator: versement.operateur, phone: versement.telephone, holder_name: versement.titulaire, updated_by: creePar });
    for (const p of liste) {
      const ligne = {
        id: uuid(), group_id: id, name: p.nom, description: p.description, price: p.prix,
        installments: p.echeances, periodicity: p.periodicite, active: p.actif ?? true,
        category: p.categorie ?? null, availability: p.surCommande ? 'sur_commande' : 'en_stock',
        warranty_months: p.garantieMois ?? null, delivery: p.livraison ?? null,
        // Conditions du plan (lot 2) : pénalité modeste, politique par défaut.
        late_fee: 500, grace_days: 3, cancellation_policy: 'remboursementMoinsFrais', cancellation_fee_percent: 10,
      };
      plan.shop_products.push(ligne);
      produits.set(`${cle}:${p.nom}`, ligne);
    }
  }

  for (const b of BOUTIQUES) {
    const p = personne(b.proprietaire);
    ouvrirBoutique(
      b.cle, b.nom, [b.categorie, ...(b.autres ?? [])], b.ville, b.quartier ?? null, b.description,
      [{ userId: compte(p.cle), nom: p.nom, roles: ['owner', 'treasurer'] }],
      { operateur: b.operateur, telephone: p.telephone, titulaire: p.nom },
      b.produits, compte(p.cle),
    );
  }
  // La boutique de Grace (compte commerçante) ; Ibrahim en est le trésorier.
  const grace = personne('grace');
  ouvrirBoutique(
    'grace', 'Grace Électro (démo)', ['electromenager', 'telephonie'], 'Douala', 'Bonamoussadi, carrefour Kotto',
    'Électronique et petit électroménager payables en plusieurs fois.',
    [
      { userId: compte('grace'), nom: grace.nom, roles: ['owner', 'treasurer'] },
      { userId: compte('ibrahim'), nom: personne('ibrahim').nom, roles: ['treasurer'] },
    ],
    { operateur: 'mtn', telephone: grace.telephone, titulaire: grace.nom },
    PRODUITS_GRACE, compte('grace'),
  );

  // ------------------------------------------------------------- commandes
  type Paiement = { montant: number; jours: number; mode: 'app' | 'cash'; statut: string; motif?: string };

  function commande(o: {
    boutique: string; produit: string; client: { id: string; nom: string; telephone: string };
    statut: string; demandeIlYa: number; accordIlYa?: number; motif?: string; message?: string;
    paiements?: Paiement[]; remiseIlYa?: number; clotureIlYa?: number;
  }) {
    const b = boutiques.get(o.boutique)!;
    const p = produits.get(`${o.boutique}:${o.produit}`)!;
    const id = uuid();
    const accord = o.accordIlYa == null ? null : decaler(auj, -o.accordIlYa);
    const paiements = o.paiements ?? [];
    const solde = ['soldee', 'livree'].includes(o.statut);
    const dernier = paiements.length ? Math.min(...paiements.map((x) => x.jours)) : 0;
    plan.shop_orders.push({
      id, group_id: b.id, product_id: p.id, customer_id: o.client.id, customer_name: o.client.nom,
      customer_phone: o.client.telephone, shop_name: b.nom, shop_phone: b.telephone, product_name: p.name,
      total_amount: p.price, installments: p.installments, periodicity: p.periodicity,
      late_fee: p.late_fee, grace_days: p.grace_days, cancellation_policy: p.cancellation_policy,
      cancellation_fee_percent: p.cancellation_fee_percent, origin: 'client',
      // Conditions acceptées avec la demande, comme dans l'application.
      terms_accepted_at: iso(decaler(auj, -o.demandeIlYa)),
      message: o.message ?? null, status: o.statut, reason: o.motif ?? null,
      first_due_date: accord && !['refusee', 'annulee'].includes(o.statut) ? dateSeule(accord) : null,
      handed_over_at: o.remiseIlYa == null ? null : iso(decaler(auj, -o.remiseIlYa)),
      created_at: iso(decaler(auj, -o.demandeIlYa)),
      decided_at: accord ? iso(accord) : null,
      paid_at: solde ? iso(decaler(auj, -dernier)) : null,
      closed_at: o.clotureIlYa == null ? null : iso(decaler(auj, -o.clotureIlYa)),
      updated_at: iso(auj),
    });
    for (const x of paiements) {
      const quand = decaler(auj, -x.jours);
      const base: Ligne = {
        id: uuid(), order_id: id, group_id: b.id, amount: x.montant, status: x.statut,
        payment_date: dateSeule(quand), created_by: o.client.id, created_at: iso(quand),
        decided_at: x.statut === 'enAttente' || x.mode === 'app' ? null : iso(decaler(quand, 1)),
        dispute_reason: x.motif ?? null,
      };
      if (x.mode === 'app') {
        plan.shop_order_payments.push({
          ...base, method: 'application', operator: 'mtn', payer_phone: o.client.telephone,
          provider_reference: `SIM-ENC-${String(base.id).slice(0, 8).toUpperCase()}`,
          payout_reference: x.statut === 'verse' ? `SIM-VER-${id.slice(0, 8).toUpperCase()}` : null,
          idempotency_key: uuid(),
        });
      } else {
        const chemin = `${id}/${base.id}.jpg`;
        plan.fichiers.push(['order-proofs', chemin]);
        plan.shop_order_payments.push({ ...base, method: 'horsApplication', proof_path: chemin });
      }
    }
  }

  const client = (cle: string) => ({ id: compte(cle), nom: personne(cle).nom, telephone: personne(cle).telephone });
  const jean = client('jean');

  // Jean (compte client), client des autres boutiques : un état par commande.
  commande({
    boutique: 'electro', produit: 'Réfrigérateur 250 L', client: jean, statut: 'enCours', demandeIlYa: 75, accordIlYa: 72,
    message: 'Livraison possible à Bonamoussadi ?',
    paiements: [
      { montant: 30000, jours: 70, mode: 'app', statut: 'sequestre' },
      { montant: 30000, jours: 40, mode: 'cash', statut: 'confirme' },
      { montant: 30000, jours: 2, mode: 'cash', statut: 'enAttente' },
    ],
  });
  commande({
    boutique: 'phone', produit: 'Smartphone 128 Go', client: jean, statut: 'soldee', demandeIlYa: 35, accordIlYa: 33, remiseIlYa: 1,
    paiements: [0, 1, 2, 3].map((i) => ({ montant: 21250, jours: 31 - i * 7, mode: 'app' as const, statut: 'sequestre' })),
  });
  commande({ boutique: 'couture', produit: 'Tenue de mariage sur mesure', client: jean, statut: 'enAttente', demandeIlYa: 1, message: 'Pour le 20, taille M.' });
  commande({
    boutique: 'maison', produit: 'Matelas orthopédique 2 places', client: jean, statut: 'livree', demandeIlYa: 120, accordIlYa: 118, remiseIlYa: 25, clotureIlYa: 24,
    paiements: [
      { montant: 25000, jours: 115, mode: 'app', statut: 'verse' },
      { montant: 25000, jours: 85, mode: 'app', statut: 'verse' },
      { montant: 25000, jours: 55, mode: 'cash', statut: 'confirme' },
    ],
  });
  commande({ boutique: 'bati', produit: 'Ciment — 50 sacs', client: jean, statut: 'refusee', demandeIlYa: 12, accordIlYa: 11, clotureIlYa: 11, motif: 'Stock épuisé jusqu’au mois prochain.' });
  commande({
    boutique: 'grenier', produit: 'Sac de riz 25 kg', client: jean, statut: 'litige', demandeIlYa: 20, accordIlYa: 19,
    motif: 'Sac reçu entamé, 3 kg manquants.',
    paiements: [{ montant: 9000, jours: 18, mode: 'app', statut: 'sequestre' }, { montant: 9000, jours: 11, mode: 'app', statut: 'sequestre' }],
  });

  // Grace (compte commerçante) : ce qu'elle a à traiter, et six mois
  // d'historique pour ses statistiques.
  commande({ boutique: 'grace', produit: 'Smartphone 64 Go', client: client('bruno'), statut: 'enAttente', demandeIlYa: 0, message: 'Je peux passer le chercher samedi.' });
  commande({ boutique: 'grace', produit: 'Téléviseur 32 pouces', client: client('chantal'), statut: 'enAttente', demandeIlYa: 2 });
  commande({
    boutique: 'grace', produit: 'Congélateur 200 L', client: client('rose'), statut: 'enCours', demandeIlYa: 50, accordIlYa: 48,
    paiements: [
      { montant: 30000, jours: 47, mode: 'app', statut: 'sequestre' },
      { montant: 30000, jours: 17, mode: 'app', statut: 'sequestre' },
      { montant: 30000, jours: 1, mode: 'cash', statut: 'enAttente' },
    ],
  });
  commande({
    boutique: 'grace', produit: 'Ventilateur sur pied', client: client('bruno'), statut: 'soldee', demandeIlYa: 16, accordIlYa: 15,
    paiements: [{ montant: 12500, jours: 14, mode: 'app', statut: 'sequestre' }, { montant: 12500, jours: 6, mode: 'app', statut: 'sequestre' }],
  });
  const historique: Array<[string, string, number, Array<[number, 'app' | 'cash']>]> = [
    ['Fer à repasser', 'chantal', 170, [[168, 'cash'], [160, 'app']]],
    ['Smartphone 64 Go', 'rose', 150, [[148, 'app'], [118, 'app'], [88, 'cash'], [60, 'app']]],
    ['Ventilateur sur pied', 'chantal', 70, [[68, 'app'], [61, 'app']]],
    ['Téléviseur 32 pouces', 'bruno', 160, [[158, 'app'], [128, 'cash'], [98, 'app'], [68, 'app'], [38, 'app']]],
    ['Fer à repasser', 'rose', 25, [[23, 'app'], [16, 'cash']]],
  ];
  for (const [nomProduit, cle, il, versements] of historique) {
    const p = produits.get(`grace:${nomProduit}`)!;
    const part = Math.round(Number(p.price) / versements.length);
    commande({
      boutique: 'grace', produit: nomProduit, client: client(cle), statut: 'livree', demandeIlYa: il, accordIlYa: il - 1,
      remiseIlYa: versements[versements.length - 1][0] - 1, clotureIlYa: versements[versements.length - 1][0] - 2,
      paiements: versements.map(([jours, mode], i) => ({
        montant: i === versements.length - 1 ? Number(p.price) - part * (versements.length - 1) : part,
        jours, mode, statut: mode === 'app' ? 'verse' : 'confirme',
      })),
    });
  }
  commande({ boutique: 'grace', produit: 'Téléviseur 32 pouces', client: client('rose'), statut: 'refusee', demandeIlYa: 40, accordIlYa: 39, clotureIlYa: 39, motif: 'Plafond de crédit atteint pour ce client.' });

  // --------------------------------------------------------------- tontines
  function tontine(o: {
    nom: string; montant: number; periodicite: Ligne; premiere: Date; pas: (i: number) => Date;
    membres: Array<{ userId: string | null; nom: string; roles: string[]; telephone?: string }>;
    creePar: string; tourEnCours: number; payesEnCours: number[]; declaration?: number;
  }): string {
    const id = uuid();
    plan.groups.push({ id, kind: 'tontine', name: o.nom, created_by: o.creePar, created_at: iso(decaler(o.premiere, -15)) });
    const fiches = o.membres.map((m) => {
      const fiche = { id: uuid(), group_id: id, user_id: m.userId, full_name: m.nom, roles: m.roles, whatsapp: m.telephone ?? null, joined_at: iso(decaler(o.premiere, -14)) };
      plan.group_members.push(fiche);
      return fiche;
    });
    plan.tontine_settings.push({
      group_id: id, amount_per_name: o.montant, names_count: fiches.length, first_due_date: dateSeule(o.premiere),
      periodicity: o.periodicite, penalty_rule: 'forfaitaire', penalty_value: 1000, grace_days: 3, shares_mode: 'FIXED_AMOUNT', status: 'active',
    });
    const admin = o.membres.find((m) => m.roles.includes('owner'))!.userId;
    // Un nom par membre, dans l'ordre des fiches.
    const noms = fiches.map((fiche, i) => {
      const nomId = uuid();
      plan.tontine_names.push({ id: nomId, group_id: id, position: i + 1, label: fiche.full_name });
      plan.tontine_name_shares.push({ name_id: nomId, member_id: fiche.id, group_id: id, fraction: 1 });
      return nomId;
    });
    const pot = o.montant * fiches.length;
    fiches.forEach((_, i) => {
      const position = i + 1;
      const tourId = uuid();
      const statut = position < o.tourEnCours ? 'remis' : position === o.tourEnCours ? 'enCours' : 'aVenir';
      const date = o.pas(i);
      plan.tontine_turns.push({
        id: tourId, group_id: id, name_id: noms[i], position, planned_date: dateSeule(date),
        status: statut, amount_paid_out: statut === 'remis' ? pot : null,
      });
      if (statut === 'aVenir') return;
      fiches.forEach((payeur, j) => {
        const paye = statut === 'remis' || o.payesEnCours.includes(j);
        if (paye) {
          const quand = decaler(date, j % 3 === 0 ? 2 : -1);
          plan.tontine_contributions.push({
            id: uuid(), group_id: id, turn_id: tourId, name_id: noms[j], member_id: payeur.id,
            amount_due: o.montant, amount_paid: o.montant, payment_date: dateSeule(quand < auj ? quand : auj),
            origin: 'administratrice', status: 'validee', author_id: admin, penalty: 0,
          });
        } else if (statut === 'enCours' && j === o.declaration && payeur.user_id) {
          const preuveId = uuid();
          const chemin = `${id}/${preuveId}.jpg`;
          plan.fichiers.push(['proofs', chemin]);
          plan.tontine_proofs.push({ id: preuveId, group_id: id, storage_path: chemin, size_bytes: 8782, created_by: payeur.user_id });
          plan.tontine_declarations.push({
            id: uuid(), group_id: id, turn_id: tourId, name_id: noms[j], member_id: payeur.id,
            amount_declared: o.montant, payment_date: dateSeule(decaler(auj, -1)), proof_id: preuveId,
            status: 'enAttente', created_by: payeur.user_id,
          });
        }
      });
    });
    return id;
  }

  // Tontine mensuelle présidée par Aïcha, Paul trésorier : 3 tours remis,
  // le 4ᵉ en cours (la déclaration de Fatou à valider), 3 à venir.
  const debutMensuel = moisPlus(auj, -3, 5);
  const membre = (cle: string, roles: string[]) => ({ userId: compte(cle), nom: personne(cle).nom, roles, telephone: personne(cle).telephone });
  const amies = tontine({
    nom: 'Tontine des amies (démo)', montant: 25000, periodicite: { type: 'chaqueMoisJourFixe', jour: 5 },
    premiere: debutMensuel, pas: (i) => moisPlus(debutMensuel, i, 5),
    membres: [
      membre('aicha', ['owner']),
      membre('paul', ['treasurer']),
      membre('fatou', ['member']),
      ...['chantal', 'rose', 'awa', 'bruno'].map((c) => membre(c, ['member'])),
    ],
    creePar: compte('aicha'), tourEnCours: 4, payesEnCours: [0, 1, 3, 4], declaration: 2,
  });

  // Nadia (compte neuf) est invitée : elle rejoint avec CODE_INVITATION_DEMO.
  const ficheNadia = uuid();
  plan.group_members.push({
    id: ficheNadia, group_id: amies, user_id: null, full_name: personne('nadia').nom,
    email: personne('nadia').email, whatsapp: personne('nadia').telephone, roles: ['member'],
    invitation_code: CODE_INVITATION_DEMO, joined_at: null,
  });
  plan.group_invitations.push({ code: CODE_INVITATION_DEMO, group_id: amies, member_id: ficheNadia, created_by: compte('aicha') });

  // Njangi hebdomadaire de Paul : Fatou y est membre, et bénéficiaire du
  // tour en cours (3ᵉ) ; elle n'a pas encore cotisé.
  const lundi = (() => {
    const d = decaler(auj, -14);
    const ecart = (d.getUTCDay() + 6) % 7; // 0 = lundi
    return decaler(d, -ecart);
  })();
  tontine({
    nom: 'Njangi du quartier (démo)', montant: 10000, periodicite: { type: 'chaqueSemaine', jourDeLaSemaine: 1 },
    premiere: lundi, pas: (i) => decaler(lundi, 7 * i),
    membres: [
      { userId: compte('paul'), nom: personne('paul').nom, roles: ['owner', 'treasurer'] },
      { userId: compte('serge'), nom: personne('serge').nom, roles: ['member'] },
      { userId: compte('fatou'), nom: personne('fatou').nom, roles: ['member'] },
      { userId: compte('mireille'), nom: personne('mireille').nom, roles: ['member'] },
      { userId: null, nom: 'Mama Ngono', roles: ['member'], telephone: '699887766' },
    ],
    creePar: compte('paul'), tourEnCours: 3, payesEnCours: [0, 1, 3],
  });

  return plan;
}

/** Ordre d'insertion (clés étrangères) — l'inverse sert à la purge. */
export const ORDRE_TABLES: Array<keyof Omit<PlanDemo, 'fichiers'>> = [
  'groups',
  'group_members',
  'group_invitations',
  'shop_profiles',
  'shop_payout_accounts',
  'shop_products',
  'shop_orders',
  'shop_order_payments',
  'tontine_settings',
  'tontine_names',
  'tontine_name_shares',
  'tontine_turns',
  'tontine_proofs',
  'tontine_contributions',
  'tontine_declarations',
];
