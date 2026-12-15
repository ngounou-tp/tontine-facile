import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../shared/widgets/aurora.dart';

/// Palette : un bleu nuit profond pour la confiance, un indigo royal pour
/// l'action, un safran chaud pour l'argent qui circule, posés sur un papier
/// crème (le carnet de tontine) : des surfaces chaudes, un texte froid.
abstract final class AppColors {
  /// Texte principal et fonds sombres.
  static const ink = Color(0xFF101B45);

  /// Le plus profond du dégradé des écrans de marque (accueil, connexion).
  static const inkDeep = Color(0xFF070E2B);
  static const slate = Color(0xFF586079);
  /// Fond de toutes les pages : crème chaud, comme le papier d'un carnet.
  static const canvas = Color(0xFFF5F2EA);

  /// Champ de recherche, contrôle segmenté, piste d'une jauge : un cran
  /// plus soutenu que [canvas].
  static const sand = Color(0xFFEAE5D9);

  /// Fond d'un champ de saisie posé sur une carte blanche.
  static const field = Color(0xFFFBF9F4);

  /// Barre d'onglets Android (Material 3) : un gris chaud sous le contenu.
  static const navBar = Color(0xFFEFEBE1);

  /// Pilule de l'onglet actif (Android) et fond d'un filtre choisi.
  static const accentPale = Color(0xFFFCE3B9);
  static const surface = Color(0xFFFFFFFF);

  /// Action principale.
  static const indigo = Color(0xFF3148C4);

  /// Reflet du dégradé principal : jamais seul, jamais en texte.
  static const indigoBright = Color(0xFF4F69E6);

  /// Fond teinté d'un élément indigo (icône, sélection, aperçu).
  static const indigoSoft = Color(0xFFEBEEFC);
  static const success = Color(0xFF1E8A5A);
  static const warning = Color(0xFFC98A16);

  /// Safran : l'argent, le tour gagnant, le point de la cagnotte. Avec
  /// parcimonie — un seul élément safran par écran.
  static const accent = Color(0xFFF2B13E);
  static const accentSoft = Color(0xFFFDF3DE);
  static const danger = Color(0xFFC2412D);
  static const line = Color(0xFFE8E2D5);

  /// Texte posé sur un fond teinté `warning` : l'ambre de [warning] seul
  /// tombe sous 3:1 de contraste en 12 px, illisible au soleil.
  static const warningInk = Color(0xFF8A5A00);

  /// Texte secondaire sur les cartes foncées ([ink]) : blanc à 72 %, assez
  /// lisible sans concurrencer le chiffre principal.
  static const onInkMuted = Color(0xB8FFFFFF);

  /// Repères des opérateurs Mobile Money : une pastille de leur couleur aide
  /// à reconnaître d'un coup d'œil le compte choisi. Jamais de logo, jamais
  /// en fond d'un grand élément.
  static const operatorMtn = Color(0xFFFFCB05);
  static const operatorOrange = Color(0xFFFF7900);

  /// Séries des graphiques d'encaissement : dans l'application / hors
  /// application. Paire validée (bande de luminosité, séparation pour les
  /// daltonismes) ; l'ambre est sous 3:1 sur blanc, d'où légende et
  /// tableau des valeurs toujours affichés avec le graphique.
  static const serieApplication = indigo;
  static const serieHorsApplication = Color(0xFFE39A2C);

  /// Teintes des avatars à initiales : sourdes et assez foncées pour que les
  /// initiales restent lisibles sur leur propre fond teinté à 14 %.
  static const avatarPalette = [
    indigo,
    success,
    warningInk,
    danger,
    Color(0xFF6B3FA0),
    Color(0xFF1F6F8B),
  ];
}

