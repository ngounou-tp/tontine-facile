import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../core/documents/documents_pdf.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/services/statistiques_boutique.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/application/boutique_providers.dart';
import '../../application/marche_providers.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';
import '../widgets/marche_widgets.dart' show partagerDocument;

/// Tableau de bord de la boutique. Une question : « combien ai-je encaissé,
/// et combien m'attend encore ? » — le chiffre du mois en tête, puis
/// l'argent par état, l'évolution sur six mois et les produits qui vendent.
class StatistiquesBoutiquePage extends ConsumerWidget {
  const StatistiquesBoutiquePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final statsAsync = ref.watch(statistiquesBoutiqueProvider);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        // Barre latérale ou rail : la section y est déjà, pas de retour.
        automaticallyImplyLeading: !context.disposition.aNavigationLaterale,
        leading: context.disposition.aNavigationLaterale
            ? null
            : IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.boutiquePath),
        ),
        title: Text(l10n.shopStatsTitle),
        actions: [
          IconButton(
            tooltip: l10n.shopStatementButton,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _releveMensuel(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: statsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) =>
              ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(commandesBoutiqueProvider)),
          data: (stats) {
            var rang = 0;
            // Ordinateur : le chiffre du mois et la courbe à gauche, les
            // tuiles et le palmarès à droite. Téléphone : dans cet ordre.
            return ListeAdaptative(
              children: [
                DeuxColonnes(
                  principal: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(index: rang++, child: _ChiffreDuMois(stats: stats)),
                      const SizedBox(height: AppSpacing.lg),
                      FadeSlideIn(index: rang++, child: SectionHeader(title: l10n.shopStatsMonthly)),
                      FadeSlideIn(index: rang++, child: _GraphiqueMensuel(mois: stats.parMois)),
                    ],
                  ),
                  lateral: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(index: rang++, child: _Tuiles(stats: stats)),
                      if (stats.meilleursProduits.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        FadeSlideIn(index: rang++, child: SectionHeader(title: l10n.shopStatsTopProducts)),
                        FadeSlideIn(index: rang++, child: _MeilleursProduits(produits: stats.meilleursProduits)),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Relevé mensuel : choisir un des six derniers mois, puis partager le PDF
/// (paiements acquis ce mois-là, par mode, empreinte SHA-256 en pied).
Future<void> _releveMensuel(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final maintenant = DateTime.now();
  final moisPossibles = [for (var i = 0; i < 6; i++) DateTime(maintenant.year, maintenant.month - i)];
  final mois = await montrerFeuille<DateTime>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Flexible(child: Text(l10n.shopStatementPickMonth, style: AppTypography.sectionTitle)),
                const SizedBox(width: AppSpacing.xs),
                InfoBulle(l10n.shopStatementHelp),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final m in moisPossibles)
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(formatMois(m)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).pop(m),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    ),
  );
  if (mois == null || !context.mounted) return;
  final boutique = ref.read(currentBoutiqueProvider).value;
  final commandes = ref.read(commandesBoutiqueProvider).value ?? const [];
  await partagerDocument(
    context,
    () => DocumentsPdf.releveMensuel(nomBoutique: boutique?.nom ?? '', mois: mois, commandes: commandes),
    'releve-${mois.year}-${mois.month.toString().padLeft(2, '0')}.pdf',
  );
}

/// Le chiffre héros : encaissé ce mois, et l'écart avec le mois précédent.
class _ChiffreDuMois extends StatelessWidget {
  const _ChiffreDuMois({required this.stats});

  final StatistiquesBoutique stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ecart = stats.encaisseCeMois - stats.encaisseMoisPrecedent;
    final hausse = ecart >= 0;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.shopStatsThisMonth, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.xxs),
          Text(formatAmount(stats.encaisseCeMois), style: AppTypography.amountXl.copyWith(fontSize: 40)),
          if (stats.encaisseMoisPrecedent > 0 || stats.encaisseCeMois > 0) ...[
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                Icon(
                  hausse ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                  size: 18,
                  color: hausse ? AppColors.success : AppColors.danger,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    l10n.shopStatsVsLastMonth('${hausse ? '+' : '−'}${formatAmount(ecart.abs())}'),
                    style: AppTypography.secondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Tuiles extends StatelessWidget {
  const _Tuiles({required this.stats});

  final StatistiquesBoutique stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String pourcentage(double? valeur) => valeur == null ? '—' : '${(valeur * 100).round()} %';
    final tuiles = [
      _Tuile(icone: Icons.verified_user_outlined, label: l10n.shopStatsEscrow, valeur: formatAmount(stats.enSequestre)),
      _Tuile(icone: Icons.account_balance_wallet_outlined, label: l10n.shopStatsPaidOut, valeur: formatAmount(stats.verse)),
      _Tuile(icone: Icons.schedule_rounded, label: l10n.shopStatsOutstanding, valeur: formatAmount(stats.resteAEncaisser)),
      _Tuile(
        icone: Icons.fact_check_outlined,
        label: l10n.shopStatsToCheck,
        valeur: '${stats.aVerifier}',
        attention: stats.aVerifier > 0,
      ),
      _Tuile(
        icone: Icons.shopping_bag_outlined,
        label: l10n.shopStatsOrders,
        valeur: '${stats.commandesEnCours}',
        detail: l10n.shopStatsOrdersDetail(stats.demandesEnAttente, stats.commandesLivrees),
      ),
      _Tuile(
        icone: Icons.thumb_up_alt_outlined,
        label: l10n.shopStatsAcceptance,
        valeur: pourcentage(stats.tauxAcceptation),
        detail: l10n.shopStatsInAppShare(pourcentage(stats.partApplication)),
      ),
    ];
    return LayoutBuilder(
      builder: (context, contraintes) {
        final colonnes = contraintes.maxWidth >= 560 ? 3 : 2;
        final largeur = (contraintes.maxWidth - AppSpacing.sm * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final tuile in tuiles) SizedBox(width: largeur, child: tuile)],
        );
      },
    );
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile({required this.icone, required this.label, required this.valeur, this.detail, this.attention = false});

  final IconData icone;
  final String label;
  final String valeur;
  final String? detail;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: attention ? AppColors.warning.withValues(alpha: 0.6) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: attention ? AppColors.warningInk : AppColors.slate),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppTypography.micro, maxLines: 1, overflow: TextOverflow.ellipsis),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valeur, style: AppTypography.amount),
          ),
          if (detail != null) Text(detail!, style: AppTypography.micro, maxLines: 2),
        ],
      ),
    );
  }
}

