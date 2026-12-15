import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/brand_backdrop.dart' show BrandBackdrop, EncresDeMarque, MarqueSurFondSombre;
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/fond_orbites.dart';
import '../../application/auth_controller.dart';

/// « Bienvenue » : le compte vient d'être créé, il n'a pas encore de groupe.
/// Une question — « par où commencer ? » — et trois portes : créer une
/// tontine, ouvrir une boutique, rejoindre un groupe avec un code. Acheter
/// à crédit, qui n'engage à rien, passe en dessous, en lien.
///
/// * Grand écran : la nuit de la marque, ses orbites, et trois portes en arc
///   côte à côte — l'arche d'une entrée, pas une carte de plus.
/// * Téléphone : la nuit en haut, les portes en tuiles sur le papier ; tout
///   tient sans défiler, jusqu'à un petit Android.
///
/// Vu une fois par compte : il prend le temps d'une entrée en cascade, et une
/// porte survolée « s'ouvre » un peu (elle monte, son tour avance d'un cran).
class ChoixParcoursPage extends ConsumerWidget {
  const ChoixParcoursPage({super.key});

  /// Clé de la zone des portes au téléphone (tests : elle ne défile pas).
  static const clePortes = ValueKey('bienvenue-portes');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final portes = [
      _Porte(
        motif: _Motif.cercle,
        titre: l10n.welcomeCreateTitle,
        texte: l10n.welcomeCreateDescription,
        onTap: () => context.go(AppRouter.creerTontinePath),
      ),
      _Porte(
        motif: _Motif.echeances,
        titre: l10n.welcomeShopTitle,
        texte: l10n.welcomeShopDescription,
        onTap: () => context.go(AppRouter.creerBoutiquePath),
      ),
      _Porte(
        motif: _Motif.entree,
        titre: l10n.welcomeJoinTitle,
        texte: l10n.welcomeJoinDescription,
        onTap: () => context.go(AppRouter.rejoindrePath),
      ),
    ];
    void deconnecter() => ref.read(authControllerProvider.notifier).deconnecter();

    final large = context.disposition.aPlusieursColonnes;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Grand écran : la nuit ; téléphone : la porcelaine.
      value: large ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        // Téléphone : la feuille de papier remonte sur la nuit ; dessous,
        // le papier continue jusqu'au bas de l'écran.
        backgroundColor: large ? AppColors.inkDeep : AppColors.canvas,
        body: large
            ? _GrandEcran(portes: portes, onDeconnecter: deconnecter)
            : _Telephone(portes: portes, onDeconnecter: deconnecter),
      ),
    );
  }
}

// ------------------------------------------------------------- grand écran

class _GrandEcran extends StatelessWidget {
  const _GrandEcran({required this.portes, required this.onDeconnecter});

