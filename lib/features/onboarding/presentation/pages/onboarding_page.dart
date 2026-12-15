import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/brand_backdrop.dart';
import '../../../../shared/widgets/member_avatar.dart';
import '../../../../shared/widgets/tontine_logo.dart';
import '../../application/onboarding_provider.dart';

/// Découverte de l'app au tout premier lancement : trois écrans qui
/// montrent, avec les vrais composants de l'app, ce qu'elle fait pour la
/// tontine — le cercle des tours, la collecte suivie au franc près, et les
/// déclarations de paiement validées par l'administratrice.
///
/// Mise en page : les illustrations flottent sur le fond de marque (on les
/// fait glisser du doigt), le texte et les actions vivent dans une feuille
/// blanche fixe en bas, à portée du pouce. Le texte change en fondu.
///
/// Affiché une seule fois par appareil (voir [onboardingVuProvider]) ;
/// « Passer » mène directement à la connexion.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _Etape {
  const _Etape({required this.titre, required this.texte, required this.illustration});

  final String Function(AppLocalizations l10n) titre;
  final String Function(AppLocalizations l10n) texte;
  final Widget illustration;
}

final _etapes = [
  _Etape(
    titre: (l10n) => l10n.onboarding1Title,
    texte: (l10n) => l10n.onboarding1Text(AppConstants.appName),
    illustration: const IllustrationCercle(),
  ),
  _Etape(
    titre: (l10n) => l10n.onboarding2Title,
    texte: (l10n) => l10n.onboarding2Text,
    illustration: const IllustrationCollecte(),
  ),
  _Etape(
    titre: (l10n) => l10n.onboarding3Title,
    texte: (l10n) => l10n.onboarding3Text,
    illustration: const IllustrationDeclaration(),
  ),
];

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pages = PageController();
  var _page = 0;

  bool get _derniere => _page == _etapes.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _terminer(String destination) async {
    HapticFeedback.selectionClick();
    await ref.read(onboardingVuProvider.notifier).terminer();
    if (mounted) context.go(destination);
  }

  void _suivant() {
    if (_derniere) {
      _terminer(AppRouter.connexionPath);
      return;
    }
    final reduireAnimations = MediaQuery.disableAnimationsOf(context);
    if (reduireAnimations) {
      _pages.jumpToPage(_page + 1);
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 420), curve: AppMotion.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final clair = BrandBackdrop.estClair(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: clair ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: clair ? AppColors.canvas : AppColors.inkDeep,
        body: BrandBackdrop(
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, 0),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Align(alignment: Alignment.centerLeft, child: MarqueSurFondSombre()),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      // Masqué sur la dernière page, où le bouton principal
                      // fait déjà terminer.
                      AnimatedOpacity(
                        opacity: _derniere ? 0 : 1,
                        duration: AppMotion.fast,
                        child: IgnorePointer(
                          ignoring: _derniere,
                          child: TextButton(
                            onPressed: () => _terminer(AppRouter.connexionPath),
                            style: TextButton.styleFrom(foregroundColor: clair ? AppColors.ink : AppColors.surface),
                            child: Text(l10n.onboardingSkip, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _etapes.length,
                  onPageChanged: (page) {
                    HapticFeedback.selectionClick();
                    setState(() => _page = page);
                  },
                  itemBuilder: (context, index) => _PageIllustration(
                    illustration: _etapes[index].illustration,
                    index: index,
                    controleur: _pages,
                  ),
                ),
              ),
              _Feuille(
                page: _page,
                derniere: _derniere,
                onSuivant: _suivant,
                onCode: () => _terminer(AppRouter.rejoindrePath),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Feuille blanche du bas : pagination, texte de l'étape, actions.
class _Feuille extends StatelessWidget {
  const _Feuille({required this.page, required this.derniere, required this.onSuivant, required this.onCode});

  final int page;
  final bool derniere;
  final VoidCallback onSuivant;
  final VoidCallback onCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduire = MediaQuery.disableAnimationsOf(context);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.sheetRadius)),
        boxShadow: [BoxShadow(color: Color(0x14101B45), blurRadius: 28, offset: Offset(0, -6))],
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg + AppSpacing.xxs,
        AppSpacing.lg,
        AppSpacing.xs + MediaQuery.paddingOf(context).bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Indicateur(nombre: _etapes.length, actif: page),
              const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
              // Les trois textes sont superposés : la feuille prend la
              // hauteur du plus long et ne saute pas d'une page à l'autre.
              Stack(
                children: [
                  for (var i = 0; i < _etapes.length; i++)
                    ExcludeSemantics(
                      excluding: i != page,
                      child: AnimatedOpacity(
                        opacity: i == page ? 1 : 0,
                        duration: AppMotion.medium,
                        curve: AppMotion.easeOut,
                        child: AnimatedSlide(
                          offset: reduire || i == page ? Offset.zero : Offset(i < page ? -0.04 : 0.04, 0),
                          duration: AppMotion.medium,
                          curve: AppMotion.easeOut,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _etapes[i].titre(l10n),
                                style: AppTypography.pageTitle.copyWith(fontSize: 28, height: 34 / 28),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(_etapes[i].texte(l10n), style: AppTypography.body.copyWith(color: AppColors.slate)),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: derniere ? l10n.onboardingStart : l10n.commonNext,
                  icon: Icons.arrow_forward_rounded,
                  iconEnFin: true,
                  onPressed: onSuivant,
                ),
              ),
              // Emplacement réservé : le bouton principal ne saute pas
              // quand l'action secondaire apparaît sur la dernière page.
              SizedBox(
                height: 48,
                width: double.infinity,
                child: AnimatedOpacity(
                  opacity: derniere ? 1 : 0,
                  duration: AppMotion.medium,
                  child: IgnorePointer(
                    ignoring: !derniere,
                    child: Center(
                      child: TextButton(onPressed: onCode, child: Text(l10n.onboardingHaveCode, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une illustration sur le fond de marque. Au glissement, elle se déplace
/// moins vite que la page et s'estompe (parallaxe) : la profondeur rend le
/// geste plus physique.
class _PageIllustration extends StatelessWidget {
  const _PageIllustration({required this.illustration, required this.index, required this.controleur});

  final Widget illustration;
  final int index;
  final PageController controleur;

  @override
  Widget build(BuildContext context) {
    final reduireAnimations = MediaQuery.disableAnimationsOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo derrière l'illustration.
        const ExcludeSemantics(
          child: SizedBox.square(
            dimension: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x554F69E6), Color(0x004F69E6)]),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: controleur,
          builder: (context, child) {
            final page = controleur.hasClients && controleur.position.haveDimensions
                ? controleur.page ?? controleur.initialPage.toDouble()
                : 0.0;
            final decalage = (index - page).clamp(-1.0, 1.0);
            if (reduireAnimations) return child!;
            return Opacity(
              opacity: 1 - decalage.abs() * 0.6,
              child: Transform.translate(offset: Offset(decalage * 110, 0), child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
            child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: illustration)),
          ),
        ),
      ],
    );
  }
}

/// Points de pagination : le point actif s'allonge en pilule indigo.
class _Indicateur extends StatelessWidget {
  const _Indicateur({required this.nombre, required this.actif});

  final int nombre;
  final int actif;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.createStepOf(actif + 1, nombre),
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < nombre; i++)
              AnimatedContainer(
                duration: AppMotion.medium,
                curve: AppMotion.easeOut,
                margin: const EdgeInsets.only(right: 6),
                width: i == actif ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  gradient: i == actif ? AppGradients.primary : null,
                  color: i == actif ? null : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Entrée d'un élément d'illustration : fondu + montée + léger zoom depuis
/// 0,94 (jamais depuis rien), après [retard]. Joué une fois.
class _Entree extends StatelessWidget {
  const _Entree({required this.child, this.retard = Duration.zero});

  final Widget child;
  final Duration retard;

  @override
  Widget build(BuildContext context) {
    final reduire = MediaQuery.disableAnimationsOf(context);
    final total = retard + const Duration(milliseconds: 480);
    final debut = retard.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduire ? 1 : 0, end: 1),
      duration: total,
      builder: (context, t, enfant) {
        final v = AppMotion.easeOut.transform(((t - debut) / (1 - debut)).clamp(0.0, 1.0));
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, (1 - v) * 18),
            child: Transform.scale(scale: 0.94 + 0.06 * v, child: enfant),
          ),
        );
      },
      child: child,
    );
  }
}

/// Pastille blanche flottante (notification, reçu) posée sur une carte.
class _Pastille extends StatelessWidget {
  const _Pastille({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: AppShadows.floating,
      ),
      child: child,
    );
  }
}

/// Le cercle des membres : le point safran (celui qui reçoit la cagnotte)
/// fait le tour du cercle une fois, puis s'arrête — on comprend le principe
/// de la tontine sans lire. La cagnotte apparaît ensuite.
class IllustrationCercle extends StatelessWidget {
  const IllustrationCercle({super.key});

  @override
  Widget build(BuildContext context) {
    final reduireAnimations = MediaQuery.disableAnimationsOf(context);
    // Sur la porcelaine (téléphone), le cercle s'encre ; sur la nuit, blanc.
    final clair = context.marqueClaire;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 280,
          height: 240,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Anneau de verre autour du cercle.
              Container(
                width: 236,
                height: 236,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: clair ? AppColors.surface.withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.04),
                  border: Border.all(color: clair ? AppColors.line : Colors.white.withValues(alpha: 0.10)),
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: reduireAnimations ? 4 : 0, end: 4),
                duration: const Duration(milliseconds: 1400),
                curve: Curves.easeOutCubic,
                builder: (context, valeur, _) => TontineLogo(
                  size: 220,
                  activeIndex: valeur.round(),
                  backgroundColor: Colors.transparent,
                  pointColor: clair ? AppColors.ink : AppColors.surface,
                ),
              ),
              Positioned(
                right: -28,
                top: -14,
                child: _Entree(
                  retard: const Duration(milliseconds: 1300),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                    decoration: BoxDecoration(
                      gradient: AppGradients.accent,
                      borderRadius: BorderRadius.circular(999),
                      // Sur la porcelaine, l'ombre de la nuit ferait une tache.
                      boxShadow: clair ? AppShadows.soft : AppShadows.floating,
                    ),
                    child: Text(
                      '+ ${formatAmount(250000)}',
                      style: AppTypography.label.copyWith(color: AppColors.ink, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        GlassSurface(
          radius: 999,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Text(
            context.l10n.onboardingCircleCaption,
            style: AppTypography.secondary.copyWith(color: context.encreMarque),
          ),
        ),
      ],
    );
  }
}

/// Une collecte en cours, avec les vrais composants de l'app : une carte
/// posée sur une seconde carte de verre (profondeur), et la notification
/// d'un paiement qui arrive.
///
/// [scenario] (0 → 1, page d'accueil) raconte l'arrivée du paiement de
/// Fatou : la collecte passe de 25 000 à 37 500 FCFA, la jauge avance, son
/// « En retard » devient « Payé » et la notification apparaît. Sans
/// scénario : l'état final, immobile.
class IllustrationCollecte extends StatelessWidget {
  const IllustrationCollecte({this.scenario, super.key});

  final Animation<double>? scenario;

  @override
  Widget build(BuildContext context) {
    final s = scenario;
    if (s == null) return _construire(context, 1);
    return AnimatedBuilder(animation: s, builder: (context, _) => _construire(context, s.value));
  }

  Widget _construire(BuildContext context, double t) {
    // Le paiement arrive entre 55 % et 90 % du scénario.
    final arrivee = Curves.easeOut.transform(((t - 0.55) / 0.35).clamp(0.0, 1.0));
    final collecte = (25000 + 12500 * arrivee) ~/ 500 * 500;
    final paye = t >= 0.8;
    // La pile prend la taille de la carte ; la marge garde la place des
    // éléments qui débordent (carte de verre, notification).
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(16, -14),
              child: Transform.rotate(
                angle: 0.06,
                child: const GlassSurface(radius: AppSpacing.lg, child: SizedBox.expand()),
              ),
            ),
          ),
          Transform.rotate(
            angle: -0.025,
            child: _MiniCarte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.onboardingCollectOverline, style: AppTypography.overline),
                  const SizedBox(height: AppSpacing.xs),
                  Text(formatAmount(collecte), style: AppTypography.amountXl.copyWith(fontSize: 30)),
                  Text(context.l10n.tourCollectedOf(formatAmount(50000)), style: AppTypography.secondary),
                  const SizedBox(height: AppSpacing.md),
                  AppProgressBar(value: 0.5 + 0.25 * arrivee, color: AppColors.accent),
                  const SizedBox(height: AppSpacing.md),
                  _LigneMembre(nom: 'Aïcha Ndiaye', pastille: AppPill(label: context.l10n.statusPaid, tone: AppTone.success)),
                  _LigneMembre(nom: 'Rose Domche', pastille: AppPill(label: context.l10n.statusPaid, tone: AppTone.success)),
                  _LigneMembre(
                    nom: 'Fatou Diallo',
                    pastille: AnimatedSwitcher(
                      duration: AppMotion.medium,
                      transitionBuilder: (enfant, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: Tween<double>(begin: 0.9, end: 1).animate(animation), child: enfant),
                      ),
                      child: paye
                          ? AppPill(key: const ValueKey('paye'), label: context.l10n.statusPaid, tone: AppTone.success)
                          : AppPill(key: const ValueKey('retard'), label: context.l10n.statusLate, tone: AppTone.danger),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: -16,
            bottom: -22,
            child: AnimatedOpacity(
              // Avec un scénario : la notification arrive avec le paiement.
              opacity: scenario == null || t >= 0.85 ? 1 : 0,
              duration: AppMotion.medium,
              curve: AppMotion.easeOut,
              child: AnimatedSlide(
                offset: scenario == null || t >= 0.85 ? Offset.zero : const Offset(0, 0.3),
                duration: AppMotion.medium,
                curve: AppMotion.easeOut,
                child: _Entree(
              retard: const Duration(milliseconds: 500),
              child: _Pastille(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MemberAvatar(nomComplet: 'Fatou Diallo', size: 28),
                    const SizedBox(width: AppSpacing.xs),
                    Text('+ ${formatAmount(12500)}', style: AppTypography.label.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                    const SizedBox(width: AppSpacing.xxs),
                    const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                  ],
                ),
              ),
            ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Une déclaration de paiement qui passe de « En attente » à « Validée ».
///
/// Avec un [scenario] (page d'accueil), la validation arrive à 40 % du
/// récit ; sinon, la carte se valide seule à l'apparition.
class IllustrationDeclaration extends StatelessWidget {
  const IllustrationDeclaration({this.scenario, super.key});

  final Animation<double>? scenario;

  @override
  Widget build(BuildContext context) {
    final reduireAnimations = MediaQuery.disableAnimationsOf(context);
    final s = scenario;
    if (s != null) return AnimatedBuilder(animation: s, builder: (context, _) => _construire(context, s.value >= 0.4));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduireAnimations ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, t, _) => _construire(context, t > 0.6),
    );
  }

  Widget _construire(BuildContext context, bool validee) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _MiniCarte(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const MemberAvatar(nomComplet: 'Fatou Diallo', size: 44),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Fatou Diallo', style: AppTypography.bodyStrong),
                              Text(context.l10n.onboardingDeclaredPayment, style: AppTypography.secondary),
                            ],
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: AppMotion.medium,
                          transitionBuilder: (child, animation) => FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.9, end: 1).animate(animation),
                              child: child,
                            ),
                          ),
                          child: validee
                              ? AppPill(key: const ValueKey('validee'), label: context.l10n.declStatusApproved, tone: AppTone.success)
                              : AppPill(key: const ValueKey('attente'), label: context.l10n.declStatusPending, tone: AppTone.warning),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(formatAmount(12500), style: AppTypography.amountXl.copyWith(fontSize: 30)),
                    const SizedBox(height: AppSpacing.sm),
                    // La « preuve » : une capture de reçu Mobile Money stylisée.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.indigoSoft,
                        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.receipt_long_rounded, color: AppColors.indigo, size: 20),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              context.l10n.onboardingMobileMoneyReceipt,
                              style: AppTypography.secondary.copyWith(color: AppColors.ink),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Le sceau de validation se pose sur la carte.
              Positioned(
                right: -18,
                top: -22,
                child: AnimatedOpacity(
                  opacity: validee ? 1 : 0,
                  duration: AppMotion.medium,
                  curve: AppMotion.easeOut,
                  child: AnimatedScale(
                    scale: validee ? 1 : 0.7,
                    duration: AppMotion.medium,
                    curve: AppMotion.easeOut,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFF3DBB85), AppColors.success]),
                        border: Border.all(color: AppColors.surface, width: 3),
                        boxShadow: AppShadows.floating,
                      ),
                      child: const Icon(Icons.check_rounded, color: AppColors.surface, size: 28),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
  }
}

class _MiniCarte extends StatelessWidget {
  const _MiniCarte({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        boxShadow: AppShadows.floating,
      ),
      child: child,
    );
  }
}

class _LigneMembre extends StatelessWidget {
  const _LigneMembre({required this.nom, required this.pastille});

  final String nom;
  final Widget pastille;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          MemberAvatar(nomComplet: nom, size: 32),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(nom, style: AppTypography.secondary.copyWith(color: AppColors.ink))),
          pastille,
        ],
      ),
    );
  }
}