/// Dégradés de marque. Toujours sur un grand fond ou un bouton principal,
/// jamais sur du texte.
abstract final class AppGradients {
  /// Fond des écrans de marque : nuit profonde vers indigo, en diagonale.
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.inkDeep, AppColors.ink, Color(0xFF1C2C7C)],
    stops: [0, 0.5, 1],
  );

  /// Lueur safran en haut à droite : le « soleil levant » de la marque.
  static final glowWarm = RadialGradient(
    center: const Alignment(1.1, -1.0),
    radius: 0.9,
    colors: [AppColors.accent.withValues(alpha: 0.30), AppColors.accent.withValues(alpha: 0)],
  );

  /// Lueur indigo en bas à gauche, pour la profondeur.
  static final glowCool = RadialGradient(
    center: const Alignment(-1.0, 0.9),
    radius: 1.0,
    colors: [AppColors.indigoBright.withValues(alpha: 0.42), AppColors.indigoBright.withValues(alpha: 0)],
  );

  /// Bouton principal : un reflet clair en haut à gauche, comme une
  /// lumière venue d'en haut.
  static const primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.indigoBright, AppColors.indigo],
  );

  /// Bouton safran (action principale sur fond sombre).
  static const accent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF8C866), AppColors.accent],
  );
}

/// Une nappe de couleur floue du fond animé : elle dérive autour de son
/// [ancre] (coordonnées d'alignement, -1 → 1) sur une courbe de Lissajous.
class AuroraNappe {
  const AuroraNappe({
    required this.couleur,
    required this.ancre,
    required this.rayon,
    this.amplitude = 0.3,
    this.frequenceX = 1,
    this.frequenceY = 1,
    this.phase = 0,
  });

  final Color couleur;
  final Alignment ancre;

  /// Rayon, en fraction du plus grand côté de la surface.
  final double rayon;
  final double amplitude;
  final int frequenceX;
  final int frequenceY;
  final double phase;
}

class AuroraPalette {
  const AuroraPalette({required this.base, required this.nappes, this.grainClair = 0, this.grainSombre = 0.025});

  /// Dégradé de fond, du haut-gauche au bas-droit.
  final List<Color> base;
  final List<AuroraNappe> nappes;
  final double grainClair;
  final double grainSombre;
}

/// Fond animé de l'app : un dégradé vivant mais lent (un tour en
/// [cycle]), en deux ambiances.
abstract final class AppAurora {
  static const cycle = Duration(seconds: 30);

  /// Fond de toutes les pages de l'app connectée : le crème uni du carnet.
  /// Rien ne bouge derrière l'argent : le calme inspire la confiance ; la
  /// matière vient des cartes nuit quadrillées ([CarteNuit]).
  static const clair = AuroraPalette(base: [AppColors.canvas, AppColors.canvas], nappes: [], grainSombre: 0);

  /// Écrans de marque et en-têtes : nuit profonde, lueurs indigo, safran
  /// et bleu canard qui passent lentement.
  static const sombre = AuroraPalette(
    base: [AppColors.inkDeep, AppColors.ink, Color(0xFF1C2C7C)],
    nappes: [
      AuroraNappe(couleur: Color(0x734F69E6), ancre: Alignment(-1.0, 0.9), rayon: 0.8, amplitude: 0.35),
      AuroraNappe(couleur: Color(0x47F2B13E), ancre: Alignment(1.1, -1.0), rayon: 0.65, amplitude: 0.3, frequenceX: 2, phase: 2.2),
      AuroraNappe(couleur: Color(0x4D1E7F93), ancre: Alignment(0.8, 0.7), rayon: 0.6, amplitude: 0.3, frequenceY: 2, phase: 4.0),
    ],
    grainClair: 0.035,
    grainSombre: 0.05,
  );

  /// En-têtes : une bande étroite, où le safran virerait au gris sur le
  /// bleu nuit ; seulement de l'indigo et du bleu canard, plus serrés.
  static const entete = AuroraPalette(
    base: [AppColors.inkDeep, AppColors.ink, Color(0xFF1C2C7C)],
    nappes: [
      AuroraNappe(couleur: Color(0x804F69E6), ancre: Alignment(-0.6, 0.0), rayon: 0.45, amplitude: 0.6),
      AuroraNappe(couleur: Color(0x591E7F93), ancre: Alignment(0.7, 0.0), rayon: 0.4, amplitude: 0.5, frequenceX: 2, phase: 2.4),
    ],
    grainClair: 0.035,
    grainSombre: 0.05,
  );

