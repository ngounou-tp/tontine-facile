import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/locale_controller.dart';
import '../../../../app/router.dart';
import '../../../legal/presentation/pages/page_legale.dart' show LiensLegaux;
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/brand_backdrop.dart';
import '../../../../shared/widgets/tontine_logo.dart';
import '../../../../shared/widgets/fond_orbites.dart';
import '../../../onboarding/presentation/pages/onboarding_page.dart'
    show IllustrationCollecte, IllustrationDeclaration;

/// Page d'accueil publique de la version web : ce qu'est l'app, pour qui
/// (tontines, boutiques), comment l'argent est protégé, puis l'inscription.
///
/// Remplace sur le web la découverte en trois écrans du premier lancement
/// sur téléphone : un visiteur arrive d'un lien ou d'une recherche, il lit
/// une page, il ne fait pas glisser un carrousel.
///
/// Composition : une scène sombre encadrée (la nuit de la marque) avec les
/// vrais composants de l'app en cascade, puis des sections claires en
/// zigzag, et un bandeau final qui fait écho à la scène. Le menu est une
/// île de verre détachée du bord, qui passe au blanc quand on quitte la
/// scène. Chaque section apparaît en fondu au défilement, une seule fois.
class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  /// Clés des sections (tests, ancres du menu).
  static const cleTontines = ValueKey('landing-tontines');
  static const cleBoutiques = ValueKey('landing-boutiques');
  static const cleSecurite = ValueKey('landing-securite');

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  final _defilement = ScrollController();
  final _horsScene = ValueNotifier(false);
  final _ancreTontines = GlobalKey();
  final _ancreBoutiques = GlobalKey();
  final _ancreSecurite = GlobalKey();

  @override
  void initState() {
    super.initState();
    _defilement.addListener(_suivreDefilement);
  }

  void _suivreDefilement() {
    final hauteurScene = MediaQuery.sizeOf(context).height * 0.6;
    _horsScene.value = _defilement.offset > hauteurScene;
  }

  @override
  void dispose() {
    _defilement.dispose();
    _horsScene.dispose();
    super.dispose();
  }

  void _allerA(GlobalKey ancre) {
    final cible = ancre.currentContext;
    if (cible == null) return;
    Scrollable.ensureVisible(
      cible,
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 520),
      curve: AppMotion.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final disposition = context.disposition;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: Stack(
          children: [
            const Positioned.fill(child: FondOrbites.clair()),
            SelectionArea(
              child: CustomScrollView(
                controller: _defilement,
                slivers: [
                  // Scène et bande de confiance dans le même bloc : la bande, peinte
                  // après, passe par-dessus le bord de la scène (d'un bloc à
                  // l'autre, le défilement peint le premier au-dessus).
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_Scene(disposition: disposition), _BandeConfiance(disposition: disposition)],
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _SectionTontines(key: _ancreTontines, disposition: disposition),
                  ),
                  SliverToBoxAdapter(
                    child: _SectionBoutiques(key: _ancreBoutiques, disposition: disposition),
                  ),
                  SliverToBoxAdapter(child: _SectionEtapes(disposition: disposition)),
                  SliverToBoxAdapter(
                    child: _SectionSecurite(key: _ancreSecurite, disposition: disposition),
                  ),
                  SliverToBoxAdapter(child: _BandeauFinal(disposition: disposition)),
                  SliverToBoxAdapter(child: _Pied(disposition: disposition)),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _horsScene,
                  builder: (context, horsScene, _) => _IleNavigation(
                    clair: horsScene,
                    disposition: disposition,
                    onTontines: () => _allerA(_ancreTontines),
                    onBoutiques: () => _allerA(_ancreBoutiques),
                    onSecurite: () => _allerA(_ancreSecurite),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ mesures

/// Marge et largeur communes à toutes les sections.
class _Cadre extends StatelessWidget {
  const _Cadre({required this.disposition, required this.child, this.haut = 0, this.bas = 0});

  final Disposition disposition;
  final Widget child;
  final double haut;
  final double bas;

  @override
  Widget build(BuildContext context) {
    final marge = disposition.estCompacte ? AppSpacing.md + AppSpacing.xxs : AppSpacing.xl;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppLayout.contentMax + 2 * marge),
        child: Padding(padding: EdgeInsets.fromLTRB(marge, haut, marge, bas), child: child),
      ),
    );
  }
}

/// Espacement vertical des sections : la page respire sur grand écran.
double _respiration(Disposition d) => switch (d) {
      Disposition.compacte => AppSpacing.xxl + AppSpacing.md,
      Disposition.moyenne => AppSpacing.xxl * 2,
      _ => AppSpacing.xxl * 2 + AppSpacing.lg,
    };

/// Taille du grand titre selon la largeur.
double _tailleAffiche(Disposition d) => switch (d) {
      Disposition.compacte => 32,
      Disposition.moyenne => 40,
      _ => 52,
    };

TextStyle _titreSection(Disposition d) => AppTypography.pageTitle.copyWith(
      fontSize: d.estCompacte ? 30 : 42,
      height: 1.12,
      letterSpacing: d.estCompacte ? -0.9 : -1.4,
    );

// -------------------------------------------------------------- navigation

/// Menu flottant : une île détachée du bord. Sur la scène sombre, verre
/// teinté ; une fois la scène quittée, verre blanc avec une ombre douce.
class _IleNavigation extends ConsumerWidget {
  const _IleNavigation({
    required this.clair,
    required this.disposition,
    required this.onTontines,
    required this.onBoutiques,
    required this.onSecurite,
  });

  final bool clair;
  final Disposition disposition;
  final VoidCallback onTontines;
  final VoidCallback onBoutiques;
  final VoidCallback onSecurite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final encre = clair ? AppColors.ink : AppColors.surface;
    final compacte = disposition.estCompacte;
    // Les ancres ne tiennent qu'à partir de l'ordinateur ; en dessous, la
    // page se lit d'un trait et le menu garde l'essentiel.
    final ancres = disposition.aPlusieursColonnes;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compacte ? AppSpacing.sm : AppSpacing.lg,
        compacte ? AppSpacing.sm : AppSpacing.md,
        compacte ? AppSpacing.sm : AppSpacing.lg,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: AnimatedContainer(
                duration: AppMotion.medium,
                curve: AppMotion.easeOut,
                height: 60,
                padding: const EdgeInsets.only(left: AppSpacing.xs, right: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: clair ? AppColors.surface.withValues(alpha: 0.86) : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: clair ? AppColors.line : Colors.white.withValues(alpha: 0.14)),
                  boxShadow: clair ? AppShadows.navigation : null,
                ),
                child: Row(
                  children: [
                    // Toute la place libre va à la marque : elle ne se coupe que
                    // si le menu ne laisse vraiment rien (un Spacer à côté lui en
                    // prenait la moitié, « Djangu… » sur téléphone).
                    Expanded(child: Align(alignment: Alignment.centerLeft, child: _Marque(encre: encre))),
                    if (ancres) ...[
                      _LienMenu(libelle: l10n.landingNavTontines, encre: encre, onTap: onTontines),
                      _LienMenu(libelle: l10n.landingNavShops, encre: encre, onTap: onBoutiques),
                      _LienMenu(libelle: l10n.landingNavSecurity, encre: encre, onTap: onSecurite),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    _LienMenu(
                      libelle: l10n.landingSignIn,
                      encre: encre,
                      gras: true,
                      onTap: () => context.go(AppRouter.connexionPath),
                    ),
                    if (!compacte) ...[
                      const SizedBox(width: AppSpacing.xxs),
                      _BoutonIle(
                        libelle: l10n.landingCreateAccount,
                        compact: true,
                        onPressed: () => context.go(AppRouter.inscriptionPath),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Marque extends StatelessWidget {
  const _Marque({required this.encre});

  final Color encre;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const TontineLogo(size: 40, backgroundColor: Colors.transparent),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.medium,
            style: AppTypography.bodyStrong.copyWith(color: encre, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3),
            child: const Text(AppConstants.appName, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

class _LienMenu extends StatelessWidget {
  const _LienMenu({required this.libelle, required this.encre, required this.onTap, this.gras = false});

  final String libelle;
  final Color encre;
  final VoidCallback onTap;
  final bool gras;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: encre,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        minimumSize: const Size(0, 44),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label.copyWith(fontWeight: gras ? FontWeight.w700 : FontWeight.w600),
      ),
      child: Text(libelle, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// Bouton principal de la page : une pilule safran, la flèche logée dans
/// sa propre pastille au bout du bouton. Au survol, la pastille avance d'un
/// cran ; à l'appui, le bouton se tasse.
class _BoutonIle extends StatefulWidget {
  const _BoutonIle({required this.libelle, required this.onPressed, this.compact = false});

  final String libelle;
  final VoidCallback onPressed;
  final bool compact;

  @override
  State<_BoutonIle> createState() => _BoutonIleState();
}

class _BoutonIleState extends State<_BoutonIle> {
  var _survol = false;
  var _appui = false;

  @override
  Widget build(BuildContext context) {
    final reduire = MediaQuery.disableAnimationsOf(context);
    final hauteur = widget.compact ? 44.0 : 56.0;
    final pastille = hauteur - 12;
    return Semantics(
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _survol = true),
        onExit: (_) => setState(() => _survol = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _appui = true),
          onTapUp: (_) => setState(() => _appui = false),
          onTapCancel: () => setState(() => _appui = false),
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onPressed();
          },
          child: AnimatedScale(
            scale: _appui && !reduire ? AppMotion.pressedScale : 1,
            duration: AppMotion.press,
            curve: AppMotion.easeOut,
            child: Container(
              height: hauteur,
              padding: EdgeInsets.only(left: widget.compact ? AppSpacing.md : AppSpacing.lg, right: 6),
              decoration: BoxDecoration(
                gradient: AppGradients.accent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: _survol ? 0.45 : 0.28),
                    blurRadius: _survol ? 28 : 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      widget.libelle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.ink, fontSize: widget.compact ? 14 : 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  SizedBox(width: widget.compact ? AppSpacing.xs : AppSpacing.sm),
                  AnimatedSlide(
                    offset: _survol && !reduire ? const Offset(0.08, -0.04) : Offset.zero,
                    duration: AppMotion.fast,
                    curve: AppMotion.easeOut,
                    child: Container(
                      width: pastille,
                      height: pastille,
                      decoration: BoxDecoration(color: AppColors.ink.withValues(alpha: 0.10), shape: BoxShape.circle),
                      child: Icon(Icons.arrow_outward_rounded, size: widget.compact ? 18 : 20, color: AppColors.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton secondaire sur fond sombre : verre, filet blanc.
class _BoutonVerreTexte extends StatelessWidget {
  const _BoutonVerreTexte({required this.libelle, required this.icone, required this.onPressed});

  final String libelle;
  final IconData icone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icone, size: 20),
      label: Text(libelle, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.surface,
        backgroundColor: Colors.white.withValues(alpha: 0.06),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label.copyWith(fontSize: 16),
      ),
    );
  }
}

// ------------------------------------------------------------------- scène

class _Scene extends StatelessWidget {
  const _Scene({required this.disposition});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final compacte = disposition.estCompacte;
    final large = disposition.aPlusieursColonnes;
    final hauteurEcran = MediaQuery.sizeOf(context).height;
    final cadre = compacte ? 0.0 : AppSpacing.sm;
    final rayon = compacte
        ? const BorderRadius.vertical(bottom: Radius.circular(AppSpacing.sheetRadius))
        : BorderRadius.circular(AppSpacing.sheetRadius + AppSpacing.xs);

    final texte = Column(
      crossAxisAlignment: large ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        _Revele(
          child: GlassSurface(
            radius: 999,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(gradient: AppGradients.accent, shape: BoxShape.circle),
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    l10n.landingEyebrow,
                    style: AppTypography.micro.copyWith(color: AppColors.surface, letterSpacing: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Revele(
          retard: 1,
          // Une mesure de titre, pas toute la colonne : des lignes de longueur
          // égale, sans mot orphelin.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Semantics(
              header: true,
              child: Text(
                l10n.landingHeroTitle,
                textAlign: large ? TextAlign.start : TextAlign.center,
                style: AppTypography.pageTitle.copyWith(
                  color: AppColors.surface,
                  fontSize: _tailleAffiche(disposition),
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -_tailleAffiche(disposition) * 0.03,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Revele(
          retard: 2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Text(
              l10n.landingHeroText,
              textAlign: large ? TextAlign.start : TextAlign.center,
              style: AppTypography.onBrand.copyWith(fontSize: compacte ? 16 : 18, height: 1.55),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _Revele(
          retard: 3,
          child: Wrap(
            alignment: large ? WrapAlignment.start : WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _BoutonIle(libelle: l10n.landingCreateAccount, onPressed: () => context.go(AppRouter.inscriptionPath)),
              _BoutonVerreTexte(
                libelle: l10n.landingHaveCode,
                icone: Icons.qr_code_2_rounded,
                onPressed: () => context.go(AppRouter.rejoindrePath),
              ),
            ],
          ),
        ),
      ],
    );

    // Les vrais composants de l'app, en cascade : une collecte en cours et,
    // devant, une déclaration qui se fait valider.
    final composition = const _Revele(retard: 2, child: _SceneRecit());

    return Padding(
      padding: EdgeInsets.fromLTRB(cadre, cadre, cadre, 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: large ? (hauteurEcran - 2 * cadre).clamp(640.0, 980.0) : 0),
        // Les orbites partent du cercle de la marque, derrière les cartes
        // (grand écran) ou en haut à droite (téléphone, sous le menu).
        child: FondOrbites.sombre(
          borderRadius: rayon,
          centre: large ? const Alignment(0.55, -0.05) : const Alignment(0.95, -0.72),
          child: Stack(
            // Le contenu au milieu de la scène : pas de vide en bas sur un
            // grand écran.
            alignment: Alignment.center,
            children: [
              _Cadre(
                disposition: disposition,
                haut: compacte ? 112 : 148,
                // De la place pour la bande de confiance qui chevauche le bas.
                bas: (compacte ? AppSpacing.xxl : AppSpacing.xxl + AppSpacing.lg) + _chevauchement,
                child: large
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 11, child: texte),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(
                            flex: 10,
                            child: FittedBox(fit: BoxFit.scaleDown, child: composition),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          texte,
                          const SizedBox(height: AppSpacing.xxl),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: FittedBox(fit: BoxFit.scaleDown, child: composition),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La bande de confiance chevauche le bas de la scène de tant de pixels :
/// une carte posée à cheval sur la nuit et le papier, qui donne sa
/// profondeur à la page.
const _chevauchement = AppSpacing.xl + AppSpacing.md;

/// Trois garanties, juste sous la scène : ce qu'un trésorier veut savoir
/// avant tout le reste. Une carte blanche qui flotte au bord de la scène ;
/// trois colonnes séparées d'un filet sur grand écran, empilées au téléphone.
class _BandeConfiance extends StatelessWidget {
  const _BandeConfiance({required this.disposition});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final elements = [
      (Icons.phone_iphone_rounded, l10n.landingTrustMomo),
      (Icons.lock_clock_outlined, l10n.landingTrustEscrow),
      (Icons.receipt_long_outlined, l10n.landingTrustReceipt),
    ];
    Widget element((IconData, String) e) => Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(AppSpacing.sm)),
              child: Icon(e.$1, size: 20, color: AppColors.indigo),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(e.$2, style: AppTypography.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600, height: 1.35)),
            ),
          ],
        );
    final ligne = disposition.aPlusieursColonnes;
    final contenu = ligne
        ? IntrinsicHeight(
            child: Row(
              children: [
                for (var i = 0; i < elements.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: VerticalDivider(width: 1, color: AppColors.line),
                    ),
                  Expanded(child: element(elements[i])),
                ],
              ],
            ),
          )
        : Column(
            children: [
              for (var i = 0; i < elements.length; i++) ...[
                if (i > 0) const Divider(height: AppSpacing.lg, color: AppColors.line),
                element(elements[i]),
              ],
            ],
          );
    return Transform.translate(
      offset: const Offset(0, -_chevauchement),
      child: _Cadre(
        disposition: disposition,
        child: _Revele(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: disposition.estCompacte ? 0 : AppSpacing.xl),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: disposition.estCompacte ? AppSpacing.md : AppSpacing.lg,
                vertical: AppSpacing.md + AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius + AppSpacing.xxs),
                border: Border.all(color: AppColors.line.withValues(alpha: 0.7)),
                boxShadow: AppShadows.hover,
              ),
              child: contenu,
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- sections

/// Repère au-dessus d'un titre de section : le petit cercle de la marque et
/// son libellé. Le point safran — le tour — avance d'un cran à chaque
/// section : la page se lit comme une tontine qui tourne, du premier tour
/// (les tontines) au dernier (la sécurité). Les tours passés restent indigo.
class _Surtitre extends StatefulWidget {
  const _Surtitre(this.texte, {required this.tour});

  final String texte;

  /// Rang de la section (1 = la première après la scène).
  final int tour;

  @override
  State<_Surtitre> createState() => _SurtitreState();
}

/// Quand la section entre à l'écran, le point safran glisse du tour
/// précédent au sien, sur le petit cercle : le tour passe.
class _SurtitreState extends State<_Surtitre> with SingleTickerProviderStateMixin, _VisibleAuDefilement<_Surtitre> {
  late final AnimationController _avance = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _glisse = CurvedAnimation(parent: _avance, curve: AppMotion.easeInOut);

  @override
  void quandVisible() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _avance.value = 1;
    } else {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _avance.forward();
      });
    }
  }

  @override
  void dispose() {
    _avance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: 20,
            child: CustomPaint(painter: _MiniCercle(position: _glisse, tour: widget.tour)),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            widget.texte,
            style: AppTypography.label.copyWith(color: AppColors.indigo, fontWeight: FontWeight.w700, letterSpacing: 0.1),
          ),
        ),
      ],
    );
  }
}

class _MiniCercle extends CustomPainter {
  _MiniCercle({required this.position, required this.tour}) : super(repaint: position);

  /// 0 → 1 : le tour glisse de [tour] − 1 à [tour].
  final Animation<double> position;
  final int tour;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final rayon = size.shortestSide * 0.4;
    final pinceau = Paint()..isAntiAlias = true;
    Offset sur(double rang) {
      final a = rang / 12 * 2 * math.pi - math.pi / 2;
      return centre + Offset(math.cos(a), math.sin(a)) * rayon;
    }

    final rang = tour - 1 + position.value;
    for (var i = 0; i < 12; i++) {
      pinceau.color = i < rang.floor() ? AppColors.indigo.withValues(alpha: 0.75) : AppColors.ink.withValues(alpha: 0.18);
      canvas.drawCircle(sur(i.toDouble()), 1.5, pinceau);
    }
    pinceau.color = AppColors.accent;
    canvas.drawCircle(sur(rang), 2.3, pinceau);
  }

  @override
  bool shouldRepaint(_MiniCercle ancien) => ancien.tour != tour;
}

/// Un point de la liste : pastille cochée, texte.
class _Point extends StatelessWidget {
  const _Point(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 1),
            decoration: const BoxDecoration(color: AppColors.indigoSoft, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 16, color: AppColors.indigo),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(texte, style: AppTypography.body)),
        ],
      ),
    );
  }
}

/// Texte d'une section en zigzag : surtitre, titre, paragraphe, points.
class _TexteSection extends StatelessWidget {
  const _TexteSection({
    required this.disposition,
    required this.surtitre,
    required this.titre,
    required this.texte,
    required this.points,
    required this.tour,
  });

  final Disposition disposition;
  final int tour;
  final String surtitre;
  final String titre;
  final String texte;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Surtitre(surtitre, tour: tour),
        const SizedBox(height: AppSpacing.md),
        Semantics(header: true, child: Text(titre, style: _titreSection(disposition))),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(texte, style: AppTypography.body.copyWith(color: AppColors.slate, fontSize: 17, height: 1.6)),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final p in points) _Point(p),
      ],
    );
  }
}

/// Section en deux colonnes qui s'empilent au téléphone ([visuelEnPremier] :
/// le visuel à gauche sur grand écran, pour alterner d'une section à l'autre).
class _Zigzag extends StatelessWidget {
  const _Zigzag({required this.disposition, required this.texte, required this.visuel, this.visuelEnPremier = false});

  final Disposition disposition;
  final Widget texte;
  final Widget visuel;
  final bool visuelEnPremier;

  @override
  Widget build(BuildContext context) {
    final respiration = _respiration(disposition);
    if (!disposition.aPlusieursColonnes) {
      return _Cadre(
        disposition: disposition,
        haut: respiration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_Revele(child: texte), const SizedBox(height: AppSpacing.xl), _Revele(retard: 1, child: visuel)],
        ),
      );
    }
    final colonnes = [
      Expanded(flex: 5, child: _Revele(child: texte)),
      const SizedBox(width: AppSpacing.xxl + AppSpacing.md),
      Expanded(flex: 6, child: _Revele(retard: 1, child: visuel)),
    ];
    return _Cadre(
      disposition: disposition,
      haut: respiration,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: visuelEnPremier ? colonnes.reversed.toList() : colonnes,
      ),
    );
  }
}

