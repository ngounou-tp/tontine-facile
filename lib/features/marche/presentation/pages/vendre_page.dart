import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/partage.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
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
  final _telephone = TextEditingController();
  final _message = TextEditingController();
  String? _produitId;
  String? _erreurNom;
  String? _erreurTelephone;
  String? _erreurProduit;

  @override
  void dispose() {
    _nom.dispose();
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

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.saleNew)),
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
                Text(l10n.saleCreateFootnote, style: AppTypography.micro, textAlign: TextAlign.center),
              ],
            );
          },
        ),
      ),
    );
  }
}
