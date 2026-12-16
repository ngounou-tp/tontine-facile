import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/carnet.dart' show ActionCarnet, PageCarnet, StyleAppli, StyleAppliContexte;
import '../../../../core/constants/app_constants.dart';
import '../../../../core/documents/documents_pdf.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/partage.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/rangee_cartes.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../cotisations/presentation/widgets/preuve_picker.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';

/// Largeur du contenu au bureau : celle de la fiche produit.
const _largeurBureau = AppLayout.contentMax + 120;

/// Une commande, côté boutique : la décision ou la vérification du moment
/// en tête, puis le client, le plan, les pénalités et l'historique des
/// paiements.
class CommandeBoutiquePage extends ConsumerWidget {
  const CommandeBoutiquePage({required this.commandeId, super.key});

  final String commandeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commandeAsync = ref.watch(commandeBoutiqueProvider(commandeId));
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    final bureau = context.styleAppli == StyleAppli.bureau;

    if (bureau) return _bureau(context, ref, commandeAsync, occupe);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.commandesBoutiquePath),
        ),
        title: Text(l10n.shopOrderTitle),
      ),
      body: SafeArea(
        child: commandeAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur)),
          data: (commande) {
            if (commande == null) return ErrorView(message: l10n.purchaseNotFound);
            final ouverte = _ouverte(commande);
            final message = commande.message == null
                ? null
                : AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.slate, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(commande.message!, style: AppTypography.body)),
                      ],
                    ),
                  );
            final client = AppCard(
              child: LigneContact(titre: l10n.shopOrderCustomer, nom: commande.nomClient, telephone: commande.telephoneClient),
            );
            final suivi = <Widget>[
              if (commande.plan.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.purchasePlanSection),
                AppCard(child: PlanPaiement(plan: commande.plan)),
              ],
              if (commande.penalites.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.feesSection),
                AppCard(child: _penalites(commande, occupe)),
              ],
              if (commande.paiements.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.purchasePaymentsSection(commande.paiements.length)),
                AppCard(child: _paiements(context, commande, occupe)),
              ],
              if (_avecConditions(commande)) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.planTermsTitle),
                AppCard(child: CarteConditions(conditions: commande.conditions, accepteesLe: commande.conditionsAccepteesLe)),
              ],
            ];
            final aideAnnulation = _aideAnnulation(l10n, commande);
            final annuler = Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.shopOrderCancel,
                    variant: AppButtonVariant.destructive,
                    onPressed: occupe ? null : () => _annuler(context, ref, commande),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                InfoBulle(aideAnnulation),
              ],
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
              children: [
                _Resume(commande: commande),
                const SizedBox(height: AppSpacing.md),
                _Decision(commande: commande, occupe: occupe),
                if (message != null) ...[const SizedBox(height: AppSpacing.md), message],
                const SizedBox(height: AppSpacing.md),
                client,
                ...suivi,
                if (ouverte) ...[const SizedBox(height: AppSpacing.lg), annuler],
              ],
            );
          },
        ),
      ),
    );
  }

  static String _aideAnnulation(AppLocalizations l10n, Commande commande) => commande.enSequestre > 0
      ? l10n.shopOrderCancelRefundHint(formatAmount(commande.enSequestre))
      : l10n.shopOrderCancelHint;

  static bool _ouverte(Commande commande) =>
      commande.statut == StatutCommande.enCours ||
      commande.statut == StatutCommande.soldee ||
      commande.statut == StatutCommande.litige;

  static bool _avecConditions(Commande commande) =>
      commande.conditionsAccepteesLe != null || commande.statut == StatutCommande.enAttente;

  static Widget _paiements(BuildContext context, Commande commande, bool occupe) => Column(
        children: [
          for (final (i, paiement) in commande.paiements.indexed) ...[
            if (i > 0) const Divider(height: 1),
            LignePaiement(
              paiement: paiement,
              onRecu: paiement.statut.acquis ? () => envoyerRecu(context, commande, paiement) : null,
              actions: paiement.statut == StatutPaiementCommande.enAttente ? ExamenPaiement(paiement: paiement, occupe: occupe) : null,
            ),
          ],
        ],
      );

  static Widget _penalites(Commande commande, bool occupe) => Column(
        children: [
          for (final (i, penalite) in commande.penalites.indexed) ...[
            if (i > 0) const Divider(height: 1),
            LignePenalite(
              penalite: penalite,
              actions: penalite.statut == StatutPenalite.contestee ? _DecisionPenalite(penalite: penalite, occupe: occupe) : null,
            ),
          ],
        ],
      );

  /// Bureau : comme la fiche produit, des rangées de cartes de même hauteur
  /// dont les titres s'alignent. En tête, le récapitulatif (avec le client)
  /// face à ce que la boutique doit faire maintenant ; puis le plan, les
  /// paiements, les conditions et les pénalités, deux par deux.
  Widget _bureau(BuildContext context, WidgetRef ref, AsyncValue<Commande?> commandeAsync, bool occupe) {
    final l10n = context.l10n;
    final commande = commandeAsync.value;
    if (commande == null) {
      return PageCarnet(
        titre: l10n.shopOrderTitle,
        retour: l10n.shopOrdersTitle,
        retourVers: AppRouter.commandesBoutiquePath,
        largeurMax: _largeurBureau,
        enfants: [
          commandeAsync.when(
            loading: () => const LoadingView(),
            error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur)),
            data: (_) => ErrorView(message: l10n.purchaseNotFound),
          ),
        ],
      );
    }
    Widget section(String titre, Widget contenu) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Text(titre, style: AppTypography.sectionTitle), const SizedBox(height: AppSpacing.md), contenu],
        );
    // Le client fait partie du récapitulatif : une carte à part resterait
    // presque vide face au plan.
    final recapitulatif = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Resume(commande: commande, encadre: false),
        const Divider(height: AppSpacing.xl),
        LigneContact(titre: l10n.shopOrderCustomer, nom: commande.nomClient, telephone: commande.telephoneClient),
        if (commande.message case final message?) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.slate, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(message, style: AppTypography.body)),
            ],
          ),
        ],
      ],
    );
    // Deux par deux : le plan face aux paiements, les conditions face aux
    // pénalités.
    final secondaires = <Widget>[
      if (commande.plan.isNotEmpty) section(l10n.purchasePlanSection, PlanPaiement(plan: commande.plan)),
      if (commande.paiements.isNotEmpty)
        section(l10n.purchasePaymentsSection(commande.paiements.length), _paiements(context, commande, occupe)),
      if (_avecConditions(commande))
        section(l10n.planTermsTitle, CarteConditions(conditions: commande.conditions, accepteesLe: commande.conditionsAccepteesLe)),
      if (commande.penalites.isNotEmpty) section(l10n.feesSection, _penalites(commande, occupe)),
    ];
    return PageCarnet(
      titre: commande.nomProduit,
      retour: l10n.shopOrdersTitle,
      retourVers: AppRouter.commandesBoutiquePath,
      largeurMax: _largeurBureau,
      actions: [
        if (_ouverte(commande))
          ActionCarnet(
            libelle: l10n.shopOrderCancel,
            icone: Icons.block_rounded,
            onTap: occupe ? null : () => _annuler(context, ref, commande),
          ),
      ],
      enfants: [
        RangeeCartes(
          cellules: [
            recapitulatif,
            _Decision(commande: commande, occupe: occupe, encadre: false),
          ],
          teintes: [null, _Decision.couleurDe(commande)],
        ),
        for (var i = 0; i < secondaires.length; i += 2)
          RangeeCartes(cellules: secondaires.sublist(i, (i + 2).clamp(0, secondaires.length))),
      ],
    );
  }

  Future<void> _annuler(BuildContext context, WidgetRef ref, Commande commande) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.shopOrderCancelTitle,
      message: _aideAnnulation(l10n, commande),
      indication: l10n.shopOrderCancelReasonHint,
      confirmer: l10n.shopOrderCancel,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.annulerCommande(commande.id, motif), succes: l10n.shopOrderCancelled);
  }
}