  final List<_Porte> portes;
  final VoidCallback onDeconnecter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FondOrbites.sombre(
      centre: const Alignment(0, 0.15),
      avecTours: false,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, contraintes) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: contraintes.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const MarqueSurFondSombre(),
                        const Spacer(),
                        _LienClair(libelle: l10n.commonSignOut, onTap: onDeconnecter),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    FadeSlideIn(index: 0, child: _Eyebrow(texte: l10n.welcomeReady)),
                    const SizedBox(height: AppSpacing.md),
                    FadeSlideIn(
                      index: 1,
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.welcomeTitle(AppConstants.appName),
                          textAlign: TextAlign.center,
                          style: AppTypography.pageTitle.copyWith(
                            color: AppColors.surface,
                            fontSize: 44,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.3,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FadeSlideIn(
                      index: 2,
                      child: Text(l10n.welcomeSubtitle, textAlign: TextAlign.center, style: AppTypography.onBrand.copyWith(fontSize: 18)),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      // Trois portes de même hauteur : une rangée d'arches égales.
                      child: SizedBox(
                        height: 470,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < portes.length; i++) ...[
                              if (i > 0) const SizedBox(width: AppSpacing.lg),
                              Expanded(child: FadeSlideIn(index: 3 + i, child: _PorteArche(porte: portes[i]))),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FadeSlideIn(index: 6, child: _Acheter(clair: true)),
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

/// Une porte en arche : le haut en demi-cercle porte le motif, puis le
/// titre, la phrase et « Commencer ». Au survol, elle monte de quelques
/// pixels et son motif avance d'un cran ; à l'appui, elle s'enfonce à peine.
class _PorteArche extends StatefulWidget {
  const _PorteArche({required this.porte});

  final _Porte porte;

  @override
  State<_PorteArche> createState() => _PorteArcheState();
}

class _PorteArcheState extends State<_PorteArche> {
  var _survol = false;
  var _appui = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduire = MediaQuery.disableAnimationsOf(context);
    final p = widget.porte;
    return Semantics(
      button: true,
      label: p.titre,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _survol = true),
        onExit: (_) => setState(() => _survol = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _appui = true),
          onTapCancel: () => setState(() => _appui = false),
          onTapUp: (_) => setState(() => _appui = false),
          onTap: () {
            HapticFeedback.selectionClick();
            p.onTap();
          },
          child: AnimatedScale(
            scale: _appui ? 0.98 : 1,
            duration: AppMotion.press,
            curve: AppMotion.easeOut,
            child: AnimatedSlide(
              offset: _survol && !reduire ? const Offset(0, -0.015) : Offset.zero,
              duration: AppMotion.medium,
              curve: AppMotion.easeOut,
              child: LayoutBuilder(
                builder: (context, contraintes) {
                  final largeur = contraintes.maxWidth;
                  return AnimatedContainer(
                    duration: AppMotion.medium,
                    curve: AppMotion.easeOut,
                    decoration: ShapeDecoration(
                      color: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(largeur / 2),
                          bottom: const Radius.circular(AppSpacing.sheetRadius),
                        ),
                        side: BorderSide(color: _survol ? AppColors.accent : Colors.transparent, width: 2),
                      ),
                      shadows: _survol ? AppShadows.hover : AppShadows.soft,
                    ),
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.lg),
                    child: Column(
                      children: [
                        SizedBox(height: largeur * 0.12),
                        SizedBox.square(dimension: 96, child: _MotifPorte(motif: p.motif, avance: _survol)),
                        const SizedBox(height: AppSpacing.lg),
                        Text(p.titre, textAlign: TextAlign.center, style: AppTypography.sectionTitle.copyWith(fontSize: 20)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(p.texte, textAlign: TextAlign.center, style: AppTypography.body.copyWith(color: AppColors.slate, height: 1.5)),
                        const Spacer(),
                        const SizedBox(height: AppSpacing.lg),
                        AnimatedContainer(
                          duration: AppMotion.medium,
                          curve: AppMotion.easeOut,
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          decoration: BoxDecoration(
                            color: _survol ? AppColors.ink : AppColors.canvas,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.welcomeStart,
                                style: AppTypography.label.copyWith(color: _survol ? AppColors.surface : AppColors.ink, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Icon(Icons.arrow_forward_rounded, size: 18, color: _survol ? AppColors.accent : AppColors.ink),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- téléphone

class _Telephone extends StatelessWidget {
  const _Telephone({required this.portes, required this.onDeconnecter});

  final List<_Porte> portes;
  final VoidCallback onDeconnecter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, contraintes) {
        // Petit écran (petit Android) : l'en-tête se resserre pour que les
        // trois portes tiennent sans défiler.
        final serre = contraintes.maxHeight < 720;
        return BrandBackdrop(
          clair: true,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, serre ? AppSpacing.md + AppSpacing.xs : AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Toute la place libre à la marque (un Spacer à côté lui en
                          // prendrait la moitié et la couperait).
                          const Expanded(
                            child: Align(alignment: Alignment.centerLeft, child: FadeSlideIn(index: 0, child: MarqueSurFondSombre())),
                          ),
                          _LienClair(libelle: l10n.commonSignOut, onTap: onDeconnecter),
                        ],
                      ),
                      SizedBox(height: serre ? AppSpacing.md : AppSpacing.xl),
                      FadeSlideIn(index: 1, child: _Eyebrow(texte: l10n.welcomeReady)),
                      const SizedBox(height: AppSpacing.xs),
                      FadeSlideIn(
                        index: 1,
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.welcomeTitle(AppConstants.appName),
                            style: AppTypography.pageTitle.copyWith(
                              // Téléphone : toujours sur la porcelaine.
                              color: AppColors.ink,
                              fontSize: serre ? 26 : 30,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      FadeSlideIn(
                        index: 2,
                        child: Text(l10n.welcomeSubtitle, style: AppTypography.onBrand.copyWith(fontSize: 16, color: AppColors.slate)),
                      ),
                    ],
                  ),
                ),
            ),
            Expanded(
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                      key: ChoixParcoursPage.clePortes,
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(AppSpacing.md, serre ? AppSpacing.xs : AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < portes.length; i++) ...[
                                if (i > 0) SizedBox(height: serre ? AppSpacing.xs : AppSpacing.sm),
                                FadeSlideIn(index: 3 + i, child: _TuilePorte(porte: portes[i], serre: serre)),
                              ],
                            ],
                          ),
                        ),
                      ),
                          ),
                        ),
                        // Acheter : à portée du pouce, sous les portes.
                        Padding(
                          padding: EdgeInsets.only(bottom: serre ? AppSpacing.sm : AppSpacing.md + AppSpacing.xs, top: serre ? 0 : AppSpacing.xs),
                          child: FadeSlideIn(index: 6, child: _Acheter(clair: false)),
                        ),
                      ],
                    ),
                  ),
            ),
          ],
          ),
        );
      },
    );
  }
}