/// Coque à double bord : un plateau teinté, et la pièce posée dedans.
class _DoubleBord extends StatelessWidget {
  const _DoubleBord({required this.child, this.hauteur});

  final Widget child;
  final double? hauteur;

  static const _rayon = AppSpacing.sheetRadius;
  static const _bord = 6.0;

  @override
  Widget build(BuildContext context) {
    final interieur = BorderRadius.circular(_rayon - _bord);
    return Container(
      padding: const EdgeInsets.all(_bord),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(_rayon),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: SizedBox(
        height: hauteur,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: interieur),
          child: child,
        ),
      ),
    );
  }
}

class _SectionTontines extends StatelessWidget {
  const _SectionTontines({required this.disposition, super.key});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KeyedSubtree(
      key: LandingPage.cleTontines,
      child: _Zigzag(
        disposition: disposition,
        texte: _TexteSection(
          disposition: disposition,
          tour: 1,
          surtitre: l10n.landingTontineOverline,
          titre: l10n.landingTontineTitle,
          texte: l10n.landingTontineText,
          points: [l10n.landingTontinePoint1, l10n.landingTontinePoint2, l10n.landingTontinePoint3],
        ),
        // Une vraie réunion de tontine, et le tour qui passe.
        visuel: _DoubleBord(
          hauteur: disposition.estCompacte ? 380 : 480,
          child: _Photo(
            asset: 'assets/images/landing_reunion.jpg',
            description: l10n.landingPhotoMeetingAlt,
            cadrage: const Alignment(0, -0.2),
            legende: const _CarteTour(),
          ),
        ),
      ),
    );
  }
}