/// Reçu d'un paiement : message WhatsApp au client, ou PDF à partager.
Future<void> envoyerRecu(BuildContext context, Commande commande, PaiementCommande paiement) async {
  final l10n = context.l10n;
  final choix = await montrerFeuille<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.chat_outlined, color: AppColors.success),
            title: Text(l10n.receiptSendWhatsapp),
            subtitle: Text(commande.nomClient),
            onTap: () => Navigator.of(context).pop('whatsapp'),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.indigo),
            title: Text(l10n.docShare),
            onTap: () => Navigator.of(context).pop('pdf'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (choix) {
    case 'whatsapp':
      final ouvert = await ouvrirWhatsApp(
        telephone: commande.telephoneClient,
        message: l10n.receiptWhatsappText(
          '${paiement.numeroRecu ?? ''}',
          commande.nomBoutique,
          formatAmount(paiement.montant),
          formatDate(paiement.datePaiement),
          commande.nomProduit,
          formatAmount(commande.paye),
          formatAmount(commande.du),
        ),
      );
      if (!ouvert && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.whatsappUnavailable)));
      }
    case 'pdf':
      await partagerDocument(context, () => DocumentsPdf.recu(commande, paiement), 'recu-${paiement.numeroRecu}.pdf');
  }
}

/// Envoie le lien de paiement au client par WhatsApp (le lien est créé à la
/// première demande).
Future<void> envoyerLienPaiement(BuildContext context, WidgetRef ref, Commande commande) async {
  final l10n = context.l10n;
  final jeton = await lancerActionValeur(context, ref, (depot) => depot.lienPaiement(commande.id));
  if (jeton == null || !context.mounted) return;
  final url = urlLienPaiement(jeton);
  final ouvert = await ouvrirWhatsApp(
    telephone: commande.telephoneClient,
    message: commande.statut == StatutCommande.enAttente
        ? l10n.saleLinkWhatsappText(commande.nomBoutique, commande.nomProduit, url)
        : l10n.payLinkWhatsappText(commande.nomProduit, formatAmount(commande.reste), url),
  );
  if (!ouvert && context.mounted) {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.saleLinkCopied)));
    }
  }
}

