import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/locale_controller.dart';
import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../domain/entities/caisse_tontine.dart' show NumeroVersement;
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../caisse_tontine/application/caisse_providers.dart';
import '../../../caisse_tontine/presentation/pages/cagnotte_page.dart' show modifierNumeroVersement;

/// Réglages, communs à tous les espaces (tontine, boutique, client du
/// marché) : le compte en tête, puis le groupe affiché (s'il y en a un), les
/// préférences et la session. « Supprimer mon compte » n'apparaît que si
/// rien ne s'y oppose (`obstaclesSuppressionCompteProvider`), et se confirme
/// en tapant un mot.
///
/// * iOS : listes groupées à la Réglages (tuiles d'icône colorées, valeur
///   grise à droite).
/// * Android : sections à titre indigo, sous-titres explicites.
/// * Bureau : carte du compte en large, puis une grille de cartes ; la
///   langue se choisit sur place (Auto / FR / EN).
class ReglagesPage extends ConsumerWidget {
  const ReglagesPage({super.key});

  Future<void> _confirmerDeconnexion(BuildContext context, WidgetRef ref) async {
    final confirme = await confirmer(
      context,
      titre: context.l10n.settingsSignOutTitle,
      message: context.l10n.settingsSignOutMessage,
      libelleConfirmation: context.l10n.commonSignOut,
    );
    if (confirme) {
      await ref.read(authControllerProvider.notifier).deconnecter();
    }
  }

