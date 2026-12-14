import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme.dart';

/// Horloge unique du fond animé, posée à la racine de l'app : toutes les
/// pages lisent le même temps, le fond ne « saute » donc pas d'un écran à
/// l'autre pendant une transition.
///
/// Un tour complet dure [AppAurora.cycle] (lent, apaisant : une app
/// d'argent doit inspirer le calme). Le temps n'avance qu'environ 24 fois
/// par seconde — largement assez pour un mouvement aussi lent, et deux fois
/// moins de peinture qu'à 60 i/s. Mouvements réduits : le fond reste fixe.
class AuroraHorloge extends StatefulWidget {
  const AuroraHorloge({required this.child, super.key});

  final Widget child;

  /// Temps du fond (0 → 1, en boucle), ou `null` hors d'une horloge (tests,
  /// widgets isolés) : le fond est alors fixe.
  static ValueListenable<double>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AuroraTemps>()?.temps;

  @override
  State<AuroraHorloge> createState() => _AuroraHorlogeState();
}

class _AuroraHorlogeState extends State<AuroraHorloge> with SingleTickerProviderStateMixin {
  static const _pas = Duration(microseconds: 1000000 ~/ 24);

  final _temps = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_avancer);
  var _dernierPas = -1;

  void _avancer(Duration ecoule) {
    final pas = ecoule.inMicroseconds ~/ _pas.inMicroseconds;
    if (pas == _dernierPas) return;
    _dernierPas = pas;
    final cycle = AppAurora.cycle.inMicroseconds;
    _temps.value = (ecoule.inMicroseconds % cycle) / cycle;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduire = MediaQuery.disableAnimationsOf(context);
    if (reduire && _ticker.isActive) _ticker.stop();
    if (!reduire && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _temps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuroraTemps(temps: _temps, child: widget.child);
}

class _AuroraTemps extends InheritedWidget {
  const _AuroraTemps({required this.temps, required super.child});

  final ValueListenable<double> temps;

  @override
  bool updateShouldNotify(_AuroraTemps oldWidget) => temps != oldWidget.temps;
}

/// Fond en dégradé animé : un dégradé de base et quelques nappes de
/// couleur floues qui dérivent lentement, puis un grain très fin. Le grain
/// est peint une seule fois sur sa propre couche ; seules les nappes se
/// repeignent.
class AuroraFond extends StatelessWidget {
  const AuroraFond({this.palette = AppAurora.clair, this.child, super.key});

  final AuroraPalette palette;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // Palette unie (pages de l'app connectée) : une simple couleur, rien à
    // repeindre à chaque image.
    if (palette.nappes.isEmpty && palette.grainClair == 0 && palette.grainSombre == 0) {
      return ColoredBox(color: palette.base.first, child: child ?? const SizedBox.expand());
    }
    final temps = AuroraHorloge.of(context) ?? const _TempsFixe();
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: CustomPaint(painter: _PeintreAurora(temps, palette))),
                RepaintBoundary(child: CustomPaint(painter: _Grain(palette.grainClair, palette.grainSombre))),
              ],
            ),
          ),
        ),
        ?child,
      ],
    );
  }
}

class _TempsFixe implements ValueListenable<double> {
  const _TempsFixe();

  @override
  double get value => 0;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

class _PeintreAurora extends CustomPainter {
  _PeintreAurora(this.temps, this.palette) : super(repaint: temps);

  final ValueListenable<double> temps;
  final AuroraPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final cadre = Offset.zero & size;
    // Les nappes débordent largement du cadre : sans ce découpage, celles
    // d'un en-tête teintent le contenu de la page en dessous.
    canvas.clipRect(cadre);
    canvas.drawRect(
      cadre,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.base,
        ).createShader(cadre),
    );
    final angle = 2 * math.pi * temps.value;
    final cote = size.longestSide;
    final pinceau = Paint();
    for (final nappe in palette.nappes) {
      // Trajectoire de Lissajous : fréquences entières, la boucle se
      // referme sans à-coup.
      final x = nappe.ancre.x + nappe.amplitude * math.sin(angle * nappe.frequenceX + nappe.phase);
      final y = nappe.ancre.y + nappe.amplitude * math.cos(angle * nappe.frequenceY + nappe.phase);
      final centre = Offset((x + 1) / 2 * size.width, (y + 1) / 2 * size.height);
      final rayon = cote * nappe.rayon;
      pinceau.shader = RadialGradient(
        colors: [nappe.couleur, nappe.couleur.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: centre, radius: rayon));
      canvas.drawCircle(centre, rayon, pinceau);
    }
  }

  @override
  bool shouldRepaint(_PeintreAurora oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.temps != temps;
}