class _Resume extends StatelessWidget {
  const _Resume({required this.commande, this.encadre = true});

  final Commande commande;

  /// Faux au bureau : la carte vient de la rangée, et le nom du produit est
  /// déjà le titre de la page.
  final bool encadre;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final acceptee = commande.statut != StatutCommande.enAttente && commande.statut != StatutCommande.refusee;
    final contenu = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(encadre ? commande.nomProduit : l10n.saleSummary, style: AppTypography.sectionTitle)),
              StatutCommandePill(statut: commande.statut),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(formatAmount(commande.total), style: AppTypography.amountXl),
          Text(
            commande.periodicite.plan(l10n, commande.echeances, formatAmount(commande.montantEcheance)),
            style: AppTypography.secondary.copyWith(color: AppColors.indigo),
          ),
          if (acceptee) ...[
            const SizedBox(height: AppSpacing.md),
            ProgressionAchat.de(commande),
            if (commande.enSequestre > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.shopOrderEscrowHeld(formatAmount(commande.enSequestre)), style: AppTypography.micro),
            ],
            if (commande.penalitesDues > 0)
              Text(l10n.purchaseFeesIncluded(formatAmount(commande.penalitesDues)), style: AppTypography.micro),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            commande.origine == OrigineCommande.boutique
                ? l10n.saleCreatedOn(formatDate(commande.creeLe))
                : l10n.purchaseRequestedOn(formatDate(commande.creeLe)),
            style: AppTypography.micro,
          ),
        ],
      );
    return encadre ? AppCard(child: contenu) : contenu;
  }
}

/// Ce que la boutique doit décider maintenant, selon l'état.
class _Decision extends ConsumerWidget {
  const _Decision({required this.commande, required this.occupe, this.encadre = true});

  final Commande commande;
  final bool occupe;

  /// Faux au bureau : la rangée porte déjà la carte, teintée de [couleurDe].
  final bool encadre;

