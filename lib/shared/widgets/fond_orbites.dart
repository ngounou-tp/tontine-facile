import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Fond de la page d'accueil publique : « orbites ».
///
/// Le cercle de la marque (douze points) se répète en cercles concentriques
/// de points, comme les ondes d'une tontine qui s'élargit ; sur chaque
/// cercle, un seul point safran — son tour — à un angle différent : autant
/// de groupes, chacun à son tour. Deux lueurs douces (safran, indigo)
/// réchauffent le papier, et un grain très fin casse l'aplat numérique.
///
/// * [FondOrbites.clair] : la page, crème ; les orbites naissent hors champ
///   (bas à gauche, haut à droite) et restent à 5 % d'encre — une matière,
///   pas un motif qui se lit.
/// * [FondOrbites.sombre] : les panneaux de nuit (scène, bandeau final),
///   orbites blanches autour de [centre].
///
/// Rien ne bouge : peint une fois, mis en cache par un [RepaintBoundary].
/// Une page d'argent inspire le calme ; le mouvement est pour ce qui change.
class FondOrbites extends StatelessWidget {
  const FondOrbites.clair({this.child, super.key})
      : sombre = false,
        centre = Alignment.bottomLeft,
        borderRadius = null,
        avecTours = true;

  const FondOrbites.sombre({this.child, this.centre = const Alignment(0.62, -0.1), this.borderRadius, this.avecTours = true, super.key})
      : sombre = true;

  final Widget? child;
  final bool sombre;

  /// Centre des orbites (panneau sombre).
  final Alignment centre;
  final BorderRadius? borderRadius;

  /// Points safran des orbites. Faux derrière un écran où le texte occupe
  /// toute la largeur : un point posé sur un mot ressemble à une tache.
  final bool avecTours;

