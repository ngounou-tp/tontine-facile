import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show ChampRecherche, InfoBulle;
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/partage.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/selectable_tile.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/application/boutique_providers.dart';
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Vendre à crédit à un client venu en boutique, avec ou sans
/// l'application : la boutique choisit le produit, le client reçoit un lien
/// par WhatsApp pour accepter le plan, puis payer ses échéances.
class VendrePage extends ConsumerStatefulWidget {
  const VendrePage({super.key});

  @override
  ConsumerState<VendrePage> createState() => _VendrePageState();
}

class _VendrePageState extends ConsumerState<VendrePage> {
  final _nom = TextEditingController();
  final _defilementProduits = ScrollController();
  final _telephone = TextEditingController();
  final _message = TextEditingController();
  String? _produitId;
  String? _erreurNom;
  String? _erreurTelephone;
  String? _erreurProduit;
  var _recherche = '';

  @override
  void dispose() {
    _nom.dispose();
    _defilementProduits.dispose();
    _telephone.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _creer() async {
    final l10n = context.l10n;
    final telephone = NumeroCameroun.lire(_telephone.text);
    setState(() {
      _erreurProduit = _produitId == null ? l10n.saleProductRequired : null;
      _erreurNom = _nom.text.trim().length < 2 ? l10n.purchaseNameRequired : null;
      _erreurTelephone = telephone == null ? l10n.errorInvalidPhone : null;
    });
    if (_erreurProduit != null || _erreurNom != null || telephone == null) return;
    final message = _message.text.trim();
    final messager = ScaffoldMessenger.of(context);
    final id = await lancerActionValeur(
      context,
      ref,
      (depot) => depot.creerVente(
        produitId: _produitId!,
        nomClient: _nom.text,
        telephone: telephone,
        message: message.isEmpty ? null : message,
      ),
    );
    if (id == null || !mounted) return;
    HapticFeedback.mediumImpact();
    // Le lien part tout de suite : c'est ce que la boutique veut faire.
    final produit = ref.read(produitsBoutiqueProvider).value?.where((p) => p.id == _produitId).firstOrNull;
    final boutique = ref.read(currentBoutiqueProvider).value?.nom ?? '';
    final jeton = await lancerActionValeur(context, ref, (depot) => depot.lienPaiement(id));
    if (!mounted) return;
    context.replace(AppRouter.commandeBoutiquePath(id));
    if (jeton == null) return;
    final url = urlLienPaiement(jeton);
    final ouvert = await ouvrirWhatsApp(
      telephone: telephone.chiffres,
      message: l10n.saleLinkWhatsappText(boutique, produit?.nom ?? '', url),
    );
    if (!ouvert) {
      await Clipboard.setData(ClipboardData(text: url));
      messager.showSnackBar(SnackBar(content: Text(l10n.saleLinkCopied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final produitsAsync = ref.watch(produitsBoutiqueProvider);
    final categorie = ref.watch(currentBoutiqueProvider).value?.categorie;
    final occupe = ref.watch(actionMarcheProvider).isLoading;

    final bureau = context.styleAppli == StyleAppli.bureau;
    return Scaffold(
      backgroundColor: bureau ? Colors.transparent : null,
      appBar: bureau ? null : AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.saleNew)),
      body: SafeArea(
        child: produitsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur)),
          data: (tous) {
            final produits = tous.where((p) => p.actif).toList();
            if (produits.isEmpty) {
              return EmptyState(
                icon: Icons.inventory_2_outlined,
                title: l10n.shopProductsEmptyTitle,
                message: l10n.saleNoProduct,
                actionLabel: l10n.shopProductAdd,
                onAction: () => context.push(AppRouter.nouveauProduitPath),
              );
            }
            final choisi = produits.where((p) => p.id == _produitId).firstOrNull;
            if (context.styleAppli == StyleAppli.bureau) {
              return _bureau(context, l10n, produits, choisi, categorie, occupe);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
              children: [
                Row(
                  children: [
                    Expanded(child: SectionHeader(title: l10n.saleProduct)),
                    InfoBulle(l10n.saleIntro),
                  ],
                ),
                for (final produit in produits) ...[
                  SelectableTile(
                    selected: produit.id == _produitId,
                    onTap: () => setState(() {
                      _produitId = produit.id;
                      _erreurProduit = null;
                    }),
                    child: Row(
                      children: [
                        if (categorie != null) ...[
                          PhotoProduit(chemin: produit.cheminPhoto, graine: produit.nom, categorie: categorie, taille: 44),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(produit.nom, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(
                                '${formatAmount(produit.prix)} · ${produit.periodicite.plan(l10n, produit.echeances, formatAmount(produit.montantEcheance))}',
                                style: AppTypography.secondary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                if (_erreurProduit != null)
                  Text(_erreurProduit!, style: AppTypography.secondary.copyWith(color: AppColors.danger)),
                if (choisi != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(child: CarteConditions(conditions: choisi.conditions)),
                ],
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.saleCustomer),
                LabeledField(
                  label: l10n.purchaseFullName,
                  child: TextField(
                    controller: _nom,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(errorText: _erreurNom),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: l10n.purchasePhone,
                  help: l10n.salePhoneHelp,
                  child: NumeroField(controller: _telephone, errorText: _erreurTelephone),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: l10n.purchaseMessage,
                  child: TextField(controller: _message, maxLength: 280, maxLines: 3, minLines: 2),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.saleCreate,
                  icon: Icons.send_rounded,
                  busy: occupe,
                  onPressed: occupe ? null : _creer,
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(child: InfoBulle(l10n.saleCreateFootnote)),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Bureau : le choix du produit et le client à gauche, le récapitulatif
  /// (et l'envoi) à droite, toujours sous les yeux.
  Widget _bureau(BuildContext context, AppLocalizations l10n, List<Produit> produits, Produit? choisi, CategorieBoutique? categorie, bool occupe) {
    final q = _recherche.trim().toLowerCase();
    final visibles = produits.where((p) => q.isEmpty || p.nom.toLowerCase().contains(q)).toList();
    Widget carte({required Widget titre, required List<Widget> enfants}) => Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.md),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [titre, const SizedBox(height: AppSpacing.md), ...enfants]),
        );
    Widget etape(int n, String texte, {Widget? fin}) => Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
              child: Text('$n', style: AppTypography.label.copyWith(color: AppColors.surface, fontSize: 13)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(texte, style: AppTypography.sectionTitle)),
            ?fin,
          ],
        );
    Widget tuile(Produit produit) {
      final actif = produit.id == _produitId;
      return Material(
        color: actif ? AppColors.indigoSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          side: BorderSide(color: actif ? AppColors.indigo : AppColors.line, width: actif ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          onTap: () => setState(() {
            _produitId = produit.id;
            _erreurProduit = null;
          }),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                PhotoProduit(chemin: produit.cheminPhoto, graine: produit.nom, categorie: produit.categorie ?? categorie ?? CategorieBoutique.autre, taille: 40),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(produit.nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.label),
                      Text(formatAmount(produit.prix), maxLines: 1, style: AppTypography.secondary.copyWith(fontSize: 12.5)),
                    ],
                  ),
                ),
                Icon(actif ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: actif ? AppColors.indigo : AppColors.line),
              ],
            ),
          ),
        ),
      );
    }

    final recap = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.saleSummary.toUpperCase(), style: AppTypography.overline),
          const SizedBox(height: AppSpacing.sm),
          if (choisi == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(l10n.salePickProduct, style: AppTypography.secondary, textAlign: TextAlign.center),
            )
          else ...[
            Row(
              children: [
                PhotoProduit(chemin: choisi.cheminPhoto, graine: choisi.nom, categorie: choisi.categorie ?? categorie ?? CategorieBoutique.autre, taille: 52),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(choisi.nom, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(formatAmount(choisi.prix), style: AppTypography.amountXl.copyWith(fontSize: 28)),
            Text(
              choisi.periodicite.plan(l10n, choisi.echeances, formatAmount(choisi.montantEcheance)),
              style: AppTypography.secondary.copyWith(color: AppColors.indigo),
            ),
            const Divider(height: AppSpacing.xl),
            CarteConditions(conditions: choisi.conditions),
          ],
          if (_nom.text.trim().isNotEmpty || _telephone.text.trim().isNotEmpty) ...[
            const Divider(height: AppSpacing.xl),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 20, color: AppColors.slate),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    [_nom.text.trim(), _telephone.text.trim()].where((t) => t.isNotEmpty).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: AppButton(label: l10n.saleCreate, icon: Icons.send_rounded, busy: occupe, onPressed: occupe ? null : _creer),
              ),
              const SizedBox(width: AppSpacing.xs),
              InfoBulle(l10n.saleCreateFootnote),
            ],
          ),
        ],
      ),
    );

    return PageCarnet(
      titre: l10n.saleNew,
      retour: l10n.shopOrdersTitle,
      retourVers: AppRouter.commandesBoutiquePath,
      titreInfo: l10n.saleIntro,
      largeurMax: AppLayout.contentMax + 120,
      enfants: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  carte(
                    titre: etape(1, l10n.saleProduct, fin: ChampRecherche(indice: l10n.productsSearch, largeur: 260, onChanged: (v) => setState(() => _recherche = v))),
                    enfants: [
                      LayoutBuilder(builder: (context, contraintes) {
                        final colonnes = contraintes.maxWidth >= 640 ? 3 : 2;
                        // Quatre rangées au plus : l'étape « Client » reste
                        // à l'écran, le catalogue défile dans sa carte.
                        return ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 4 * 64 + 3 * AppSpacing.sm),
                          child: Scrollbar(
                            controller: _defilementProduits,
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              controller: _defilementProduits,
                              padding: const EdgeInsets.only(right: AppSpacing.sm),
                              child: Column(
                          children: [
                            for (var i = 0; i < visibles.length; i += colonnes) ...[
                              if (i > 0) const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  for (var j = 0; j < colonnes; j++) ...[
                                    if (j > 0) const SizedBox(width: AppSpacing.sm),
                                    Expanded(child: i + j < visibles.length ? tuile(visibles[i + j]) : const SizedBox.shrink()),
                                  ],
                                ],
                              ),
                            ],
                          ],
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_erreurProduit != null) FieldError(message: _erreurProduit),
                    ],
                  ),
                  carte(
                    titre: etape(2, l10n.saleCustomer),
                    enfants: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: LabeledField(
                              label: l10n.purchaseFullName,
                              child: TextField(
                                controller: _nom,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(errorText: _erreurNom),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: LabeledField(
                              label: l10n.purchasePhone,
                              help: l10n.salePhoneHelp,
                              child: NumeroField(controller: _telephone, errorText: _erreurTelephone),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      LabeledField(
                        label: l10n.purchaseMessage,
                        child: TextField(controller: _message, maxLength: 280, maxLines: 3, minLines: 2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(flex: 2, child: recap),
          ],
        ),
      ],
    );
  }
}
