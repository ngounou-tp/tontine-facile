import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Entrée en cascade d'un élément d'écran : fondu et léger glissement vers
/// le haut, décalé de [AppMotion.stagger] par rang.
///
/// À réserver aux écrans vus rarement (accueil d'un nouveau compte, succès,
/// tableau de bord d'une boutique) : sur une liste parcourue vingt fois par
/// jour, l'attente deviendrait une gêne. Un seul contrôleur par élément, sans
/// minuterie : l'animation est jouée une fois, au premier affichage.
/// Mouvements réduits : fondu seul.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({required this.index, required this.child, super.key});

  /// Rang dans la cascade ; au-delà de 8, tous arrivent ensemble.
  final int index;
  final Widget child;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  static const _decalage = 12.0;

  late final AnimationController _controleur;
  late final Animation<double> _progression;

  @override
  void initState() {
    super.initState();
    final retard = AppMotion.stagger * math.min(widget.index, 8);
    final total = retard + AppMotion.medium;
    _controleur = AnimationController(vsync: this, duration: total);
    final debut = retard.inMicroseconds / total.inMicroseconds;
    _progression = CurvedAnimation(
      parent: _controleur,
      curve: Interval(debut, 1, curve: AppMotion.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controleur.isDismissed) _controleur.forward();
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduire = MediaQuery.disableAnimationsOf(context);
    return FadeTransition(
      opacity: _progression,
      child: reduire
          ? widget.child
          : AnimatedBuilder(
              animation: _progression,
              builder: (context, enfant) =>
                  Transform.translate(offset: Offset(0, (1 - _progression.value) * _decalage), child: enfant),
              child: widget.child,
            ),
    );
  }
}
