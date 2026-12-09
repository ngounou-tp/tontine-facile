import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../layout/disposition.dart';

/// Carte standard de l'app. Quand elle est cliquable, elle se tasse
/// légèrement sous le doigt : le retour tactile confirme l'appui avant même
/// la navigation. Le tassement passe par `onHighlightChanged` (et non un
/// simple appui du pointeur) pour ne pas se déclencher quand le doigt fait
/// défiler la liste.
///
/// À la souris (web, ordinateur), une carte cliquable se soulève d'un cran
/// au survol (ombre plus diffuse, filet indigo très léger) : on sait ce qui
/// réagit avant de cliquer. Au doigt, rien de tel : l'appui suffit.
class AppCard extends StatefulWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  var _enfonce = false;
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    final reduireAnimations = MediaQuery.disableAnimationsOf(context);
    final shape = widget.borderColor == null
        ? null
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            side: BorderSide(color: widget.borderColor!, width: widget.borderWidth),
          );
    final contenu = Padding(padding: widget.padding, child: widget.child);
    final souleve = _survol && widget.onTap != null && pointeurPrecis;

    final carte = AnimatedScale(
      scale: _enfonce && !reduireAnimations ? 0.985 : 1,
      duration: AppMotion.press,
      curve: AppMotion.easeOut,
      child: Card(
        color: widget.color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: widget.onTap == null
            ? contenu
            : InkWell(
                onTap: widget.onTap,
                onHighlightChanged: (valeur) => setState(() => _enfonce = valeur),
                onHover: pointeurPrecis ? (valeur) => setState(() => _survol = valeur) : null,
                child: contenu,
              ),
      ),
    );
    if (!pointeurPrecis || widget.onTap == null) return carte;
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.easeOut,
      transform: Matrix4.translationValues(0, souleve && !reduireAnimations ? -2 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        boxShadow: souleve ? AppShadows.hover : const [],
      ),
      child: carte,
    );
  }
}