  /// Suppression définitive : le mot tapé vaut approbation, puis retour à
  /// l'écran de connexion (la session est fermée par le service).
  Future<void> _confirmerSuppression(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirme = await confirmerParSaisie(
      context,
      titre: l10n.settingsDeleteAccountTitle,
      message: l10n.settingsDeleteAccountMessage,
      mot: l10n.settingsDeleteTypeWord,
      libelleConfirmation: l10n.settingsDeleteAccountConfirm,
    );
    if (!confirme) return;
    try {
      await ref.read(authControllerProvider.notifier).supprimerCompte();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  String _nomLangue(AppLocalizations l10n, Locale? langue) => switch (langue?.languageCode) {
        'fr' => l10n.languageFrench,
        'en' => l10n.languageEnglish,
        _ => l10n.settingsLanguageSystem,
      };

  /// Feuille de choix : langue du téléphone (par défaut), français, anglais.
  Future<void> _choisirLangue(BuildContext context, WidgetRef ref, Locale? actuelle) async {
    final l10n = context.l10n;
    final options = <(Locale?, String)>[
      (null, l10n.settingsLanguageSystem),
      (const Locale('fr'), l10n.languageFrench),
      (const Locale('en'), l10n.languageEnglish),
    ];
    final choix = await montrerFeuille<(Locale?,)>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (locale, libelle) in options)
              ListTile(
                title: Text(libelle),
                trailing: locale?.languageCode == actuelle?.languageCode ? const Icon(Icons.check, color: AppColors.indigo) : null,
                onTap: () => Navigator.of(sheetContext).pop((locale,)),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (choix != null) {
      await ref.read(localeControllerProvider.notifier).setLocale(choix.$1);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final session = ref.watch(sessionProvider).value;
    final profil = session?.profil;
    final membreId = profil?.membreId;
    final isAdmin = ref.watch(isAdminProvider);
    final langue = ref.watch(localeControllerProvider);
    // Tontine : groupe, numéro de versement personnel, profil de membre.
    // Boutique : son compte de versement. Client du marché : le compte seul.
    final tontine = profil != null && !profil.estBoutique;
    final boutique = profil != null && profil.estBoutique;
    final numero = tontine ? ref.watch(monNumeroVersementProvider) : const AsyncData<NumeroVersement?>(null);
    final suppressionPossible = ref.watch(obstaclesSuppressionCompteProvider).value?.isEmpty ?? false;
    final email = session?.utilisateur.email ?? '';
    final groupe = session?.adhesions.where((a) => a.groupeId == profil?.tontineId).firstOrNull?.nomGroupe ?? '';
    final nbGroupes = session?.adhesions.length ?? 1;
    final bureau = style == StyleAppli.bureau;

    final VoidCallback? ouvrirProfil = !tontine
        ? null
        : isAdmin
            ? (membreId == null ? null : () => context.go('${AppRouter.membresPath}/$membreId'))
            : () => context.go(AppRouter.espaceMembrePath);

    final profilCarte = _CarteProfil(
      email: email,
      detail: [
        l10n.settingsMyGroupsSubtitle(nbGroupes).split(' · ').first,
        if (profil != null) profil.type.label(l10n),
      ].join(' · '),
      sousTitre: tontine ? (isAdmin ? l10n.settingsMyProfileAdmin : l10n.settingsMyProfileMember) : null,
      onTap: ouvrirProfil,
    );

    final numeroValeur = numero.value;
    final ligneNumero = _LigneReglage(
      icone: Icons.phone_android_rounded,
      couleur: AppColors.success,
      titre: l10n.settingsPayoutNumber,
      sousTitre: l10n.settingsPayoutNumberSubtitle,
      valeur: numeroValeur == null ? null : NumeroCameroun.lire(numeroValeur.telephone)?.affiche ?? numeroValeur.telephone,
      pastille: numero.hasValue && numeroValeur == null ? AppPill(label: l10n.settingsToAdd, tone: AppTone.warning) : null,
      onTap: () => modifierNumeroVersement(context, ref, numeroValeur),
    );

    final groupeLignes = [
      _LigneReglage(
        icone: Icons.swap_horiz_rounded,
        couleur: AppColors.indigo,
        titre: l10n.settingsMyGroups,
        sousTitre: l10n.settingsMyGroupsSubtitle(nbGroupes),
        valeur: style == StyleAppli.ios ? '$nbGroupes' : null,
        onTap: () => context.go(AppRouter.groupesPath),
      ),
      if (tontine)
        _LigneReglage(
          icone: Icons.tune_rounded,
          couleur: AppColors.ink,
          titre: l10n.settingsTontineSettings,
          sousTitre: isAdmin ? l10n.settingsTontineSettingsAdmin : l10n.settingsTontineSettingsMember,
          onTap: () => context.go('${AppRouter.reglagesPath}/tontine'),
        ),
      if (boutique && profil.estProprietaire)
        _LigneReglage(
          icone: Icons.account_balance_wallet_outlined,
          couleur: AppColors.success,
          titre: l10n.settingsShopPayout,
          onTap: () => context.go(AppRouter.versementPath),
        ),
    ];

    final langueLigne = _LigneReglage(
      icone: Icons.translate_rounded,
      couleur: AppColors.warningInk,
      titre: l10n.settingsLanguage,
      sousTitre: bureau ? l10n.settingsLanguageSystem : null,
      valeur: bureau ? null : _nomLangue(l10n, langue),
      controle: bureau
          ? SegmentCarnet<String?>(
              valeurs: const [null, 'fr', 'en'],
              choisie: langue?.languageCode,
              libelle: (c) => c == null ? l10n.settingsLanguageAuto : c.toUpperCase(),
              onChanged: (c) => ref.read(localeControllerProvider.notifier).setLocale(c == null ? null : Locale(c)),
            )
          : null,
      onTap: bureau ? null : () => _choisirLangue(context, ref, langue),
    );

    final deconnexion = _LigneReglage(
      icone: Icons.logout_rounded,
      couleur: AppColors.danger,
      titre: l10n.commonSignOut,
      sousTitre: bureau && email.isNotEmpty ? l10n.settingsSignOutSubtitle(email) : null,
      danger: true,
      onTap: () => _confirmerDeconnexion(context, ref),
    );
    final suppression = _LigneReglage(
      icone: Icons.delete_forever_outlined,
      couleur: AppColors.danger,
      titre: l10n.settingsDeleteAccount,
      sousTitre: l10n.settingsDeleteAccountSubtitle,
      danger: true,
      onTap: () => _confirmerSuppression(context, ref),
    );

    final legales = [
      _LigneReglage(
        icone: Icons.gavel_rounded,
        couleur: AppColors.slate,
        titre: l10n.legalTermsTitle,
        onTap: () => context.push(AppRouter.conditionsPath),
      ),
      _LigneReglage(
        icone: Icons.privacy_tip_outlined,
        couleur: AppColors.slate,
        titre: l10n.legalPrivacyTitle,
        onTap: () => context.push(AppRouter.confidentialitePath),
      ),
    ];

    if (bureau) {
      return PageCarnet(
        titre: l10n.settingsTitle,
        enfants: [
          profilCarte,
          const SizedBox(height: AppSpacing.lg),
          GrilleCarnet(
            enfants: [
              ListeGroupee(
                marge: false,
                titre: l10n.settingsSectionGroup,
                sousTitre: groupe.isEmpty ? null : l10n.settingsAppliesTo(groupe),
                enfants: groupeLignes,
              ),
              if (tontine)
                ListeGroupee(
                  marge: false,
                  titre: l10n.settingsAccountPayments,
                  enfants: [
                    _LigneReglage(
                      icone: Icons.person_outline_rounded,
                      couleur: AppColors.indigo,
                      titre: l10n.settingsMyProfile,
                      sousTitre: isAdmin ? l10n.settingsMyProfileAdmin : l10n.settingsMyProfileMember,
                      onTap: ouvrirProfil,
                    ),
                    ligneNumero,
                  ],
                ),
              ListeGroupee(marge: false, titre: l10n.settingsSectionPreferences, enfants: [langueLigne]),
              ListeGroupee(marge: false, titre: l10n.legalSection, enfants: legales),
              ListeGroupee(
                marge: false,
                titre: l10n.settingsSession,
                enfants: [deconnexion, if (suppressionPossible) suppression],
              ),
            ],
          ),
        ],
      );
    }

    return PageCarnet(
      titre: l10n.settingsTitle,
      enfants: [
        profilCarte,
        ListeGroupee(
          titre: l10n.settingsSectionGroup,
          retrait: style == StyleAppli.ios ? 60 : 0,
          enfants: [...groupeLignes, if (tontine) ligneNumero],
        ),
        ListeGroupee(titre: l10n.settingsSectionPreferences, retrait: 60, enfants: [langueLigne]),
        ListeGroupee(titre: l10n.legalSection, retrait: 60, enfants: legales),
        ListeGroupee(enfants: [deconnexion]),
        if (suppressionPossible) ListeGroupee(retrait: 60, enfants: [suppression]),
      ],
    );
  }
}

/// Le compte connecté : initiale, adresse, ce que l'on trouve derrière.
class _CarteProfil extends StatelessWidget {
  const _CarteProfil({required this.email, required this.detail, required this.sousTitre, required this.onTap});

  final String email;
  final String detail;
  final String? sousTitre;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = context.styleAppli;
    final bureau = style == StyleAppli.bureau;
    final initiale = email.isEmpty ? '?' : email.characters.first.toUpperCase();
    final rayon = BorderRadius.circular(bureau ? AppSpacing.cardRadius : 20);
    return Material(
      color: AppColors.surface,
      borderRadius: rayon,
      child: InkWell(
        borderRadius: rayon,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(bureau ? AppSpacing.lg : AppSpacing.md),
          decoration: BoxDecoration(borderRadius: rayon, border: bureau ? Border.all(color: AppColors.line) : null),
          child: Row(
            children: [
              Rond(texte: initiale, couleur: AppColors.ink, plein: true, taille: bureau ? 64 : 56),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong.copyWith(fontSize: bureau ? 20 : 18, fontWeight: FontWeight.w700)),
                    if (bureau) Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
                    if (sousTitre != null)
                      Text(sousTitre!, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 15)),
                  ],
                ),
              ),
              if (onTap != null && style != StyleAppli.android) const Icon(Icons.chevron_right_rounded, color: Color(0xFFB4B0A6)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une ligne de réglage. iOS : tuile d'icône pleine, valeur grise à droite,
/// pas de sous-titre. Android et bureau : icône simple, sous-titre explicite.
class _LigneReglage extends StatelessWidget {
  const _LigneReglage({
    required this.icone,
    required this.couleur,
    required this.titre,
    this.sousTitre,
    this.valeur,
    this.pastille,
    this.controle,
    this.danger = false,
    this.onTap,
  });

  final IconData icone;
  final Color couleur;
  final String titre;
  final String? sousTitre;
  final String? valeur;
  final Widget? pastille;

  /// Contrôle posé à droite (segmenté de la langue au bureau).
  final Widget? controle;
  final bool danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = context.styleAppli;
    final ios = style == StyleAppli.ios;
    final tete = ios
        ? Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(AppSpacing.xs)),
            child: Icon(icone, color: AppColors.surface, size: 18),
          )
        : Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: couleur.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(AppSpacing.sm)),
            child: Icon(icone, color: couleur, size: 20),
          );
    final fin = controle ??
        pastille ??
        (valeur == null
            ? null
            : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(valeur!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body.copyWith(color: AppColors.slate, fontSize: 16)),
              ));
    return LigneCarnet(
      tete: tete,
      titre: titre,
      sousTitre: ios && !danger ? null : sousTitre,
      fin: fin,
      chevron: controle == null && onTap != null && !danger,
      couleurTitre: danger ? AppColors.danger : null,
      onTap: onTap,
    );
  }
}