  /// Remplissage animé du bouton principal : le reflet tourne lentement.
  static const boutonPrincipal = [AppColors.indigoBright, AppColors.indigo, Color(0xFF2A3AA6)];

  /// Remplissage animé du bouton safran.
  static const boutonSafran = [Color(0xFFF8C866), AppColors.accent, Color(0xFFE39A2C)];
}

/// Ombres teintées : une seule source de lumière, en haut. Jamais de noir
/// pur, qui salit le blanc des cartes.
abstract final class AppShadows {
  /// Carte posée sur le fond clair.
  static const soft = [
    BoxShadow(color: Color(0x0F101B45), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0A101B45), blurRadius: 4, offset: Offset(0, 1)),
  ];

  /// Élément flottant sur un fond de marque (illustrations).
  static const floating = [
    BoxShadow(color: Color(0x5207102E), blurRadius: 40, offset: Offset(0, 20)),
  ];

  /// Halo coloré sous le bouton principal.
  static final primary = [
    BoxShadow(color: AppColors.indigo.withValues(alpha: 0.32), blurRadius: 18, offset: const Offset(0, 8)),
  ];

  /// Carte survolée à la souris (web, ordinateur) : elle se soulève un peu.
  static const hover = [
    BoxShadow(color: Color(0x1A101B45), blurRadius: 32, offset: Offset(0, 14)),
    BoxShadow(color: Color(0x0D101B45), blurRadius: 6, offset: Offset(0, 2)),
  ];

  /// Barre de navigation flottante (téléphone).
  static const navigation = [
    BoxShadow(color: Color(0x2407102E), blurRadius: 30, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x1407102E), blurRadius: 6, offset: Offset(0, 2)),
  ];
}

/// Seuils de largeur (Material 3 « window size classes ») : la même app se
/// compose en une colonne au téléphone, avec un rail sur tablette, avec une
/// barre latérale et plusieurs colonnes sur ordinateur et sur le web.
abstract final class AppBreakpoints {
  /// En dessous : téléphone (une colonne, barre de navigation en bas).
  static const medium = 600.0;

  /// À partir d'ici : rail de navigation, grilles à deux colonnes.
  static const expanded = 1024.0;

  /// À partir d'ici : barre latérale complète, tableaux de bord en 3 colonnes.
  static const large = 1440.0;
}

/// Mesures de mise en page des grands écrans.
abstract final class AppLayout {
  /// Barre latérale (ordinateur, web).
  static const sidebarWidth = 264.0;

  /// Rail de navigation (tablette).
  static const railWidth = 88.0;

  /// Largeur maximale d'un tableau de bord ou d'une liste.
  static const contentMax = 1240.0;

  /// Colonne de lecture (détail, formulaire long) : ~70 caractères.
  static const readingMax = 760.0;

  /// Formulaire court (connexion, saisie d'un montant).
  static const formMax = 480.0;

  /// Panneau latéral (détail à droite d'une liste, récapitulatif de paiement).
  static const panelWidth = 420.0;
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const cardRadius = 20.0;
  static const controlRadius = 14.0;

  /// Feuille blanche posée sur un fond de marque (haut arrondi).
  static const sheetRadius = 32.0;
}

/// Courbes et durées de toutes les animations de l'app. Une animation d'UI
/// reste sous 300 ms : au-delà, l'interface paraît lente. Jamais de
/// `Curves.easeIn` sur une entrée : il démarre lentement, pile au moment où
/// l'œil regarde.
abstract final class AppMotion {
  /// Sortie franche pour l'UI : réagit tout de suite, se pose en douceur.
  static const easeOut = Cubic(0.23, 1, 0.32, 1);

  /// Déplacement d'un élément déjà à l'écran.
  static const easeInOut = Cubic(0.77, 0, 0.175, 1);