class _SectionBoutiques extends StatelessWidget {
  const _SectionBoutiques({required this.disposition, super.key});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KeyedSubtree(
      key: LandingPage.cleBoutiques,
      child: _Zigzag(
        disposition: disposition,
        visuelEnPremier: true,
        texte: _TexteSection(
          disposition: disposition,
          tour: 2,
          surtitre: l10n.landingShopOverline,
          titre: l10n.landingShopTitle,
          texte: l10n.landingShopText,
          points: [l10n.landingShopPoint1, l10n.landingShopPoint2, l10n.landingShopPoint3],
        ),
        // Des clients qui paient petit à petit, et le plan qu'ils suivent.
        // La photo en haut (les visages restent visibles), la carte du plan
        // dessous, qui mord sur le bas de la photo : profondeur sans rien
        // cacher.
        visuel: _DoubleBord(
          hauteur: disposition.estCompacte ? 540 : 560,
          child: LayoutBuilder(
            builder: (context, contraintes) => Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: contraintes.maxHeight * 0.6,
                  child: _Photo(
                    asset: 'assets/images/landing_paiement.jpg',
                    description: l10n.landingPhotoPaymentAlt,
                    // Le ciel gris est coupé : les visages et les téléphones restent.
                    cadrage: const Alignment(0, -0.05),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.xs,
                  height: contraintes.maxHeight * 0.55,
                  child: const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomCenter, child: _MaquettePlan()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Un plan de paiement de boutique, tel que le client le voit : acompte
/// payé, une échéance réglée, la suivante à encaisser.
class _MaquettePlan extends StatelessWidget {
  const _MaquettePlan();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 340,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.lg),
              boxShadow: AppShadows.floating,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(AppSpacing.controlRadius)),
                      child: const Icon(Icons.kitchen_outlined, color: AppColors.indigo),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.landingMockPlan, style: AppTypography.bodyStrong),
                          const Text('Ets Kamga Électro', style: AppTypography.secondary),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(formatAmount(171000), style: AppTypography.amountXl.copyWith(fontSize: 30)),
                Text(l10n.tourCollectedOf(formatAmount(285000)), style: AppTypography.secondary),
                const SizedBox(height: AppSpacing.sm),
                const AppProgressBar(value: 0.6, color: AppColors.indigo),
                const SizedBox(height: AppSpacing.sm),
                _LignePlan(libelle: l10n.landingMockDeposit, montant: 85000, pastille: AppPill(label: l10n.statusPaid, tone: AppTone.success)),
                _LignePlan(libelle: l10n.landingMockInstalment(1), montant: 86000, pastille: AppPill(label: l10n.statusPaid, tone: AppTone.success)),
                _LignePlan(libelle: l10n.landingMockInstalment(2), montant: 57000, pastille: AppPill(label: l10n.statusToCollect, tone: AppTone.warning)),
              ],
            ),
          ),
          Positioned(
            right: -22,
            top: -18,
            child: _Etiquette(icone: Icons.verified_rounded, couleur: AppColors.success, texte: l10n.landingMockAccepted),
          ),
          Positioned(
            left: -20,
            bottom: -24,
            child: _Etiquette(icone: Icons.chat_rounded, couleur: AppColors.success, texte: l10n.landingMockLinkSent),
          ),
        ],
      ),
    );
  }
}

