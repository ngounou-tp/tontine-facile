import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../layout/disposition.dart';
import 'aurora.dart';
import 'fond_orbites.dart';
import 'tontine_logo.dart';

/// Ton du fond de marque sous ce sous-arbre : nuit ou porcelaine. Les
/// éléments posés dessus (marque, verre, boutons, pastilles) prennent
/// l'encre qui s'y lit.
class TonDeMarque extends InheritedWidget {
  const TonDeMarque({required this.clair, required super.child, super.key});

  final bool clair;

  static bool clairDe(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TonDeMarque>()?.clair ?? false;

  @override
  bool updateShouldNotify(TonDeMarque ancien) => ancien.clair != clair;
}

/// Encres sur le fond de marque, selon son ton.
extension EncresDeMarque on BuildContext {
  bool get marqueClaire => TonDeMarque.clairDe(this);

  /// Titres, icônes : blanc sur la nuit, encre sur la porcelaine.
  Color get encreMarque => marqueClaire ? AppColors.ink : AppColors.surface;

  /// Phrases d'accompagnement.
  Color get encreMarqueDouce => marqueClaire ? AppColors.slate : AppColors.onInkMuted;
}

/// Fond des écrans de marque (découverte, connexion, inscription…).
///
/// * Téléphone et tablette : **porcelaine** — le papier ivoire de la page
///   d'accueil, deux lueurs très douces (safran, indigo) et les orbites de
///   la marque à peine tracées. Clair, calme, sans le poids d'un plein écran
///   bleu nuit sur un petit écran.
/// * Ordinateur (écran partagé) : la nuit — dégradé, lueurs, trame de
///   points —, panneau de récit à côté du formulaire blanc.
///
/// [clair] force un ton ; par défaut, il suit la largeur. Le ton est
/// transmis aux éléments posés dessus ([TonDeMarque]).
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({this.child, this.borderRadius, this.clair, super.key});

  final Widget? child;
  final BorderRadius? borderRadius;
  final bool? clair;

  /// Le ton que prend le fond de marque à cette largeur.
  static bool estClair(BuildContext context) => !context.disposition.aPlusieursColonnes;

  @override
  Widget build(BuildContext context) {
    final porcelaine = clair ?? estClair(context);
    if (porcelaine) {
      return TonDeMarque(clair: true, child: FondOrbites.clair(child: child));
    }
    return TonDeMarque(clair: false, child: _nuit());
  }

  Widget _nuit() {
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
    final clair = context.marqueClaire;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: clair ? AppColors.surface.withValues(alpha: 0.88) : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: clair ? AppColors.line : Colors.white.withValues(alpha: 0.14)),
        boxShadow: clair ? AppShadows.soft : null,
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
          child: TontineLogo(
            size: 40,
            backgroundColor: Colors.transparent,
            pointColor: context.marqueClaire ? AppColors.ink : AppColors.surface,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            AppConstants.appName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyStrong.copyWith(color: context.encreMarque, fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.2),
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
            child: SizedBox.expand(child: Icon(icone, color: context.marqueClaire ? AppColors.indigo : AppColors.surface, size: 30)),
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
                  border: Border.all(color: context.marqueClaire ? AppColors.canvas : AppColors.ink, width: 3),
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
        foregroundColor: context.encreMarque,
        backgroundColor: context.marqueClaire ? AppColors.surface : Colors.white.withValues(alpha: 0.10),
        side: BorderSide(color: context.marqueClaire ? AppColors.line : Colors.white.withValues(alpha: 0.14)),
        fixedSize: const Size(44, 44),
      ),
    );
  }
}