/// Colonnes empilées par mois : dans l'application (indigo, en bas) et
/// hors application (ambre). Toucher un mois affiche ses chiffres ; le
/// tableau en dessous donne toutes les valeurs.
class _GraphiqueMensuel extends StatefulWidget {
  const _GraphiqueMensuel({required this.mois});

  final List<EncaissementMensuel> mois;

  @override
  State<_GraphiqueMensuel> createState() => _GraphiqueMensuelState();
}

class _GraphiqueMensuelState extends State<_GraphiqueMensuel> {
  late int _selection = widget.mois.length - 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mois = widget.mois;
    final choisi = mois[_selection.clamp(0, mois.length - 1)];
    final maximum = mois.fold(0, (m, e) => math.max(m, e.total));
    final echelle = _Echelle.pour(maximum);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Le mois choisi à gauche, la légende à droite ; sur un écran
          // étroit en texte agrandi, la légende passe dessous.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatMois(choisi.mois), style: AppTypography.micro),
                  Text(formatAmount(choisi.total), style: AppTypography.amount),
                ],
              ),
              const _Legende(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 180,
            child: LayoutBuilder(
              builder: (context, contraintes) {
                const gauche = 44.0;
                final largeurBande = (contraintes.maxWidth - gauche) / mois.length;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    final index = ((details.localPosition.dx - gauche) / largeurBande).floor();
                    if (index >= 0 && index < mois.length && index != _selection) {
                      HapticFeedback.selectionClick();
                      setState(() => _selection = index);
                    }
                  },
                  child: Semantics(
                    label: l10n.shopStatsChartLabel,
                    child: CustomPaint(
                      size: Size(contraintes.maxWidth, 180),
                      painter: _PeintreColonnes(
                        mois: mois,
                        echelle: echelle,
                        selection: _selection,
                        gauche: gauche,
                        styleAxe: AppTypography.micro.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                        textDirection: Directionality.of(context),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          _Tableau(mois: mois, selection: _selection),
        ],
      ),
    );
  }
}