class _LignePlan extends StatelessWidget {
  const _LignePlan({required this.libelle, required this.montant, required this.pastille});

  final String libelle;
  final num montant;
  final Widget pastille;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(libelle, style: AppTypography.secondary.copyWith(color: AppColors.ink))),
          Text(formatAmount(montant), style: AppTypography.label.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(width: AppSpacing.xs),
          pastille,
        ],
      ),
    );
  }
}

/// Pastille blanche flottante posée sur une maquette.
class _Etiquette extends StatelessWidget {
  const _Etiquette({required this.icone, required this.couleur, required this.texte});

  final IconData icone;
  final Color couleur;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(999), boxShadow: AppShadows.floating),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: couleur, shape: BoxShape.circle),
            child: Icon(icone, size: 16, color: AppColors.surface),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(texte, style: AppTypography.label),
        ],
      ),
    );
  }
}

/// En-tête centré d'une section (étapes, sécurité).
class _EnTeteSection extends StatelessWidget {
  const _EnTeteSection({required this.disposition, required this.surtitre, required this.titre, required this.tour, this.centre = true});

  final Disposition disposition;
  final int tour;
  final String surtitre;
  final String titre;
  final bool centre;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: centre ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        _Surtitre(surtitre, tour: tour),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Semantics(
            header: true,
            child: Text(titre, textAlign: centre ? TextAlign.center : TextAlign.start, style: _titreSection(disposition)),
          ),
        ),
      ],
    );
  }
}