  /// Panneau ou feuille qui glisse depuis un bord (courbe des tiroirs iOS).
  static const drawer = Cubic(0.32, 0.72, 0, 1);

  /// Retour au repos après un appui (bouton, carte).
  static const press = Duration(milliseconds: 120);

  /// Apparition/disparition d'un petit élément (pastille, compteur).
  static const fast = Duration(milliseconds: 180);

  /// Changement de contenu d'une carte ou d'une section.
  static const medium = Duration(milliseconds: 260);

  /// Remplissage d'une jauge : plus long, car il raconte une progression.
  static const progress = Duration(milliseconds: 700);

  /// Échelle d'un élément pressé : assez pour être senti, pas pour être vu.
  static const pressedScale = 0.97;

  /// Décalage entre deux éléments d'une entrée en cascade : assez pour
  /// guider l'œil de haut en bas, trop court pour faire attendre.
  static const stagger = Duration(milliseconds: 45);

  /// Un tour complet du chargeur (12 points, un tous les 100 ms) : vitesse
  /// constante, comme une aiguille — un chargeur ne doit pas « hésiter ».
  static const chargeur = Duration(milliseconds: 1200);

  /// Mouvements réduits : le tour passe d'un point au suivant, sans
  /// glissement ni grossissement, assez lentement pour ne pas clignoter.
  static const chargeurReduit = Duration(milliseconds: 6000);
}

abstract final class AppTypography {
  /// Plus Jakarta Sans (licence OFL, `assets/fonts/OFL.txt`) partout :
  /// géométrique et chaleureuse, très lisible sur les petits Android.
  static const famille = 'PlusJakartaSans';

  /// Chiffres à chasse fixe : les montants ne « dansent » pas quand ils
  /// changent et s'alignent en colonne dans les listes.
  static const _tabular = [FontFeature.tabularFigures()];

  /// H1 (32 px, gras) : titres des écrans de marque (accueil, connexion).
  static const pageTitle = TextStyle(fontFamily: famille, fontSize: 32, fontWeight: FontWeight.w700, height: 38 / 32, letterSpacing: -0.9, color: AppColors.ink);
  static const amountXl = TextStyle(fontFamily: famille, fontSize: 34, fontWeight: FontWeight.w700, height: 40 / 34, letterSpacing: -1.0, color: AppColors.ink, fontFeatures: _tabular);
  static const screenTitle = TextStyle(fontFamily: famille, fontSize: 24, fontWeight: FontWeight.w700, height: 30 / 24, letterSpacing: -0.6, color: AppColors.ink);

  /// Titre de section à l'intérieur d'un écran (« Tour en cours »,
  /// « Membres actifs ») : plus discret que [screenTitle], qui reste réservé
  /// au titre principal.
  static const sectionTitle = TextStyle(fontFamily: famille, fontSize: 18, fontWeight: FontWeight.w700, height: 24 / 18, letterSpacing: -0.3, color: AppColors.ink);
  static const amount = TextStyle(fontFamily: famille, fontSize: 20, fontWeight: FontWeight.w600, height: 28 / 20, color: AppColors.ink, fontFeatures: _tabular);

  /// Montant dans une ligne de liste : même corps que [body], chiffres
  /// tabulaires et graisse marquée pour se lire en premier.
  static const amountInline = TextStyle(fontFamily: famille, fontSize: 16, fontWeight: FontWeight.w600, height: 24 / 16, color: AppColors.ink, fontFeatures: _tabular);
  static const body = TextStyle(fontFamily: famille, fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16, color: AppColors.ink);

  /// Texte d'un écran de marque, sur fond sombre.
  static const onBrand = TextStyle(fontFamily: famille, fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16, color: AppColors.onInkMuted);
  static const bodyStrong = TextStyle(fontFamily: famille, fontSize: 16, fontWeight: FontWeight.w600, height: 24 / 16, color: AppColors.ink);
  static const secondary = TextStyle(fontFamily: famille, fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14, color: AppColors.slate);
  /// Libellé d'un champ de formulaire, posé au-dessus de la saisie.
  static const label = TextStyle(fontFamily: famille, fontSize: 14, fontWeight: FontWeight.w600, height: 20 / 14, color: AppColors.ink);
  static const micro = TextStyle(fontFamily: famille, fontSize: 12, fontWeight: FontWeight.w600, height: 16 / 12, color: AppColors.slate);

