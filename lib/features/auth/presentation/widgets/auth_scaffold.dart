import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/brand_backdrop.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/tontine_logo.dart';
import '../../../onboarding/presentation/pages/onboarding_page.dart' show IllustrationCollecte;

export '../../../../shared/widgets/brand_backdrop.dart' show BadgeIcone, BoutonVerre;

/// Gabarit des écrans d'authentification et d'accueil du compte : un
/// en-tête de marque sombre (dégradé, lueurs, grain) avec la marque, le
/// titre et une phrase, puis une feuille blanche arrondie qui occupe tout le
/// reste de l'écran et porte le formulaire.
///
/// **Tout tient dans l'écran, sans défiler.** L'en-tête s'adapte à la
/// hauteur disponible :
/// - confortable (grand écran) : marque, grand titre, phrase ;
/// - compact (petit écran) : retour et marque sur une ligne, titre plus
///   petit ;
/// - replié (clavier ouvert) : une seule ligne, retour et titre — le
///   formulaire garde la place.
/// La feuille ne défile que si son contenu dépasse malgré tout (clavier
/// ouvert sur un très petit téléphone) : c'est un filet de sécurité, pas la
/// mise en page.
///
/// [pied] (lien secondaire : « Créer un compte », « Se déconnecter »…) est
/// fixé en bas de la feuille, à portée du pouce ; il s'efface quand le
/// clavier est ouvert.
///
/// **Ordinateur et web** (fenêtre large) : écran partagé, comme Stripe ou
/// Linear. À gauche la nuit de la marque raconte le produit ; à droite, sur
/// fond blanc, le formulaire avec son titre, centré à une largeur de
/// lecture. Pas de feuille qui « monte » : ce geste appartient au téléphone.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.titre,
    required this.child,
    this.pied,
    this.sousTitre,
    this.onRetour,
    this.badge,
    super.key,
  });

  final String titre;
  final String? sousTitre;

  /// Contenu de la feuille blanche.
  final Widget child;

  /// Action secondaire fixée en bas de la feuille.
  final Widget? pied;

  /// Clé de la zone de contenu de la feuille (tests : elle ne doit pas
  /// défiler).
  static const cleContenu = ValueKey('auth-feuille');

  /// Affiche un bouton retour en haut à gauche.
  final VoidCallback? onRetour;

  /// Remplace la marque au-dessus du titre (ex. icône d'e-mail).
  final Widget? badge;

  /// En dessous, l'en-tête passe en mode compact.
  static const hauteurConfortable = 720.0;

  @override
  Widget build(BuildContext context) {
    if (context.disposition.aPlusieursColonnes) {
      return _EcranPartage(titre: titre, sousTitre: sousTitre, pied: pied, onRetour: onRetour, badge: badge, child: child);
    }
    final clavier = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Téléphone : la porcelaine de la marque, icônes système foncées.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: BrandBackdrop(
          child: LayoutBuilder(
            builder: (context, contraintes) {
              final densite = clavier
                  ? _Densite.replie
                  : (contraintes.maxHeight < hauteurConfortable ? _Densite.compacte : _Densite.confortable);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SafeArea(
                    bottom: false,
                    child: AnimatedSize(
                      duration: AppMotion.medium,
                      curve: AppMotion.easeOut,
                      alignment: Alignment.topCenter,
                      child: _EnTete(
                        titre: titre,
                        sousTitre: sousTitre,
                        onRetour: onRetour,
                        badge: badge,
                        densite: densite,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _Feuille(compacte: densite != _Densite.confortable, clavier: clavier, pied: pied, child: child),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

enum _Densite { confortable, compacte, replie }

class _EcranPartage extends StatelessWidget {
  const _EcranPartage({
    required this.titre,
    required this.child,
    this.sousTitre,
    this.pied,
    this.onRetour,
    this.badge,
  });

  final String titre;
  final String? sousTitre;
  final Widget child;
  final Widget? pied;
  final VoidCallback? onRetour;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final garanties = [
      (Icons.phone_iphone_rounded, l10n.landingTrustMomo),
      (Icons.lock_clock_outlined, l10n.landingTrustEscrow),
      (Icons.receipt_long_outlined, l10n.landingTrustReceipt),
    ];
    final largeur = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Row(
        children: [
          // Récit de la marque : ce qu'on gagne à se connecter.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: BrandBackdrop(
                borderRadius: BorderRadius.circular(AppSpacing.sheetRadius),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FadeSlideIn(index: 0, child: MarqueSurFondSombre()),
                      const Spacer(),
                      FadeSlideIn(
                        index: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            l10n.landingHeroTitle,
                            style: AppTypography.pageTitle.copyWith(
                              color: AppColors.surface,
                              fontSize: largeur >= AppBreakpoints.large ? 44 : 36,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.3,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Flexible(
                        flex: 4,
                        child: FadeSlideIn(
                          index: 2,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Transform.rotate(angle: -0.03, child: const IllustrationCollecte()),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      FadeSlideIn(
                        index: 3,
                        child: Wrap(
                          spacing: AppSpacing.lg,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final (icone, texte) in garanties)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(icone, size: 18, color: AppColors.accent),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(texte, style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted)),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Le formulaire, sur blanc, à une largeur de lecture.
          SizedBox(
            width: largeur >= AppBreakpoints.large ? 640 : 560,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onRetour != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: onRetour,
                          tooltip: l10n.commonBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                          style: IconButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            side: const BorderSide(color: AppColors.line),
                            fixedSize: const Size(44, 44),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        key: AuthScaffold.cleContenu,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (badge != null) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(20)),
                                    child: badge,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                              ],
                              FadeSlideIn(
                                index: 1,
                                child: Semantics(header: true, child: Text(titre, style: AppTypography.pageTitle)),
                              ),
                              if (sousTitre != null) ...[
                                const SizedBox(height: AppSpacing.xs),
                                FadeSlideIn(
                                  index: 2,
                                  child: Text(sousTitre!, style: AppTypography.body.copyWith(color: AppColors.slate)),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xl),
                              FadeSlideIn(index: 3, child: child),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (pied != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Center(child: FadeSlideIn(index: 5, child: pied!)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feuille extends StatelessWidget {
  const _Feuille({required this.compacte, required this.clavier, required this.child, this.pied});

  final bool compacte;
  final bool clavier;
  final Widget child;
  final Widget? pied;

  @override
  Widget build(BuildContext context) {
    final basSysteme = clavier ? 0.0 : MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      // Feuille blanche sur le papier : une ombre douce vers le haut la
      // détache, comme une page posée sur le carnet.
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.sheetRadius)),
        boxShadow: [BoxShadow(color: Color(0x14101B45), blurRadius: 28, offset: Offset(0, -6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: AuthScaffold.cleContenu,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                compacte ? AppSpacing.md + AppSpacing.xxs : AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.sm + (pied == null || clavier ? basSysteme : 0),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: FadeSlideIn(index: 3, child: child),
                ),
              ),
            ),
          ),
          if (pied != null && !clavier)
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xs + basSysteme),
              child: Center(child: FadeSlideIn(index: 5, child: pied!)),
            ),
        ],
      ),
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete({
    required this.titre,
    required this.densite,
    this.sousTitre,
    this.onRetour,
    this.badge,
  });

  final String titre;
  final String? sousTitre;
  final VoidCallback? onRetour;
  final Widget? badge;
  final _Densite densite;

  @override
  Widget build(BuildContext context) {
    final retour = onRetour == null
        ? null
        : BoutonVerre(icone: Icons.arrow_back_rounded, tooltip: context.l10n.commonBack, onPressed: onRetour!);
    final marque = badge ?? const MarqueSurFondSombre();
    final titreBlanc = AppTypography.pageTitle.copyWith(color: context.encreMarque);
    final phrase = AppTypography.onBrand.copyWith(color: context.encreMarqueDouce);

    final Widget contenu = switch (densite) {
      // Clavier ouvert : une ligne, le titre suffit à savoir où l'on est.
      _Densite.replie => Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
          child: Row(
            children: [
              if (retour != null) ...[retour, const SizedBox(width: AppSpacing.sm)] else const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    titre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.sectionTitle.copyWith(color: context.encreMarque),
                  ),
                ),
              ),
            ],
          ),
        ),
      _Densite.compacte => Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxs, AppSpacing.lg, AppSpacing.md + AppSpacing.xxs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (retour != null) ...[retour, const SizedBox(width: AppSpacing.sm)],
                  Flexible(child: FadeSlideIn(index: 0, child: badge == null ? marque : Transform.scale(scale: 0.75, alignment: Alignment.centerLeft, child: marque))),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              FadeSlideIn(
                index: 1,
                child: Semantics(
                  header: true,
                  child: Text(titre, style: titreBlanc.copyWith(fontSize: 24, height: 30 / 24, letterSpacing: -0.6)),
                ),
              ),
              if (sousTitre != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                FadeSlideIn(
                  index: 2,
                  child: Text(sousTitre!, maxLines: 2, overflow: TextOverflow.ellipsis, style: phrase.copyWith(fontSize: 15, height: 22 / 15)),
                ),
              ],
            ],
          ),
        ),
      _Densite.confortable => Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 48, child: retour == null ? null : Align(alignment: Alignment.centerLeft, child: retour)),
              const SizedBox(height: AppSpacing.sm),
              FadeSlideIn(index: 0, child: marque),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(index: 1, child: Semantics(header: true, child: Text(titre, style: titreBlanc))),
              if (sousTitre != null) ...[
                const SizedBox(height: AppSpacing.xs),
                FadeSlideIn(index: 2, child: Text(sousTitre!, style: phrase)),
              ],
            ],
          ),
        ),
    };

    final reduire = MediaQuery.disableAnimationsOf(context);
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // Le cercle de la marque, en filigrane : la tontine qui tourne.
        if (densite != _Densite.replie)
          Positioned(
            right: -72,
            top: -8,
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduire ? 0 : -0.5, end: 0),
                duration: const Duration(milliseconds: 1200),
                curve: AppMotion.easeOut,
                builder: (context, angle, enfant) => Transform.rotate(angle: angle, child: enfant),
                child: TontineLogo(
                  size: densite == _Densite.compacte ? 200 : 240,
                  activeIndex: 2,
                  backgroundColor: Colors.transparent,
                  pointColor: context.marqueClaire ? AppColors.ink.withValues(alpha: 0.045) : Colors.white.withValues(alpha: 0.10),
                  highlightColor: AppColors.accent.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: contenu)),
      ],
    );
  }
}

/// « ou » entre deux filets : sépare le formulaire des connexions externes.
class SeparateurOu extends StatelessWidget {
  const SeparateurOu({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(context.l10n.commonOr, style: AppTypography.micro),
        ),
        const Expanded(child: Divider(color: AppColors.line)),
      ],
    );
  }
}