class _SectionEtapes extends StatelessWidget {
  const _SectionEtapes({required this.disposition});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final etapes = [
      (Icons.add_business_outlined, l10n.landingStep1Title, l10n.landingStep1Text),
      (Icons.qr_code_2_rounded, l10n.landingStep2Title, l10n.landingStep2Text),
      (Icons.query_stats_rounded, l10n.landingStep3Title, l10n.landingStep3Text),
    ];
    return _Cadre(
      disposition: disposition,
      haut: _respiration(disposition),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Revele(
            child: _EnTeteSection(
              disposition: disposition,
              tour: 3,
              surtitre: l10n.landingStepsOverline,
              titre: l10n.landingStepsTitle,
              centre: false,
            ),
          ),
          const SizedBox(height: AppSpacing.xl + AppSpacing.md),
          _Parcours(etapes: etapes, horizontal: disposition.aPlusieursColonnes),
        ],
      ),
    );
  }
}

/// Trois étapes sur un même chemin : une ligne pointillée — une orbite — se
/// dessine quand la section entre à l'écran, et chaque étape s'allume quand
/// le trait l'atteint, comme le tour qui passe. Horizontal sur grand écran,
/// vertical au téléphone. Mouvements réduits : tout est déjà dessiné.
class _Parcours extends StatefulWidget {
  const _Parcours({required this.etapes, required this.horizontal});