class _Legende extends StatelessWidget {
  const _Legende();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget cle(Color couleur, String texte) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 4),
            Flexible(child: Text(texte, style: AppTypography.micro)),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        cle(AppColors.serieApplication, l10n.paymentModeApp),
        const SizedBox(height: 2),
        cle(AppColors.serieHorsApplication, l10n.paymentModeOffApp),
      ],
    );
  }
}

/// Graduations rondes de l'axe vertical (0, 50 000, 100 000…).
class _Echelle {
  const _Echelle(this.pas, this.graduations);

  final int pas;
  final int graduations;

  int get maximum => pas * graduations;

  static _Echelle pour(int maximum) {
    if (maximum <= 0) return const _Echelle(10000, 4);
    final brut = maximum / 4;
    final puissance = math.pow(10, (math.log(brut) / math.ln10).floor()).toInt();
    final pas = [1, 2, 2.5, 5, 10].map((f) => (f * puissance).round()).firstWhere((p) => p >= brut);
    return _Echelle(pas, (maximum / pas).ceil());
  }

  static String libelle(int valeur) {
    if (valeur >= 1000000) return '${_court(valeur / 1000000)}M';
    if (valeur >= 10000) return '${_court(valeur / 1000)}k';
    return formatNumber(valeur);
  }

  static String _court(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
}

class _PeintreColonnes extends CustomPainter {
  _PeintreColonnes({
    required this.mois,
    required this.echelle,
    required this.selection,
    required this.gauche,
    required this.styleAxe,
    required this.textDirection,
  });

  final List<EncaissementMensuel> mois;
  final _Echelle echelle;
  final int selection;
  final double gauche;
  final TextStyle styleAxe;
  final TextDirection textDirection;

  static const _basAxe = 20.0;
  static const _largeurMax = 24.0;
  static const _rayon = Radius.circular(4);
  static const _ecart = 2.0;

