import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import 'aurora.dart';
import 'tontine_logo.dart';

/// Fond des écrans de marque (découverte, connexion, inscription…) : dégradé
/// nuit → indigo, deux lueurs douces (safran en haut, indigo en bas), une
/// trame de points qui s'efface vers le bas et un grain très fin. Le grain
/// casse l'aspect « aplat numérique » sans se voir à première vue.
///
/// Tout est dessiné une fois puis mis en cache ([RepaintBoundary]) : rien
/// ne bouge, rien ne se repeint au défilement.
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({this.child, this.borderRadius, super.key});

  final Widget? child;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    // Nuit animée (mêmes nappes et même horloge que les en-têtes), puis une
    // trame de points fixe sur sa propre couche.
    Widget fond = const AuroraFond(
      palette: AppAurora.sombre,
      child: RepaintBoundary(child: CustomPaint(painter: _TrameDePoints())),
    );
    if (borderRadius != null) fond = ClipRRect(borderRadius: borderRadius!, child: fond);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: ExcludeSemantics(child: fond)),
        ?child,
      ],
    );
  }
}

/// Points réguliers, plus présents en haut qu'en bas : une matière discrète
/// qui donne de la profondeur sans motif reconnaissable.
class _TrameDePoints extends CustomPainter {
  const _TrameDePoints();

  static const _pas = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    final pinceau = Paint()..isAntiAlias = true;
    for (var y = _pas / 2; y < size.height; y += _pas) {
      // De 9 % en haut à 0 aux deux tiers de la hauteur.
      final presence = (1 - y / (size.height * 0.66)).clamp(0.0, 1.0);
      if (presence == 0) break;
      pinceau.color = Colors.white.withValues(alpha: 0.09 * presence);
      for (var x = _pas / 2; x < size.width; x += _pas) {
        canvas.drawCircle(Offset(x, y), 0.9, pinceau);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Surface « verre » posée sur un fond de marque : blanc à 8 %, filet blanc
/// à 14 % — lisible sans flou (le flou coûte cher sur les petits Android).
class GlassSurface extends StatelessWidget {
  const GlassSurface({required this.child, this.padding = const EdgeInsets.all(AppSpacing.md), this.radius = AppSpacing.cardRadius, super.key});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Logo dans une tuile de verre + nom de l'app, en blanc.
class MarqueSurFondSombre extends StatelessWidget {
  const MarqueSurFondSombre({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSurface(
          padding: EdgeInsets.zero,
          radius: AppSpacing.controlRadius,
          child: const TontineLogo(size: 40, backgroundColor: Colors.transparent),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            AppConstants.appName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyStrong.copyWith(color: AppColors.surface, fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.2),
          ),
        ),
      ],
    );
  }
}

/// Pastille d'icône sur fond de marque (e-mail à confirmer, code reçu…),
/// avec un point safran : « quelque chose vous attend ».
class BadgeIcone extends StatelessWidget {
  const BadgeIcone({required this.icone, this.pointSafran = true, super.key});

  final IconData icone;
  final bool pointSafran;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GlassSurface(
            padding: EdgeInsets.zero,
            radius: 20,
            child: SizedBox.expand(child: Icon(icone, color: AppColors.surface, size: 30)),
          ),
          if (pointSafran)
            Positioned(
              right: -3,
              top: -3,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppGradients.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bouton rond en verre (retour, fermer) sur un fond de marque.
class BoutonVerre extends StatelessWidget {
  const BoutonVerre({required this.icone, required this.tooltip, required this.onPressed, super.key});

  final IconData icone;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icone, size: 22),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.surface,
        backgroundColor: Colors.white.withValues(alpha: 0.10),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        fixedSize: const Size(44, 44),
      ),
    );
  }
}