  final List<(IconData, String, String)> etapes;
  final bool horizontal;

  @override
  State<_Parcours> createState() => _ParcoursState();
}

class _ParcoursState extends State<_Parcours> with SingleTickerProviderStateMixin, _VisibleAuDefilement<_Parcours> {
  // Explicatif (page de découverte) : plus long qu'une transition d'UI, mais
  // une seule fois. Le trait se déplace à l'écran : courbe ease-in-out.
  late final AnimationController _trace = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final Animation<double> _progres = CurvedAnimation(parent: _trace, curve: AppMotion.easeInOut);

  @override
  void quandVisible() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _trace.value = 1;
    } else {
      _trace.forward();
    }
  }

  @override
  void dispose() {
    _trace.dispose();
    super.dispose();
  }

  static const _rond = 52.0;

  Widget _pastille(int i) {
    final n = widget.etapes.length;
    // L'étape s'allume quand le trait l'atteint.
    final seuil = n == 1 ? 0.0 : i / (n - 1);
    return AnimatedBuilder(
      animation: _progres,
      builder: (context, _) {
        final allumee = _progres.value >= seuil - 0.02;
        return AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.easeOut,
          width: _rond,
          height: _rond,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: allumee ? AppColors.ink : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: allumee ? AppColors.ink : AppColors.line, width: 1.5),
            boxShadow: allumee ? AppShadows.soft : null,
          ),
          child: Icon(widget.etapes[i].$1, size: 22, color: allumee ? AppColors.accent : AppColors.slate),
        );
      },
    );
  }

  Widget _texte(int i, {required bool centre}) {
    final (_, titre, texte) = widget.etapes[i];
    return Column(
      crossAxisAlignment: centre ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          '${i + 1}'.padLeft(2, '0'),
          style: AppTypography.label.copyWith(color: AppColors.indigo, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(titre, textAlign: centre ? TextAlign.center : TextAlign.start, style: AppTypography.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(texte, textAlign: centre ? TextAlign.center : TextAlign.start, style: AppTypography.body.copyWith(color: AppColors.slate, height: 1.55)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.etapes.length;
    final trait = CustomPaint(painter: _TraitPointille(progres: _progres, horizontal: widget.horizontal));
    if (widget.horizontal) {
      return Stack(
        children: [
          // Le trait relie le centre de la première pastille à la dernière.
          Positioned(
            top: _rond / 2 - 1,
            left: 0,
            right: 0,
            height: 2,
            child: FractionallySizedBox(widthFactor: (n - 1) / n, child: trait),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < n; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Column(children: [_pastille(i), const SizedBox(height: AppSpacing.lg), _texte(i, centre: true)]),
                  ),
                ),
            ],
          ),
        ],
      );
    }
    return Stack(
      children: [
        Positioned(top: _rond / 2, bottom: _rond, left: _rond / 2 - 1, width: 2, child: trait),
        Column(
          children: [
            for (var i = 0; i < n; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == n - 1 ? 0 : AppSpacing.xl),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _pastille(i),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Padding(padding: const EdgeInsets.only(top: AppSpacing.xxs), child: _texte(i, centre: false))),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Le trait du parcours : des points réguliers, dessinés jusqu'à [progres].
class _TraitPointille extends CustomPainter {
  _TraitPointille({required this.progres, required this.horizontal}) : super(repaint: progres);

  final Animation<double> progres;
  final bool horizontal;

  @override
  void paint(Canvas canvas, Size size) {
    final longueur = horizontal ? size.width : size.height;
    final fin = longueur * progres.value;
    final fond = Paint()..color = AppColors.line;
    final trace = Paint()..color = AppColors.indigo.withValues(alpha: 0.55);
    for (var d = 0.0; d <= longueur; d += 10) {
      final p = horizontal ? Offset(d, size.height / 2) : Offset(size.width / 2, d);
      canvas.drawCircle(p, 1.6, d <= fin ? trace : fond);
    }
  }

  @override
  bool shouldRepaint(_TraitPointille ancien) => ancien.horizontal != horizontal;
}

class _SectionSecurite extends StatelessWidget {
  const _SectionSecurite({required this.disposition, super.key});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final garanties = [
      (Icons.lock_clock_outlined, l10n.landingSecurity1Title, l10n.landingSecurity1Text),
      (Icons.fact_check_outlined, l10n.landingSecurity2Title, l10n.landingSecurity2Text),
      (Icons.shield_outlined, l10n.landingSecurity3Title, l10n.landingSecurity3Text),
      (Icons.fingerprint_rounded, l10n.landingSecurity4Title, l10n.landingSecurity4Text),
    ];
    final grille = _Revele(child: _Registre(garanties: garanties, colonnes: disposition.estCompacte ? 1 : 2));
    final entete = _Revele(
      child: _EnTeteSection(
        disposition: disposition,
        tour: 4,
        surtitre: l10n.landingSecurityOverline,
        titre: l10n.landingSecurityTitle,
        centre: !disposition.aPlusieursColonnes,
      ),
    );
    return KeyedSubtree(
      key: LandingPage.cleSecurite,
      child: _Cadre(
        disposition: disposition,
        haut: _respiration(disposition),
        child: disposition.aPlusieursColonnes
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: Padding(padding: const EdgeInsets.only(top: AppSpacing.lg), child: entete)),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(flex: 7, child: grille),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [entete, const SizedBox(height: AppSpacing.xl), grille],
              ),
      ),
    );
  }
}

/// Les garanties comme une page de registre : une seule surface douce,
/// des filets fins entre les cases — pas quatre cartes qui flottent. Au
/// survol (souris), la case se teinte à peine.
class _Registre extends StatelessWidget {
  const _Registre({required this.garanties, required this.colonnes});

  final List<(IconData, String, String)> garanties;
  final int colonnes;

  @override
  Widget build(BuildContext context) {
    const filet = BorderSide(color: AppColors.line);
    final rangees = <List<(IconData, String, String)>>[
      for (var i = 0; i < garanties.length; i += colonnes) garanties.sublist(i, math.min(i + colonnes, garanties.length)),
    ];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.sheetRadius - AppSpacing.xs),
        border: Border.all(color: AppColors.line.withValues(alpha: 0.8)),
        boxShadow: AppShadows.soft,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (r, rangee) in rangees.indexed)
            DecoratedBox(
              decoration: BoxDecoration(border: r == 0 ? null : const Border(top: filet)),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (c, g) in rangee.indexed)
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(border: c == 0 ? null : const Border(left: filet)),
                          child: _CaseRegistre(icone: g.$1, titre: g.$2, texte: g.$3),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CaseRegistre extends StatefulWidget {
  const _CaseRegistre({required this.icone, required this.titre, required this.texte});

  final IconData icone;
  final String titre;
  final String texte;

  @override
  State<_CaseRegistre> createState() => _CaseRegistreState();
}

class _CaseRegistreState extends State<_CaseRegistre> {
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _survol = true),
      onExit: (_) => setState(() => _survol = false),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.easeOut,
        color: _survol ? AppColors.canvas : AppColors.surface,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _survol ? AppColors.ink : AppColors.indigoSoft,
                borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              ),
              child: Icon(widget.icone, size: 22, color: _survol ? AppColors.accent : AppColors.indigo),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.titre, style: AppTypography.sectionTitle),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(widget.texte, style: AppTypography.body.copyWith(color: AppColors.slate, height: 1.55)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bandeau final : l'écho de la scène, encadré, avec la même action.
class _BandeauFinal extends StatelessWidget {
  const _BandeauFinal({required this.disposition});

  final Disposition disposition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final compacte = disposition.estCompacte;
    return _Cadre(
      disposition: disposition,
      haut: _respiration(disposition),
      child: _Revele(
        // Les orbites partent du logo, en haut du bandeau.
        child: FondOrbites.sombre(
          centre: const Alignment(0, -0.62),
          borderRadius: BorderRadius.circular(AppSpacing.sheetRadius + AppSpacing.xs),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compacte ? AppSpacing.lg : AppSpacing.xxl,
              vertical: compacte ? AppSpacing.xxl : AppSpacing.xxl + AppSpacing.xl,
            ),
            child: Column(
              children: [
                const TontineLogo(size: 64, activeIndex: 1, backgroundColor: Colors.transparent),
                const SizedBox(height: AppSpacing.lg),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.landingCtaTitle,
                      textAlign: TextAlign.center,
                      style: _titreSection(disposition).copyWith(color: AppColors.surface),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(l10n.landingCtaText, textAlign: TextAlign.center, style: AppTypography.onBrand.copyWith(fontSize: 17, height: 1.55)),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _BoutonIle(libelle: l10n.landingCreateAccount, onPressed: () => context.go(AppRouter.inscriptionPath)),
                    _BoutonVerreTexte(
                      libelle: l10n.landingSignIn,
                      icone: Icons.login_rounded,
                      onPressed: () => context.go(AppRouter.connexionPath),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pied extends ConsumerWidget {
  const _Pied({required this.disposition});

  final Disposition disposition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final anglais = Localizations.localeOf(context).languageCode == 'en';
    final marque = Column(
      crossAxisAlignment: disposition.estCompacte ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        const _Marque(encre: AppColors.ink),
        const SizedBox(height: AppSpacing.xxs),
        Text(l10n.landingFooterTagline, style: AppTypography.secondary, textAlign: TextAlign.center),
      ],
    );
    final droite = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      spacing: AppSpacing.md,
      children: [
        TextButton.icon(
          onPressed: () => ref.read(localeControllerProvider.notifier).setLocale(Locale(anglais ? 'fr' : 'en')),
          icon: const Icon(Icons.translate_rounded, size: 18),
          label: Text(l10n.landingOtherLanguage, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const LiensLegaux(),
        Text(l10n.landingFooterRights(DateTime.now().year), style: AppTypography.secondary),
      ],
    );
    return _Cadre(
      disposition: disposition,
      haut: AppSpacing.xxl,
      bas: AppSpacing.xl,
      child: Column(
        children: [
          const Divider(color: AppColors.line),
          const SizedBox(height: AppSpacing.lg),
          if (disposition.estCompacte)
            Column(children: [marque, const SizedBox(height: AppSpacing.md), droite])
          else
            Row(children: [Expanded(child: marque), droite]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------- récit animé

/// La scène de l'accueil raconte, une fois, l'arrivée d'un paiement : Fatou
/// déclare 12 500 FCFA, le bureau valide, la collecte passe de 25 000 à
/// 37 500 FCFA et son « En retard » devient « Payé ». Les vraies cartes de
/// l'app, animées — net à toute taille, traduit, sans fichier vidéo.
/// Mouvements réduits : l'état final, d'emblée.
class _SceneRecit extends StatefulWidget {
  const _SceneRecit();

  @override
  State<_SceneRecit> createState() => _SceneRecitState();
}

class _SceneRecitState extends State<_SceneRecit> with SingleTickerProviderStateMixin {
  // Explicatif, joué une fois : plus long qu'une transition d'UI. Linéaire :
  // chaque carte porte sa propre courbe sur sa portion du récit.
  late final AnimationController _recit = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  var _lance = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lance) return;
    _lance = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _recit.value = 1;
      return;
    }
    // Laisser la scène apparaître avant que le récit commence.
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) _recit.forward();
    });
  }

  @override
  void dispose() {
    _recit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 560,
      height: 540,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Profondeur : au défilement, la carte du fond glisse moins vite
          // que celle de devant.
          Positioned(
            left: 0,
            top: 0,
            child: _Parallaxe(facteur: 0.04, child: Transform.rotate(angle: -0.035, child: IllustrationCollecte(scenario: _recit))),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: _Parallaxe(facteur: 0.11, child: Transform.rotate(angle: 0.03, child: IllustrationDeclaration(scenario: _recit))),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- photos

/// Une photo dans la coque à double bord : recadrée sur ce qui compte,
/// légèrement réchauffée (le papier et le safran de la marque), un voile en
/// bas pour que la carte posée dessus se lise. [legende] flotte en bas.
class _Photo extends StatelessWidget {
  const _Photo({required this.asset, required this.description, this.cadrage = Alignment.center, this.legende});

  final String asset;
  final String description;
  final Alignment cadrage;
  final Widget? legende;

  /// Chaleur douce : un peu plus de rouge, un peu moins de bleu.
  static const _chaleur = ColorFilter.matrix(<double>[
    1.06, 0, 0, 0, 6, //
    0, 1.02, 0, 0, 2, //
    0, 0, 0.93, 0, -2, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.sheetRadius - 6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: _chaleur,
            child: Image.asset(asset, fit: BoxFit.cover, alignment: cadrage, semanticLabel: description, gaplessPlayback: true),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1],
                  colors: [Color(0x00070E2B), Color(0x8C070E2B)],
                ),
              ),
            ),
          ),
          if (legende != null) Positioned(left: AppSpacing.md, right: AppSpacing.md, bottom: AppSpacing.md, child: legende!),
        ],
      ),
    );
  }
}

/// « Tour 5 · Aïcha reçoit la cagnotte » sur la photo de la réunion : le
/// cercle de la marque, le tour en safran, et la somme remise.
class _CarteTour extends StatelessWidget {
  const _CarteTour();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.bottomLeft,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          boxShadow: AppShadows.floating,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TontineLogo(size: 48, activeIndex: 4, backgroundColor: Colors.transparent, pointColor: AppColors.ink),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.onboardingCircleCaption, style: AppTypography.bodyStrong.copyWith(fontSize: 15)),
                  const SizedBox(height: AppSpacing.xxs),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                    decoration: BoxDecoration(gradient: AppGradients.accent, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      '+ ${formatAmount(250000)}',
                      style: AppTypography.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- apparition

/// Détecte, une seule fois, l'entrée d'un élément à l'écran (94 % de la
/// hauteur) pendant le défilement, puis appelle [quandVisible].
mixin _VisibleAuDefilement<T extends StatefulWidget> on State<T> {
  var visible = false;
  ScrollPosition? _position;

  void quandVisible();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_verifier);
      _position = position;
      if (!visible) _position?.addListener(_verifier);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _verifier());
  }

  void _verifier() {
    if (visible || !mounted) return;
    final boite = context.findRenderObject();
    if (boite is! RenderBox || !boite.attached || !boite.hasSize) return;
    final haut = boite.localToGlobal(Offset.zero).dy;
    if (haut < MediaQuery.sizeOf(context).height * 0.94) {
      _position?.removeListener(_verifier);
      visible = true;
      quandVisible();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_verifier);
    super.dispose();
  }
}