  /// Sur-titre en capitales (« TOUR 3 · EN COURS ») : l'espacement élargi
  /// compense la lecture plus difficile des capitales.
  /// Libellé des boutons pleins et cerclés ; [boutonTexte] des boutons texte.
  /// Web : un cran plus petit (la mise à l'échelle des textes s'y ajoute).
  static const boutonLibelle = TextStyle(fontFamily: famille, fontSize: kIsWeb ? 14.5 : 15, fontWeight: FontWeight.w700, height: 20 / 15);
  static const boutonTexte = TextStyle(fontFamily: famille, fontSize: kIsWeb ? 13.5 : 14, fontWeight: FontWeight.w700, height: 20 / 14);

  static const overline = TextStyle(fontFamily: famille, fontSize: 12, fontWeight: FontWeight.w700, height: 16 / 12, letterSpacing: 0.9, color: AppColors.slate);
}

abstract final class AppTheme {
  static const _margeBouton = kIsWeb
      ? EdgeInsets.symmetric(horizontal: AppSpacing.md + AppSpacing.xxs, vertical: AppSpacing.xs)
      : EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs);

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      // Les pages sont transparentes : le fond animé ([AuroraFond]) est posé
      // derrière chacune par la transition de page (voir plus bas).
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.indigo,
        brightness: Brightness.light,
        surface: AppColors.surface,
      ).copyWith(
        primary: AppColors.indigo,
        onPrimary: AppColors.surface,
        secondary: AppColors.accent,
        onSurface: AppColors.ink,
      ),
      // En-tête : le crème de la page, texte nuit (iOS : haut de feuille ;
      // Material 3 : barre d'application claire). Les liens d'en-tête
      // (« ‹ Accueil », « Inviter ») sont indigo.
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.ink),
        actionsIconTheme: IconThemeData(color: AppColors.ink),
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontFamily: AppTypography.famille,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      // Onglets sous l'en-tête clair : indigo souligné (Material 3).
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.indigo,
        unselectedLabelColor: AppColors.slate,
        indicatorColor: AppColors.indigo,
        dividerColor: AppColors.line,
        labelStyle: TextStyle(fontFamily: AppTypography.famille, fontSize: 15, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontFamily: AppTypography.famille, fontSize: 15, fontWeight: FontWeight.w500),
      ),
      textTheme: base.textTheme.apply(fontFamily: AppTypography.famille).copyWith(
        headlineMedium: const TextStyle(color: AppColors.ink, fontFamily: AppTypography.famille, fontSize: 28, fontWeight: FontWeight.w600, height: 1.1),
        titleLarge: const TextStyle(color: AppColors.ink, fontFamily: AppTypography.famille, fontSize: 20, fontWeight: FontWeight.w600),
        bodyLarge: const TextStyle(color: AppColors.ink, fontSize: 16, height: 1.4),
        bodyMedium: const TextStyle(color: AppColors.slate, fontSize: 14, height: 1.35),
      ),
      // Barre d'onglets Material 3 (Android) : gris chaud, pilule safran
      // pâle sous l'onglet actif, libellés toujours visibles.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBar,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        indicatorColor: AppColors.accentPale,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (etats) => IconThemeData(color: etats.contains(WidgetState.selected) ? AppColors.ink : AppColors.slate, size: 24),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (etats) => TextStyle(
            fontFamily: AppTypography.famille,
            fontSize: 12,
            color: etats.contains(WidgetState.selected) ? AppColors.ink : AppColors.slate,
            fontWeight: etats.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
      // Libellés de bouton sur une ligne : 15 px (14 pour les boutons texte),
      // marges latérales resserrées sur le web où les boutons côtoient
      // tableaux et filtres.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          padding: _margeBouton,
          textStyle: AppTypography.boutonLibelle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          padding: _margeBouton,
          side: const BorderSide(color: AppColors.line, width: 1.5),
          textStyle: AppTypography.boutonLibelle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.indigo,
          shape: const StadiumBorder(),
          padding: kIsWeb ? const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs) : null,
          textStyle: AppTypography.boutonTexte,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.cardRadius), side: const BorderSide(color: AppColors.line)),
      ),
      // Toasts flottants, au-dessus de la barre de navigation : un SnackBar
      // collé au bord masque les onglets et paraît « système ».
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(fontFamily: AppTypography.famille, fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.surface),
        actionTextColor: AppColors.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius)),
        insetPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.lg))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.lg)),
        titleTextStyle: AppTypography.sectionTitle,
        contentTextStyle: AppTypography.secondary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.indigo,
        linearTrackColor: AppColors.sand,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
      // Transition « iOS » sur iOS, transition Android moderne (glissement +
      // fondu, comme les apps Google récentes) ailleurs : la page arrive d'où
      // l'œil l'attend, au lieu d'un zoom générique.
      //
      // Chaque page reçoit son fond animé ici : elle reste opaque pendant la
      // transition, et toutes partagent la même horloge (aucun saut).
      //
      // Android : retour prédictif (Android 14+, l'écran précédent se dévoile
      // sous le geste). Web et ordinateur : fondu court, sans glissement.
      pageTransitionsTheme: kIsWeb
          ? PageTransitionsTheme(
              builders: {
                for (final plateforme in TargetPlatform.values)
                  plateforme: AuroraPageTransitionsBuilder(FonduPageTransitionsBuilder()),
              },
            )
          : const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: AuroraPageTransitionsBuilder(PredictiveBackPageTransitionsBuilder()),
                TargetPlatform.iOS: AuroraPageTransitionsBuilder(CupertinoPageTransitionsBuilder()),
                TargetPlatform.windows: AuroraPageTransitionsBuilder(FonduPageTransitionsBuilder()),
                TargetPlatform.macOS: AuroraPageTransitionsBuilder(FonduPageTransitionsBuilder()),
                TargetPlatform.linux: AuroraPageTransitionsBuilder(FonduPageTransitionsBuilder()),
                TargetPlatform.fuchsia: AuroraPageTransitionsBuilder(FadeForwardsPageTransitionsBuilder()),
              },
            ),
      // Infobulles (survol à la souris) : sobres, à la typographie de l'app.
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppSpacing.xs)),
        textStyle: const TextStyle(fontFamily: AppTypography.famille, fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.surface),
      ),
      // Barres de défilement fines et discrètes sur ordinateur.
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStatePropertyAll(AppColors.slate.withValues(alpha: 0.35)),
      ),
      // Champs « remplis » : un fond teinté sans bordure au repos, une
      // bordure indigo nette au focus — l'œil voit tout de suite où il écrit.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 16),
        prefixIconColor: AppColors.slate,
        suffixIconColor: AppColors.slate,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius), borderSide: const BorderSide(color: AppColors.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius), borderSide: const BorderSide(color: AppColors.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius), borderSide: const BorderSide(color: AppColors.indigo, width: 1.6)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius), borderSide: const BorderSide(color: AppColors.danger)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius), borderSide: const BorderSide(color: AppColors.danger, width: 1.6)),
        hintStyle: const TextStyle(color: AppColors.slate, fontFamily: AppTypography.famille, fontSize: 15),
        labelStyle: const TextStyle(color: AppColors.slate, fontFamily: AppTypography.famille, fontSize: 15, fontWeight: FontWeight.w500),
        floatingLabelStyle: const TextStyle(color: AppColors.indigo, fontFamily: AppTypography.famille, fontSize: 15, fontWeight: FontWeight.w600),
        errorStyle: const TextStyle(color: AppColors.danger, fontFamily: AppTypography.famille, fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}