  TextPainter _texte(String texte) => TextPainter(
        text: TextSpan(text: texte, style: styleAxe),
        textDirection: textDirection,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final hauteurPlot = size.height - _basAxe;
    double y(int valeur) => hauteurPlot - hauteurPlot * valeur / echelle.maximum;

    // Grille : filets d'un pixel, discrets.
    final grille = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (var i = 0; i <= echelle.graduations; i++) {
      final valeur = echelle.pas * i;
      final ligne = y(valeur).roundToDouble() + 0.5;
      canvas.drawLine(Offset(gauche, ligne), Offset(size.width, ligne), grille);
      final etiquette = _texte(_Echelle.libelle(valeur));
      etiquette.paint(canvas, Offset(gauche - 8 - etiquette.width, ligne - etiquette.height / 2));
    }

    final bande = (size.width - gauche) / mois.length;
    final largeur = math.min(_largeurMax, bande * 0.5);
    for (final (i, m) in mois.indexed) {
      final centre = gauche + bande * (i + 0.5);
      final attenue = i != selection;

      if (i == selection) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(centre, hauteurPlot / 2), width: bande - 4, height: hauteurPlot),
            const Radius.circular(8),
          ),
          Paint()..color = AppColors.indigoSoft.withValues(alpha: 0.6),
        );
      }

      final gaucheBarre = centre - largeur / 2;
      final hautApp = y(m.dansApplication);
      final hautTotal = y(m.total);
      final peintureApp = Paint()..color = AppColors.serieApplication.withValues(alpha: attenue ? 0.55 : 1);
      final peintureHors = Paint()..color = AppColors.serieHorsApplication.withValues(alpha: attenue ? 0.55 : 1);

      if (m.dansApplication > 0) {
        // Segment du bas : carré à la base ; arrondi en haut seulement s'il
        // termine la colonne.
        final arrondi = m.horsApplication == 0 ? _rayon : Radius.zero;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(gaucheBarre, hautApp, gaucheBarre + largeur, hauteurPlot),
            topLeft: arrondi,
            topRight: arrondi,
          ),
          peintureApp,
        );
      }
      if (m.horsApplication > 0) {
        final base = m.dansApplication > 0 ? hautApp - _ecart : hauteurPlot;
        if (base - hautTotal > 0.5) {
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTRB(gaucheBarre, hautTotal, gaucheBarre + largeur, base),
              topLeft: _rayon,
              topRight: _rayon,
            ),
            peintureHors,
          );
        }
      }

      final etiquette = _texte(formatMoisCourt(m.mois));
      etiquette.paint(canvas, Offset(centre - etiquette.width / 2, size.height - etiquette.height));
    }
  }

  @override
  bool shouldRepaint(_PeintreColonnes ancien) =>
      ancien.mois != mois || ancien.selection != selection || ancien.echelle.maximum != echelle.maximum;
}

/// Les valeurs du graphique, mois par mois : lisibles sans la couleur.
class _Tableau extends StatelessWidget {
  const _Tableau({required this.mois, required this.selection});

  final List<EncaissementMensuel> mois;
  final int selection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chiffres = AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final entete = AppTypography.micro;
    TableRow ligne(List<String> cellules, TextStyle style, {bool marquee = false}) => TableRow(
          decoration: marquee ? const BoxDecoration(color: AppColors.indigoSoft) : null,
          children: [
            for (final (i, c) in cellules.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Text(c, style: style, textAlign: i == 0 ? TextAlign.start : TextAlign.end),
              ),
          ],
        );
    // Au téléphone, des en-têtes courts : « Dans l'application » se coupait
    // au milieu d'un mot dans une colonne de 70 px.
    final etroit = MediaQuery.sizeOf(context).width < 600;
    return Table(
      columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(), 2: FlexColumnWidth(), 3: FlexColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.bottom,
      children: [
        ligne([
          l10n.shopStatsMonth,
          etroit ? l10n.shopStatsColApp : l10n.paymentModeApp,
          etroit ? l10n.shopStatsColShop : l10n.paymentModeOffApp,
          l10n.shopStatsTotal,
        ], entete),
        for (final (i, m) in mois.indexed.toList().reversed)
          ligne(
            [formatMois(m.mois), formatNumber(m.dansApplication), formatNumber(m.horsApplication), formatNumber(m.total)],
            chiffres,
            marquee: i == selection,
          ),
      ],
    );
  }
}

class _MeilleursProduits extends StatelessWidget {
  const _MeilleursProduits({required this.produits});

  final List<VenteProduit> produits;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maximum = produits.fold(0, (m, p) => math.max(m, p.chiffre));
    return AppCard(
      child: Column(
        children: [
          for (final (i, produit) in produits.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(child: Text(produit.nom, style: AppTypography.body, maxLines: 1, overflow: TextOverflow.ellipsis)),
                Text(formatAmount(produit.chiffre), style: AppTypography.amountInline),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: maximum == 0 ? 0 : produit.chiffre / maximum,
                      minHeight: 8,
                      color: AppColors.serieApplication,
                      backgroundColor: AppColors.indigoSoft,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(l10n.shopStatsOrderCount(produit.commandes), style: AppTypography.micro),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