  @override
  Widget build(BuildContext context) {
    Widget fond = RepaintBoundary(
      child: CustomPaint(painter: _PeintreOrbites(sombre: sombre, centre: centre, avecTours: avecTours)),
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

class _PeintreOrbites extends CustomPainter {
  const _PeintreOrbites({required this.sombre, required this.centre, required this.avecTours});

  final bool sombre;
  final Alignment centre;
  final bool avecTours;

  /// Écart entre deux orbites, et entre deux points d'une orbite.
  static const _ecart = 46.0;
  static const _pasPoint = 15.0;

  /// Angle d'or : les points safran de cercles voisins ne s'alignent jamais.
  static const _angleOr = 2.399963;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (sombre) {
      _peindreNuit(canvas, rect);
    } else {
      _peindrePapier(canvas, rect);
    }
    _peindreGrain(canvas, rect);
  }

  void _peindreNuit(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ink, AppColors.inkDeep],
        ).createShader(rect),
    );
    final c = centre.withinRect(rect);
    _lueur(canvas, rect, c, rect.shortestSide * 0.9, AppColors.indigo.withValues(alpha: 0.42));
    _lueur(canvas, rect, rect.topLeft + Offset(rect.width * 0.12, rect.height * 0.05), rect.shortestSide * 0.55,
        AppColors.accent.withValues(alpha: 0.10));
    _orbites(
      canvas,
      rect,
      centre: c,
      premierRayon: 120,
      encre: Colors.white,
      opaciteMax: 0.24,
      opaciteTour: 0.8,
      portee: rect.longestSide * 0.9,
      anneauLogo: true,
    );
  }

  void _peindrePapier(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.canvas, Color(0xFFF1ECE0)],
        ).createShader(rect),
    );
    _lueur(canvas, rect, Offset(rect.width * 0.88, rect.height * 0.18), rect.longestSide * 0.45,
        AppColors.accent.withValues(alpha: 0.10));
    _lueur(canvas, rect, Offset(rect.width * 0.08, rect.height * 0.72), rect.longestSide * 0.5,
        AppColors.indigo.withValues(alpha: 0.07));
    for (final c in [rect.bottomLeft + const Offset(-60, 80), rect.topRight + const Offset(80, -40)]) {
      _orbites(
        canvas,
        rect,
        centre: c,
        premierRayon: 160,
        encre: AppColors.ink,
        opaciteMax: 0.11,
        opaciteTour: 0.55,
        portee: rect.shortestSide * 0.85,
      );
    }
  }

  void _lueur(Canvas canvas, Rect rect, Offset c, double rayon, Color couleur) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [couleur, couleur.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: rayon)),
    );
  }

  /// Cercles concentriques de points autour de [centre], de plus en plus
  /// pâles en s'éloignant ; un point safran par cercle.
  void _orbites(
    Canvas canvas,
    Rect rect, {
    required Offset centre,
    required double premierRayon,
    required Color encre,
    required double opaciteMax,
    required double opaciteTour,
    required double portee,
    bool anneauLogo = false,
  }) {
    final pinceau = Paint()
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final tour = Paint()..isAntiAlias = true;
    var k = 0;
    for (var r = premierRayon; r < premierRayon + portee; r += _ecart, k++) {
      final presence = 1 - (r - premierRayon) / portee;
      // Douze points au premier cercle (le logo), puis un multiple de douze
      // pour garder un pas régulier.
      // Panneau sombre : le premier cercle est le logo lui-même, douze gros
      // points, d'où partent les ondes.
      final logo = anneauLogo && k == 0;
      final n = logo ? 12 : math.max(12, (2 * math.pi * r / _pasPoint / 12).round() * 12);
      final points = <Offset>[];
      for (var i = 0; i < n; i++) {
        final a = i / n * 2 * math.pi;
        final p = centre + Offset(math.cos(a), math.sin(a)) * r;
        if (rect.inflate(4).contains(p)) points.add(p);
      }
      if (points.isEmpty) continue;
      // Un filet continu sous les points : on lit un cercle, pas une
      // poussière de points.
      if (!logo) {
        canvas.drawCircle(
          centre,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..isAntiAlias = true
            ..color = encre.withValues(alpha: opaciteMax * 0.35 * presence),
        );
      }
      pinceau
        ..color = encre.withValues(alpha: logo ? 0.38 : opaciteMax * presence)
        ..strokeWidth = logo ? 9 : 2.8;
      canvas.drawPoints(PointMode.points, points, pinceau);

      final a = -math.pi / 2 + k * _angleOr;
      final p = centre + Offset(math.cos(a), math.sin(a)) * r;
      if (avecTours && rect.contains(p)) {
        tour.color = AppColors.accent.withValues(alpha: opaciteTour * (0.35 + 0.65 * presence));
        canvas.drawCircle(p, logo ? 5.5 : 3.6, tour);
      }
    }
  }

  /// Grain : des points minuscules, pseudo-aléatoires mais fixes (même
  /// graine), à peine visibles.
  void _peindreGrain(Canvas canvas, Rect rect) {
    final hasard = math.Random(7);
    final nombre = (rect.width * rect.height / 900).clamp(0, 6000).toInt();
    final clairs = <Offset>[];
    final sombres = <Offset>[];
    for (var i = 0; i < nombre; i++) {
      final p = Offset(hasard.nextDouble() * rect.width, hasard.nextDouble() * rect.height);
      (i.isEven ? clairs : sombres).add(p);
    }
    final pinceau = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.square;
    canvas.drawPoints(PointMode.points, clairs, pinceau..color = Colors.white.withValues(alpha: sombre ? 0.035 : 0.25));
    canvas.drawPoints(PointMode.points, sombres, pinceau..color = AppColors.ink.withValues(alpha: sombre ? 0.10 : 0.035));
  }

  @override
  bool shouldRepaint(_PeintreOrbites ancien) => ancien.sombre != sombre || ancien.centre != centre || ancien.avecTours != avecTours;
}