/// Grain fixe (graine constante) : le même à chaque affichage.
class _Grain extends CustomPainter {
  const _Grain(this.alphaClair, this.alphaSombre);

  final double alphaClair;
  final double alphaSombre;

  @override
  void paint(Canvas canvas, Size size) {
    final hasard = math.Random(7);
    final clairs = <Offset>[];
    final sombres = <Offset>[];
    final nombre = (size.width * size.height / 70).round().clamp(0, 12000);
    for (var i = 0; i < nombre; i++) {
      final point = Offset(hasard.nextDouble() * size.width, hasard.nextDouble() * size.height);
      (i.isEven ? clairs : sombres).add(point);
    }
    final pinceau = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.square;
    if (alphaClair > 0) {
      canvas.drawPoints(PointMode.points, clairs, pinceau..color = Colors.white.withValues(alpha: alphaClair));
    }
    if (alphaSombre > 0) {
      canvas.drawPoints(PointMode.points, sombres, pinceau..color = Colors.black.withValues(alpha: alphaSombre));
    }
  }

  @override
  bool shouldRepaint(_Grain oldDelegate) =>
      oldDelegate.alphaClair != alphaClair || oldDelegate.alphaSombre != alphaSombre;
}

/// Transition de page qui pose le fond animé derrière chaque écran : les
/// pages restent opaques (pas de superposition pendant un glissement) et
/// partagent la même horloge (pas de saut de couleur d'une page à l'autre).
class AuroraPageTransitionsBuilder extends PageTransitionsBuilder {
  const AuroraPageTransitionsBuilder(this.interne);

  final PageTransitionsBuilder interne;

  @override
  Duration get transitionDuration => interne.transitionDuration;

  @override
  Duration get reverseTransitionDuration => interne.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => interne.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      interne.buildTransitions(route, context, animation, secondaryAnimation, AuroraFond(child: child));
}

/// Transition des grands écrans (web, ordinateur) : la page arrive en
/// fondu en montant de 8 px, comme dans Linear ou Stripe. Pas de glissement
/// latéral, qui évoque le téléphone et paraît lent sur un grand écran.
class FonduPageTransitionsBuilder extends PageTransitionsBuilder {
  const FonduPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.medium;

  @override
  Duration get reverseTransitionDuration => AppMotion.fast;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final courbe = CurvedAnimation(parent: animation, curve: AppMotion.easeOut);
    if (MediaQuery.disableAnimationsOf(context)) return FadeTransition(opacity: courbe, child: child);
    return FadeTransition(
      opacity: courbe,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.012), end: Offset.zero).animate(courbe),
        child: child,
      ),
    );
  }
}

/// Fond d'un en-tête (`AppBar.flexibleSpace`) : le crème de la page, pour
/// que le titre se lise comme le haut d'une feuille (grands titres iOS,
/// barre d'application Material 3), et non comme un bandeau posé dessus.
class AuroraEnTete extends StatelessWidget {
  const AuroraEnTete({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(color: AppColors.canvas);
}

/// Remplissage d'un bouton plein : un dégradé dont l'orientation tourne
/// lentement avec l'horloge du fond — un reflet qui glisse sur le bouton.
/// Délavé quand le bouton est désactivé.
class FondBoutonAnime extends StatelessWidget {
  const FondBoutonAnime({required this.couleurs, this.desactive = false, this.child, super.key});

  final List<Color> couleurs;
  final bool desactive;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final temps = AuroraHorloge.of(context) ?? const _TempsFixe();
    return Opacity(
      opacity: desactive ? 0.45 : 1,
      child: CustomPaint(painter: _PeintreBouton(temps, couleurs), child: child),
    );
  }
}

class _PeintreBouton extends CustomPainter {
  _PeintreBouton(this.temps, this.couleurs) : super(repaint: temps);

  final ValueListenable<double> temps;
  final List<Color> couleurs;

  @override
  void paint(Canvas canvas, Size size) {
    // Deux tours de reflet par cycle du fond ; départ en haut à gauche.
    final angle = 4 * math.pi * temps.value - 3 * math.pi / 4;
    final debut = Alignment(math.cos(angle), math.sin(angle));
    final cadre = Offset.zero & size;
    canvas.drawRect(
      cadre,
      Paint()..shader = LinearGradient(begin: debut, end: -debut, colors: couleurs).createShader(cadre),
    );
  }

  @override
  bool shouldRepaint(_PeintreBouton oldDelegate) =>
      oldDelegate.temps != temps || oldDelegate.couleurs != couleurs;
}