/// Décale [child] vers le haut d'une fraction du défilement : deux couches
/// à des [facteur] différents donnent de la profondeur. Lié au geste de
/// l'utilisateur (rien ne bouge seul) ; coupé en mouvements réduits.
class _Parallaxe extends StatelessWidget {
  const _Parallaxe({required this.facteur, required this.child});

  final double facteur;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedBuilder(
      animation: position,
      child: child,
      builder: (context, enfant) => Transform.translate(
        offset: Offset(0, -(position.hasPixels ? position.pixels : 0) * facteur),
        child: enfant,
      ),
    );
  }
}

/// Fondu et montée d'une section quand elle entre à l'écran, une seule fois.
/// [retard] décale les éléments d'une même rangée (45 ms par rang). Pas de
/// minuterie : le décalage est une portion de la courbe. Mouvements
/// réduits : la section est là, sans animation.
class _Revele extends StatefulWidget {
  const _Revele({required this.child, this.retard = 0});

  final Widget child;
  final int retard;

  @override
  State<_Revele> createState() => _ReveleState();
}

class _ReveleState extends State<_Revele> with _VisibleAuDefilement<_Revele> {
  static const _duree = Duration(milliseconds: 640);

  @override
  void quandVisible() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final retard = AppMotion.stagger * widget.retard;
    final total = _duree + retard;
    final courbe = Interval(retard.inMicroseconds / total.inMicroseconds, 1, curve: AppMotion.easeOut);
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: total,
      curve: courbe,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.05),
        duration: total,
        curve: courbe,
        child: widget.child,
      ),
    );
  }
}