  /// Couleur de sens de l'état : la même que celle de l'encadré.
  static Color couleurDe(Commande commande) => switch (commande.statut) {
        StatutCommande.enAttente => AppColors.warning,
        StatutCommande.soldee || StatutCommande.livree => AppColors.success,
        StatutCommande.litige => AppColors.danger,
        StatutCommande.enCours => commande.retard(DateTime.now()) > 0 ? AppColors.danger : AppColors.indigo,
        StatutCommande.refusee || StatutCommande.annulee => AppColors.slate,
      };

  Future<void> _accepter(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.shopOrderAcceptTitle,
      message: l10n.shopOrderAcceptMessage(
        commande.nomClient,
        commande.periodicite.plan(l10n, commande.echeances, formatAmount(commande.montantEcheance)),
      ),
      libelleConfirmation: l10n.shopOrderAccept,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.repondreDemande(commande.id, accepter: true),
      succes: l10n.shopOrderAccepted,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _refuser(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.shopOrderRejectTitle,
      indication: l10n.shopOrderRejectHint,
      confirmer: l10n.shopOrderReject,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerAction(
      context,
      ref,
      (depot) => depot.repondreDemande(commande.id, accepter: false, motif: motif),
      succes: l10n.shopOrderRejected,
    );
  }

  Future<void> _retirerVente(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.saleWithdrawTitle,
      message: l10n.saleWithdrawMessage(commande.nomClient),
      libelleConfirmation: l10n.saleWithdraw,
      destructif: true,
    );
    if (!ok || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.annulerVente(commande.id), succes: l10n.saleWithdrawn);
  }

