import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';

/// Le chargeur de DjanguiBook : le cercle de la marque (douze points, comme
/// les douze membres d'une tontine), et le tour — le point safran — qui passe
/// de l'un à l'autre en laissant une courte traînée. Il remplace l'anneau
/// Material partout où l'on attend.
///
/// * Vitesse constante ([AppMotion.chargeur], courbe linéaire) : c'est un
///   mouvement continu, une courbe le ferait « hésiter » à chaque tour.
/// * Mouvements réduits : le tour saute d'un point au suivant toutes les
///   500 ms, sans traînée ni grossissement — seule la couleur change.
/// * Tout est peint par un seul [CustomPainter] branché sur l'animation :
///   aucun widget n'est reconstruit pendant qu'il tourne.
class ChargeurTontine extends StatefulWidget {
  const ChargeurTontine({
    this.taille = 40,
    this.couleur,
    this.couleurTour = AppColors.accent,
    this.libelle,
    super.key,
  });

  /// Petit chargeur d'un bouton occupé, dans la couleur de son texte.
  const ChargeurTontine.bouton({required Color couleur, super.key})
      : taille = 20,
        couleur = couleur,
        couleurTour = couleur,
        libelle = null;

  final double taille;

  /// Points au repos ; par défaut l'encre à 18 %. Sur un fond sombre, du
  /// blanc translucide.
  final Color? couleur;

  /// Le point du tour (safran par défaut).
  final Color couleurTour;

  /// Lu par les lecteurs d'écran ; « Chargement… » par défaut.
  final String? libelle;

  @override
  State<ChargeurTontine> createState() => _ChargeurTontineState();
}

class _ChargeurTontineState extends State<ChargeurTontine> with SingleTickerProviderStateMixin {
  late final AnimationController _tour = AnimationController(vsync: this, duration: AppMotion.chargeur);
  var _reduit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduit = MediaQuery.disableAnimationsOf(context);
    if (reduit != _reduit || !_tour.isAnimating) {
      _reduit = reduit;
      _tour
        ..duration = reduit ? AppMotion.chargeurReduit : AppMotion.chargeur
        ..repeat();
    }
  }

  @override
  void dispose() {
    _tour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repos = widget.couleur == null
        ? AppColors.ink.withValues(alpha: 0.18)
        // Les points au repos d'un chargeur de bouton : la couleur du texte,
        // très atténuée, pour que le tour se détache.
        : (widget.couleur == widget.couleurTour ? widget.couleur!.withValues(alpha: 0.28) : widget.couleur!);
    return Semantics(
      label: widget.libelle ?? context.l10n.commonLoading,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.taille,
          child: CustomPaint(
            painter: _PeintreChargeur(
              tour: _tour,
              repos: repos,
              actif: widget.couleurTour,
              reduit: _reduit,
            ),
          ),
        ),
      ),
    );
  }
}

class _PeintreChargeur extends CustomPainter {
  _PeintreChargeur({required this.tour, required this.repos, required this.actif, required this.reduit}) : super(repaint: tour);

  final Animation<double> tour;
  final Color repos;
  final Color actif;
  final bool reduit;

  static const _points = 12;

  /// Longueur de la traînée, en points : le tour qui vient de passer reste
  /// chaud un instant, puis le cercle revient au repos.
  static const _trainee = 3.5;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final cote = size.shortestSide;
    final rayonCercle = cote * 0.38;
    final rayonPoint = math.max(1.2, cote * 0.072);
    // Position du tour, en points (0 → 12). Mouvements réduits : entière.
    final tete = reduit ? (tour.value * _points).floorToDouble() : tour.value * _points;
    final pinceau = Paint()..isAntiAlias = true;

    for (var i = 0; i < _points; i++) {
      // Distance, en points, depuis le passage du tour sur ce point.
      final depuis = (tete - i) % _points;
      final chaleur = reduit ? (depuis < 1 ? 1.0 : 0.0) : (1 - depuis / _trainee).clamp(0.0, 1.0);
      final angle = i / _points * 2 * math.pi - math.pi / 2;
      final position = centre + Offset(math.cos(angle), math.sin(angle)) * rayonCercle;
      pinceau.color = Color.lerp(repos, actif, chaleur)!;
      canvas.drawCircle(position, rayonPoint * (reduit ? 1 : 1 + 0.3 * chaleur), pinceau);
    }
  }

  @override
  bool shouldRepaint(_PeintreChargeur ancien) => ancien.repos != repos || ancien.actif != actif || ancien.reduit != reduit;
}

/// Chargeur centré dans l'espace disponible (zone qui charge, pas un écran
/// entier : pour un écran, [LoadingView] esquisse la mise en page).
class ChargeurCentre extends StatelessWidget {
  const ChargeurCentre({this.taille = 40, this.marge = AppSpacing.lg, super.key});

  final double taille;
  final double marge;

  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(padding: EdgeInsets.all(marge), child: ChargeurTontine(taille: taille)));
  }
}
