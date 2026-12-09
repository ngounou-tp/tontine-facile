import 'package:flutter/material.dart';

/// Scaffold partagé par les sections principales d'une tontine (Accueil,
/// Membres, Échéancier, Déclarations, Réglages).
///
/// La navigation entre sections n'est plus portée par l'écran : la coque
/// adaptative (`CoqueAdaptative`) pose la barre flottante au téléphone, le
/// rail sur tablette et la barre latérale sur ordinateur et sur le web.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.selectedNavIndex,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    super.key,
  });

  /// Section de l'écran : 0 Accueil, 1 Membres, 2 Échéancier,
  /// 3 Déclarations, 4 Réglages. La coque déduit l'onglet actif de
  /// l'adresse ; ce repère documente l'écran.
  final int selectedNavIndex;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
    );
  }
}