  Future<void> _remettre(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final photo = await montrerFeuille<_PhotoRemise>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FeuilleRemise(nomClient: commande.nomClient),
    );
    if (photo == null || !context.mounted) return;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.signalerRemise(commande.id, photo: photo.octets),
      succes: l10n.shopOrderHandedOver,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _liberer(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.confirmerReception(commande.id),
      succes: l10n.shopOrderReleased,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _repondre(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final reponse = await demanderMotif(
      context,
      titre: l10n.disputeAnswerTitle,
      message: commande.motif,
      indication: l10n.disputeAnswerHint,
      confirmer: l10n.disputeAnswer,
    );
    if (reponse == null || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.repondreProbleme(commande.id, reponse), succes: l10n.disputeAnswered);
  }

  Future<void> _especes(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final saisie = await montrerFeuille<_SaisieEspeces>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FeuilleEspeces(commande: commande),
    );
    if (saisie == null || !context.mounted) return;
    final messager = ScaffoldMessenger.of(context);
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.enregistrerEspeces(commande.id, montant: saisie.montant, date: saisie.date, note: saisie.note),
    );
    if (!fait || !context.mounted) return;
    HapticFeedback.mediumImpact();
    messager.showSnackBar(
      SnackBar(
        content: Text(l10n.cashRecorded(formatAmount(saisie.montant))),
        action: SnackBarAction(
          label: l10n.receiptShare,
          onPressed: () {
            final apres = ref.read(commandeBoutiqueProvider(commande.id)).value;
            final recu = apres?.paiements
                .where((p) => p.mode == ModePaiement.especes && p.montant == saisie.montant)
                .firstOrNull;
            if (apres != null && recu != null && context.mounted) envoyerRecu(context, apres, recu);
          },
        ),
      ),
    );
  }

  Future<void> _reechelonner(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final proposition = await montrerFeuille<_Proposition>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FeuilleReechelonnement(commande: commande),
    );
    if (proposition == null || !context.mounted) return;
    await lancerAction(
      context,
      ref,
      (depot) => depot.proposerReechelonnement(
        commande.id,
        echeances: proposition.echeances,
        periodicite: proposition.periodicite,
        premiereEcheance: proposition.premiere,
        note: proposition.note,
      ),
      succes: l10n.rescheduleSent,
    );
  }

  Future<void> _constaterAbandon(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.shopAbandonTitle,
      message: texteRepartition(l10n, commande.repartitionAbandon, client: false),
      indication: l10n.shopAbandonHint,
      confirmer: l10n.shopAbandonConfirm,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerActionValeur(context, ref, (depot) => depot.abandonner(commande.id, motif), succes: l10n.shopAbandonDone);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    switch (commande.statut) {
      case StatutCommande.enAttente when commande.origine == OrigineCommande.boutique:
        return _Bloc(
          encadre: encadre,
          couleur: AppColors.warning,
          titre: l10n.saleWaitingTitle(commande.nomClient),
          texte: l10n.saleWaitingMessage,
          actions: [
            AppButton(
              label: l10n.saleSendLink,
              icon: Icons.chat_outlined,
              busy: occupe,
              onPressed: occupe ? null : () => envoyerLienPaiement(context, ref, commande),
            ),
            AppButton(
              label: l10n.saleWithdraw,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _retirerVente(context, ref),
            ),
          ],
        );
      case StatutCommande.enAttente:
        return _Bloc(
          encadre: encadre,
          couleur: AppColors.warning,
          titre: l10n.shopOrderNewTitle,
          texte: l10n.shopOrderNewMessage,
          actions: [
            AppButton(
              label: l10n.shopOrderAccept,
              icon: Icons.check_rounded,
              onPressed: occupe ? null : () => _accepter(context, ref),
            ),
            AppButton(
              label: l10n.shopOrderReject,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _refuser(context, ref),
            ),
          ],
        );
      case StatutCommande.soldee:
        final remise = commande.remiseSignaleeLe;
        if (remise == null) {
          return _Bloc(
          encadre: encadre,
            couleur: AppColors.success,
            titre: l10n.shopOrderPaidTitle,
            texte: l10n.shopOrderPaidMessage,
            actions: [
              AppButton(
                label: l10n.shopOrderHandover,
                icon: Icons.inventory_2_outlined,
                onPressed: occupe ? null : () => _remettre(context, ref),
              ),
            ],
          );
        }
        final liberable = commande.liberableParBoutique(DateTime.now());
        return _Bloc(
          encadre: encadre,
          couleur: AppColors.success,
          titre: l10n.shopOrderWaitingConfirmationTitle,
          texte: liberable
              ? l10n.shopOrderReleaseAllowed
              : l10n.shopOrderReleaseFrom(formatDate(remise.add(const Duration(days: 7)))),
          actions: [
            if (commande.cheminPhotoRemise case final photo?)
              AppButton(
                label: l10n.handoverViewPhoto,
                icon: Icons.photo_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: () => montrerPreuve(context, photo),
              ),
            if (liberable)
              AppButton(
                label: l10n.shopOrderRelease,
                icon: Icons.lock_open_rounded,
                busy: occupe,
                onPressed: occupe ? null : () => _liberer(context, ref),
              ),
          ],
        );
      case StatutCommande.litige:
        final reponse = commande.reponseProbleme;
        return _Bloc(
          encadre: encadre,
          couleur: AppColors.danger,
          titre: l10n.shopOrderDisputeTitle,
          texte: [
            if (commande.motif != null) commande.motif!,
            if (reponse != null) l10n.disputeYourAnswer(reponse) else l10n.shopOrderDisputeMessage,
          ].join('\n'),
          actions: [
            AppButton(
              label: reponse == null ? l10n.disputeAnswer : l10n.disputeAnswerAgain,
              icon: Icons.reply_rounded,
              variant: reponse == null ? AppButtonVariant.primary : AppButtonVariant.secondary,
              onPressed: occupe ? null : () => _repondre(context, ref),
            ),
          ],
        );
      case StatutCommande.enCours:
        final aujourdhui = DateTime.now();
        final retard = commande.retard(aujourdhui);
        final prochaine = commande.prochaineEcheance;
        final proposition = commande.reechelonnementPropose;
        return _Bloc(
          encadre: encadre,
          couleur: retard > 0 ? AppColors.danger : AppColors.indigo,
          titre: retard > 0
              ? l10n.shopOrderLate(formatAmount(retard))
              : prochaine == null
                  ? l10n.orderStatusActive
                  : l10n.shopOrderNextDue(
                      formatAmount(prochaine.reste),
                      formatEcheanceRelative(prochaine.date),
                    ),
          texte: [
            commande.aVerifier.isEmpty ? l10n.shopOrderActiveMessage : l10n.shopOrderCheckBelow,
            if (proposition != null)
              l10n.rescheduleWaiting(
                proposition.periodicite.plan(
                  l10n,
                  proposition.echeances,
                  formatAmount(montantEcheanceDe(commande.reste, proposition.echeances)),
                ),
              ),
          ].join('\n'),
          actions: [
            AppButton(
              label: l10n.cashRecord,
              icon: Icons.payments_outlined,
              onPressed: occupe || commande.payable == 0 ? null : () => _especes(context, ref),
            ),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.payLinkSend,
                    icon: Icons.chat_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: occupe ? null : () => envoyerLienPaiement(context, ref, commande),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton(
                    label: l10n.rescheduleButton,
                    icon: Icons.event_repeat_rounded,
                    variant: AppButtonVariant.secondary,
                    onPressed: occupe || commande.reste == 0 ? null : () => _reechelonner(context, ref),
                  ),
                ),
              ],
            ),
            if (commande.abandonParBoutiquePossible(aujourdhui))
              AppButton(
                label: l10n.shopAbandonButton(commande.echeancesEnRetard(aujourdhui)),
                icon: Icons.person_off_outlined,
                variant: AppButtonVariant.tertiary,
                onPressed: occupe ? null : () => _constaterAbandon(context, ref),
              ),
          ],
        );
      case StatutCommande.annulee when commande.abandonneePar != null:
        return _Bloc(
          encadre: encadre,
          couleur: AppColors.slate,
          titre: commande.abandonneePar == OrigineCommande.boutique ? l10n.shopAbandonedByShop : l10n.shopAbandonedByClient,
          texte: [
            if (commande.motif != null) commande.motif!,
            texteRepartition(
              l10n,
              RepartitionAbandon(
                retenue: commande.retenue,
                rembourse: commande.paiements.fold(0, (t, p) => t + p.montantRembourse),
                remboursementDu: commande.remboursementDu,
                avoir: commande.avoir,
              ),
              client: false,
              passe: true,
            ),
          ].where((t) => t.isNotEmpty).join('\n'),
        );
      case StatutCommande.refusee:
      case StatutCommande.annulee:
      case StatutCommande.livree:
        return _Bloc(
          encadre: encadre,
          couleur: commande.statut == StatutCommande.livree ? AppColors.success : AppColors.slate,
          titre: commande.statut.label(l10n),
          texte: commande.motif ??
              (commande.statut == StatutCommande.livree ? l10n.shopOrderDeliveredMessage : l10n.shopOrderClosedMessage),
        );
    }
  }
}