/// Porte du téléphone : une tuile blanche, le motif dans une petite arche.
class _TuilePorte extends StatefulWidget {
  const _TuilePorte({required this.porte, required this.serre});

  final _Porte porte;
  final bool serre;

  @override
  State<_TuilePorte> createState() => _TuilePorteState();
}

class _TuilePorteState extends State<_TuilePorte> {
  var _appui = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.porte;
    final arche = widget.serre ? 48.0 : 56.0;
    return Semantics(
      button: true,
      label: p.titre,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _appui = true),
        onTapCancel: () => setState(() => _appui = false),
        onTapUp: (_) => setState(() => _appui = false),
        onTap: () {
          HapticFeedback.selectionClick();
          p.onTap();
        },
        child: AnimatedScale(
          scale: _appui ? 0.98 : 1,
          duration: AppMotion.press,
          curve: AppMotion.easeOut,
          child: Container(
            padding: EdgeInsets.all(widget.serre ? AppSpacing.sm : AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              boxShadow: AppShadows.soft,
            ),
            child: Row(
              children: [
                Container(
                  width: arche,
                  height: arche * 1.15,
                  padding: const EdgeInsets.all(AppSpacing.xxs + 2),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(arche / 2), bottom: const Radius.circular(AppSpacing.xs)),
                  ),
                  child: _MotifPorte(motif: p.motif, sombre: true, avance: _appui),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.titre, style: AppTypography.bodyStrong.copyWith(fontSize: 17)),
                      const SizedBox(height: 2),
                      Text(
                        p.texte,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.secondary.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: AppColors.canvas, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- éléments

class _Porte {
  const _Porte({required this.motif, required this.titre, required this.texte, required this.onTap});

  final _Motif motif;
  final String titre;
  final String texte;
  final VoidCallback onTap;
}

/// Ce que chaque porte dessine, dans la langue du cercle de la marque :
/// le cercle complet et son tour (une tontine), un plan découpé en
/// échéances dont deux sont payées (une boutique), un point qui entre dans
/// le cercle (rejoindre un groupe).
enum _Motif { cercle, echeances, entree }

class _MotifPorte extends StatelessWidget {
  const _MotifPorte({required this.motif, this.sombre = false, this.avance = false});

  final _Motif motif;

  /// Dans une arche sombre (téléphone) : points blancs.
  final bool sombre;

  /// Porte survolée ou pressée : le motif avance d'un cran.
  final bool avance;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: avance ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.medium,
      curve: AppMotion.easeOut,
      builder: (context, t, _) => CustomPaint(painter: _PeintreMotif(motif: motif, sombre: sombre, avance: t)),
    );
  }
}

class _PeintreMotif extends CustomPainter {
  const _PeintreMotif({required this.motif, required this.sombre, required this.avance});

  final _Motif motif;
  final bool sombre;
  final double avance;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.36;
    final repos = sombre ? Colors.white.withValues(alpha: 0.85) : AppColors.ink;
    final passe = sombre ? Colors.white.withValues(alpha: 0.30) : AppColors.ink.withValues(alpha: 0.16);
    final pinceau = Paint()..isAntiAlias = true;
    final point = size.shortestSide * 0.06;
    Offset sur(double fraction, [double rayon = 1]) {
      final a = fraction * 2 * math.pi - math.pi / 2;
      return c + Offset(math.cos(a), math.sin(a)) * r * rayon;
    }

    switch (motif) {
      case _Motif.cercle:
        // Le logo : douze points, le tour passe d'un cran au survol.
        for (var i = 0; i < 12; i++) {
          pinceau.color = repos;
          canvas.drawCircle(sur(i / 12), point, pinceau);
        }
        pinceau.color = AppColors.accent;
        canvas.drawCircle(sur((1 + avance) / 12), point * 1.35, pinceau);
      case _Motif.echeances:
        // Un plan en six échéances : un arc par échéance, les payées pleines.
        final arc = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = point * 1.6
          ..isAntiAlias = true;
        const n = 6;
        final payees = 2 + avance;
        for (var i = 0; i < n; i++) {
          final debut = i / n * 2 * math.pi - math.pi / 2 + 0.16;
          final remplissage = (payees - i).clamp(0.0, 1.0);
          arc.color = passe;
          canvas.drawArc(Rect.fromCircle(center: c, radius: r), debut, 2 * math.pi / n - 0.32, false, arc);
          if (remplissage > 0) {
            arc.color = i == payees.ceil() - 1 && avance > 0 ? AppColors.accent : repos;
            canvas.drawArc(Rect.fromCircle(center: c, radius: r), debut, (2 * math.pi / n - 0.32) * remplissage, false, arc);
          }
        }
      case _Motif.entree:
        // Un cercle ouvert, et un point safran qui y entre.
        for (var i = 0; i < 12; i++) {
          if (i == 0) continue; // la place libre
          pinceau.color = passe;
          canvas.drawCircle(sur(i / 12), point, pinceau);
        }
        final dehors = c + Offset(0, -r * 1.55);
        final place = sur(0);
        pinceau.color = AppColors.accent;
        canvas.drawCircle(Offset.lerp(dehors, place, 0.35 + 0.65 * avance)!, point * 1.35, pinceau);
        final trace = Paint()
          ..color = AppColors.accent.withValues(alpha: 0.35)
          ..strokeWidth = point * 0.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(dehors, Offset.lerp(dehors, place, 0.2 + 0.6 * avance)!, trace);
    }
  }

  @override
  bool shouldRepaint(_PeintreMotif ancien) => ancien.avance != avance || ancien.motif != motif || ancien.sombre != sombre;
}

/// « Votre compte est prêt » : le petit cercle de la marque, puis le texte.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            texte,
            // Le safran se lit sur la nuit ; sur le papier, son encre foncée.
            style: AppTypography.label.copyWith(color: context.marqueClaire ? AppColors.warningInk : AppColors.accent, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Acheter à crédit : n'engage à rien, une ligne sous les portes.
class _Acheter extends StatelessWidget {
  const _Acheter({required this.clair});

  /// Sur la nuit (grand écran) ou sur le papier (téléphone).
  final bool clair;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final encre = clair ? AppColors.surface : AppColors.ink;
    return Center(
      child: Tooltip(
        message: l10n.welcomeBuyDescription,
        child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => context.go(AppRouter.marchePath),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 18, color: clair ? AppColors.accent : AppColors.indigo),
              Text(l10n.welcomeBuyPrompt, style: AppTypography.label.copyWith(color: clair ? AppColors.onInkMuted : AppColors.slate)),
              Text(
                l10n.welcomeBuyTitle,
                style: AppTypography.label.copyWith(color: encre, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: encre.withValues(alpha: 0.4)),
              ),
              Icon(Icons.arrow_forward_rounded, size: 16, color: encre),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _LienClair extends StatelessWidget {
  const _LienClair({required this.libelle, required this.onTap});

  final String libelle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: context.encreMarqueDouce),
      child: Text(libelle),
    );
  }
}
