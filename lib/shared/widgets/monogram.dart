import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Initiales d'un nom (« Électro Akwa » → « ÉA ») dans un carré arrondi :
/// l'identité visuelle d'une boutique tant qu'elle n'a pas de logo. Sans
/// nom, affiche [iconeParDefaut].
class Monogram extends StatelessWidget {
  const Monogram({
    required this.nom,
    this.size = 48,
    this.background = AppColors.accent,
    this.foreground = AppColors.ink,
    this.iconeParDefaut = Icons.storefront_outlined,
    super.key,
  });

  final String nom;
  final double size;
  final Color background;
  final Color foreground;
  final IconData iconeParDefaut;

  static String initiales(String nom) {
    final mots = nom.trim().split(RegExp(r'\s+')).where((mot) => mot.isNotEmpty).toList();
    if (mots.isEmpty) return '';
    final premieres = mots.take(2).map((mot) => String.fromCharCode(mot.runes.first));
    return premieres.join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final texte = initiales(nom);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.28)),
        child: texte.isEmpty
            ? Icon(iconeParDefaut, color: foreground, size: size * 0.5)
            : Text(
                texte,
                style: AppTypography.sectionTitle.copyWith(
                  color: foreground,
                  fontSize: size * 0.38,
                  height: 1,
                  letterSpacing: 0,
                ),
              ),
      ),
    );
  }
}