class _Bloc extends StatelessWidget {
  const _Bloc({required this.couleur, required this.titre, required this.texte, this.actions = const [], this.encadre = true});

  final Color couleur;
  final String titre;
  final String texte;
  final List<Widget> actions;
  final bool encadre;

  @override
  Widget build(BuildContext context) {
    if (!encadre) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(texte, style: AppTypography.secondary),
          for (final (i, action) in actions.indexed) ...[
            SizedBox(height: i == 0 ? AppSpacing.md : AppSpacing.sm),
            action,
          ],
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: couleur.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: AppTypography.bodyStrong),
          const SizedBox(height: 2),
          Text(texte, style: AppTypography.secondary),
          for (final action in actions) ...[
            const SizedBox(height: AppSpacing.sm),
            action,
          ],
        ],
      ),
    );
  }
}

class _DecisionPenalite extends ConsumerWidget {
  const _DecisionPenalite({required this.penalite, required this.occupe});

  final PenaliteCommande penalite;
  final bool occupe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: occupe
                ? null
                : () async {
                    final reponse = await demanderMotif(
                      context,
                      titre: l10n.feeKeepTitle,
                      indication: l10n.feeKeepHint,
                      confirmer: l10n.feeKeep,
                    );
                    if (reponse == null || !context.mounted) return;
                    await lancerAction(
                      context,
                      ref,
                      (depot) => depot.deciderPenalite(penalite.id, lever: false, reponse: reponse),
                      succes: l10n.feeKept,
                    );
                  },
            style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
            child: Text(l10n.feeKeep, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FilledButton(
            onPressed: occupe
                ? null
                : () => lancerAction(
                      context,
                      ref,
                      (depot) => depot.deciderPenalite(penalite.id, lever: true),
                      succes: l10n.feeWaived,
                    ),
            style: FilledButton.styleFrom(backgroundColor: AppColors.success, shape: const StadiumBorder()),
            child: Text(l10n.feeWaive, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ feuilles

/// Feuille du bas commune : titre, contenu, bouton, au-dessus du clavier.
class _Feuille extends StatelessWidget {
  const _Feuille({required this.titre, required this.children, required this.bouton, required this.onValider});

  final String titre;
  final List<Widget> children;
  final String bouton;
  final VoidCallback onValider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titre, style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.md),
              ...children,
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: bouton, onPressed: onValider),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaisieEspeces {
  const _SaisieEspeces(this.montant, this.date, this.note);

  final int montant;
  final DateTime date;
  final String? note;
}

class _FeuilleEspeces extends StatefulWidget {
  const _FeuilleEspeces({required this.commande});

  final Commande commande;

  @override
  State<_FeuilleEspeces> createState() => _FeuilleEspecesState();
}

class _FeuilleEspecesState extends State<_FeuilleEspeces> {
  late final _montant = TextEditingController(
    text: '${(widget.commande.prochaineEcheance?.reste ?? widget.commande.payable).clamp(1, widget.commande.payable)}',
  );
  final _note = TextEditingController();
  var _date = DateUtils.dateOnly(DateTime.now());
  String? _erreur;

  @override
  void dispose() {
    _montant.dispose();
    _note.dispose();
    super.dispose();
  }

  void _valider() {
    final l10n = context.l10n;
    final montant = int.tryParse(_montant.text);
    final max = widget.commande.payable;
    if (montant == null || montant <= 0 || montant > max) {
      setState(() => _erreur = l10n.purchaseAmountTooHigh(formatAmount(max)));
      return;
    }
    final note = _note.text.trim();
    Navigator.of(context).pop(_SaisieEspeces(montant, _date, note.isEmpty ? null : note));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Feuille(
      titre: l10n.cashRecordTitle(widget.commande.nomClient),
      bouton: l10n.cashRecord,
      onValider: _valider,
      children: [
        LabeledField(
          label: l10n.purchaseAmount,
          child: TextField(
            controller: _montant,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: AppTypography.amountXl.copyWith(fontSize: 28),
            decoration: InputDecoration(suffixText: AppConstants.currency, errorText: _erreur),
            onChanged: (_) => setState(() => _erreur = null),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _ChampDate(
          libelle: l10n.contribPaymentDate,
          date: _date,
          premiere: DateTime.now().subtract(const Duration(days: 30)),
          derniere: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
        const SizedBox(height: AppSpacing.md),
        LabeledField(
          label: l10n.cashNote,
          child: TextField(controller: _note, maxLength: 140, decoration: InputDecoration(hintText: l10n.cashNoteHint)),
        ),
        Text(l10n.cashReceiptHint, style: AppTypography.micro),
      ],
    );
  }
}

class _Proposition {
  const _Proposition(this.echeances, this.periodicite, this.premiere, this.note);

  final int echeances;
  final PeriodiciteAchat periodicite;
  final DateTime premiere;
  final String? note;
}

class _FeuilleReechelonnement extends StatefulWidget {
  const _FeuilleReechelonnement({required this.commande});

  final Commande commande;

  @override
  State<_FeuilleReechelonnement> createState() => _FeuilleReechelonnementState();
}

class _FeuilleReechelonnementState extends State<_FeuilleReechelonnement> {
  late var _echeances = widget.commande.plan.where((e) => !e.payee).length.clamp(1, 52);
  late var _periodicite = widget.commande.periodicite;
  var _premiere = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 7));
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  int get _reste => widget.commande.reste;

  bool get _valable => montantEcheanceDe(_reste, _echeances) >= echeanceMinimale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final montant = montantEcheanceDe(_reste, _echeances);
    return _Feuille(
      titre: l10n.rescheduleTitle,
      bouton: l10n.rescheduleSend,
      onValider: () {
        if (!_valable) return;
        final note = _note.text.trim();
        Navigator.of(context).pop(_Proposition(_echeances, _periodicite, _premiere, note.isEmpty ? null : note));
      },
      children: [
        Text(l10n.rescheduleIntro(formatAmount(_reste)), style: AppTypography.secondary),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<PeriodiciteAchat>(
          showSelectedIcon: false,
          segments: [for (final p in PeriodiciteAchat.values) ButtonSegment(value: p, label: Text(p.label(l10n)))],
          selected: {_periodicite},
          onSelectionChanged: (choix) => setState(() => _periodicite = choix.first),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: Text(l10n.shopProductInstallments, style: AppTypography.bodyStrong)),
            IconButton.outlined(
              tooltip: l10n.commonLess,
              onPressed: _echeances > 1 ? () => setState(() => _echeances--) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: 48,
              child: Text('$_echeances', textAlign: TextAlign.center, style: AppTypography.amount),
            ),
            IconButton.outlined(
              tooltip: l10n.commonMore,
              onPressed: _echeances < 52 ? () => setState(() => _echeances++) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _ChampDate(
          libelle: l10n.rescheduleFirstDate,
          date: _premiere,
          premiere: DateUtils.dateOnly(DateTime.now()),
          derniere: DateTime.now().add(const Duration(days: 120)),
          onChanged: (d) => setState(() => _premiere = d),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: _valable ? AppColors.indigoSoft : AppColors.danger.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          ),
          child: Text(
            _valable
                ? _periodicite.plan(l10n, _echeances, formatAmount(montant))
                : l10n.errorInvalidPlan,
            style: AppTypography.bodyStrong.copyWith(color: _valable ? AppColors.indigo : AppColors.danger),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LabeledField(
          label: l10n.rescheduleNote,
          child: TextField(controller: _note, maxLength: 280, maxLines: 2, decoration: InputDecoration(hintText: l10n.rescheduleNoteHint)),
        ),
        Text(l10n.rescheduleHint, style: AppTypography.micro),
      ],
    );
  }
}

class _PhotoRemise {
  const _PhotoRemise(this.octets);

  final Uint8List? octets;
}

class _FeuilleRemise extends StatefulWidget {
  const _FeuilleRemise({required this.nomClient});

  final String nomClient;

  @override
  State<_FeuilleRemise> createState() => _FeuilleRemiseState();
}

class _FeuilleRemiseState extends State<_FeuilleRemise> {
  Uint8List? _photo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Feuille(
      titre: l10n.shopOrderHandoverTitle,
      bouton: l10n.shopOrderHandover,
      onValider: () => Navigator.of(context).pop(_PhotoRemise(_photo)),
      children: [
        Text(l10n.shopOrderHandoverMessage(widget.nomClient), style: AppTypography.secondary),
        const SizedBox(height: AppSpacing.md),
        PreuvePicker(
          libelle: l10n.handoverPhoto,
          tailleMaxOctets: 300 * 1024,
          value: _photo,
          onChanged: (octets) => setState(() => _photo = octets),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.handoverPhotoHint, style: AppTypography.micro),
      ],
    );
  }
}

/// Date choisie dans le calendrier du système.
class _ChampDate extends StatelessWidget {
  const _ChampDate({
    required this.libelle,
    required this.date,
    required this.premiere,
    required this.derniere,
    required this.onChanged,
  });

  final String libelle;
  final DateTime date;
  final DateTime premiere;
  final DateTime derniere;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(libelle, style: AppTypography.bodyStrong),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          onTap: () async {
            final choisie = await showDatePicker(context: context, initialDate: date, firstDate: premiere, lastDate: derniere);
            if (choisie != null) onChanged(choisie);
          },
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.indigo),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(formatDate(date), style: AppTypography.body)),
                Text(formatEcheanceRelative(date), style: AppTypography.secondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
