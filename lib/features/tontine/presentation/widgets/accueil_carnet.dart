import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/monogram.dart';

/// Nom affiché d'un tour : les membres qui détiennent le nom (« Awa & Bruno »
/// pour un nom partagé), sinon le libellé du nom.
String beneficiaireDuTour(Tour tour, List<Nom> noms, List<Membre> membres, AppLocalizations l10n) {
  final nom = noms.where((n) => n.id == tour.nomId).firstOrNull;
  if (nom == null) return l10n.unknownName;
  final titulaires = [
    for (final part in nom.parts)
      if (membres.where((m) => m.id == part.membreId).firstOrNull case final membre?) membre.nomComplet,
  ];
  return titulaires.isEmpty ? nom.libelle : titulaires.join(' & ');
}

// ------------------------------------------------------------------ anneau

/// L'anneau des tours : un point par tour sur le cercle — blanc plein pour un
/// tour remis, safran pour le tour en cours, creux pour ceux à venir — et
/// l'arc safran du chemin parcouru. Au centre : « 3/6 ».
class AnneauTours extends StatelessWidget {
  const AnneauTours({
    required this.total,
    required this.remis,
    required this.positionCourante,
    this.taille = 132,
    this.initiales = const [],
    this.legende,
    super.key,
  });

  final int total;
  final int remis;

  /// Position (1…total) du tour en cours ; 0 si aucun.
  final int positionCourante;
  final double taille;

  /// Initiales des bénéficiaires, par position (bureau) : écrites dans les
  /// points au lieu de simples pastilles.
  final List<String> initiales;

  /// Sous le compteur (« tours remis », bureau).
  final String? legende;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$remis / $total',
      child: SizedBox.square(
        dimension: taille,
        child: CustomPaint(
          painter: _PeintreAnneau(total: total, remis: remis, courant: positionCourante, initiales: initiales),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$remis/$total',
                  style: AppTypography.amountXl.copyWith(color: AppColors.surface, fontSize: taille * 0.24, height: 1, fontWeight: FontWeight.w800),
                ),
                if (legende != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(legende!, style: AppTypography.micro.copyWith(color: AppColors.onInkMuted, fontWeight: FontWeight.w500)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PeintreAnneau extends CustomPainter {
  _PeintreAnneau({required this.total, required this.remis, required this.courant, required this.initiales});

  final int total;
  final int remis;
  final int courant;
  final List<String> initiales;

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final centre = size.center(Offset.zero);
    final avecInitiales = initiales.length >= total;
    final rayonPoint = math.min(avecInitiales ? 13.0 : 9.0, math.pi * size.width / 2 / total / 1.6);
    final rayon = size.width / 2 - rayonPoint - 2;
    double angle(int position) => -math.pi / 2 + (position - 1) * 2 * math.pi / total;

    final piste = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = Colors.white.withValues(alpha: 0.14);
    canvas.drawCircle(centre, rayon, piste);

    final fin = courant > 0 ? courant : remis;
    if (fin > 1) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = AppColors.accent;
      canvas.drawArc(Rect.fromCircle(center: centre, radius: rayon), angle(1), angle(fin) - angle(1), false, arc);
    }

    for (var p = 1; p <= total; p++) {
      final point = centre + Offset(math.cos(angle(p)), math.sin(angle(p))) * rayon;
      final estCourant = p == courant;
      final estRemis = p <= remis && !estCourant;
      final r = estCourant ? rayonPoint * 1.35 : rayonPoint;
      if (estCourant) {
        canvas.drawCircle(point, r, Paint()..color = AppColors.accent);
      } else if (estRemis) {
        canvas.drawCircle(point, r, Paint()..color = AppColors.surface);
      } else {
        canvas.drawCircle(point, r, Paint()..color = AppColors.ink);
        canvas.drawCircle(
          point,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = Colors.white.withValues(alpha: 0.6),
        );
      }
      if (estRemis && avecInitiales) {
        _ecrire(canvas, point, String.fromCharCode(0x2713), AppColors.ink, r);
      } else if (avecInitiales) {
        _ecrire(canvas, point, initiales[p - 1], estCourant ? AppColors.ink : AppColors.surface, r);
      }
    }
  }

  void _ecrire(Canvas canvas, Offset centre, String texte, Color couleur, double r) {
    final peintre = TextPainter(
      text: TextSpan(
        text: texte,
        style: TextStyle(fontFamily: AppTypography.famille, fontSize: r * 0.78, fontWeight: FontWeight.w800, color: couleur),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    peintre.paint(canvas, centre - Offset(peintre.width / 2, peintre.height / 2));
  }

  @override
  bool shouldRepaint(_PeintreAnneau old) =>
      old.total != total || old.remis != remis || old.courant != courant || old.initiales.join() != initiales.join();
}

// ------------------------------------------------------------- carte héros

/// Le tour en cours, en grand : qui reçoit, quand, et ce qui est déjà dans
/// la cagnotte. Trois mises en page, une par plateforme.
class CarteTourEnCours extends StatelessWidget {
  const CarteTourEnCours({
    required this.tour,
    required this.total,
    required this.remis,
    required this.beneficiaire,
    required this.cagnotte,
    required this.enAttente,
    this.prochaineDate,
    this.initiales = const [],
    super.key,
  });

  final Tour tour;
  final int total;
  final int remis;
  final String beneficiaire;
  final int cagnotte;
  final int enAttente;
  final DateTime? prochaineDate;
  final List<String> initiales;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final nomStyle = AppTypography.pageTitle.copyWith(color: AppColors.surface, fontWeight: FontWeight.w800);
    final surtitre = AppTypography.overline.copyWith(color: AppColors.accent, fontSize: 13, letterSpacing: 1.2);

    if (style == StyleAppli.bureau) {
      Widget stat(String libelle, String valeur) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(libelle, style: AppTypography.micro.copyWith(color: AppColors.onInkMuted, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(valeur, style: AppTypography.amount.copyWith(color: AppColors.surface, fontWeight: FontWeight.w800)),
            ],
          );
      return CarteNuit(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
        child: Row(
          children: [
            AnneauTours(
              total: total,
              remis: remis,
              positionCourante: tour.position,
              taille: 184,
              initiales: initiales,
              legende: l10n.homeToursDone,
            ),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(l10n.homeTourOf(tour.position, total), style: surtitre),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppSpacing.xs)),
                        child: Text(l10n.statusInProgress, style: AppTypography.micro.copyWith(color: AppColors.accent)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(beneficiaire, maxLines: 2, overflow: TextOverflow.ellipsis, style: nomStyle.copyWith(fontSize: 40, height: 1.1)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.homeBeneficiaryDue(formatDate(tour.datePrevue)), style: AppTypography.onBrand),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(color: Color(0x26FFFFFF), height: 1),
                  ),
                  Wrap(
                    spacing: AppSpacing.xl,
                    runSpacing: AppSpacing.sm,
                    children: [
                      stat(l10n.homeAvailablePot, formatAmount(cagnotte)),
                      stat(l10n.homeDeclarationsStat, l10n.homePendingCount(enAttente)),
                      if (prochaineDate != null) stat(l10n.homeNextTour, formatJourMois(prochaineDate!)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final entete = Row(
      children: [
        AnneauTours(total: total, remis: remis, positionCourante: tour.position, taille: style == StyleAppli.ios ? 136 : 124),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.tourCurrentOverline(tour.position), style: surtitre),
              const SizedBox(height: AppSpacing.xxs),
              Text(beneficiaire, maxLines: 2, overflow: TextOverflow.ellipsis, style: nomStyle.copyWith(fontSize: 30, height: 1.1)),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.homeDueOn(formatDate(tour.datePrevue)), style: AppTypography.onBrand.copyWith(fontSize: 16)),
              if (style == StyleAppli.ios) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.homePotLine(formatAmount(cagnotte)),
                  style: AppTypography.onBrand.copyWith(fontSize: 16, color: AppColors.surface, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    if (style == StyleAppli.ios) return CarteNuit(child: entete);
    return CarteNuit(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          entete,
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: TuileNuit(libelle: l10n.potTitle, valeur: formatAmount(cagnotte))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TuileNuit(
                  libelle: l10n.homeNextTour,
                  valeur: prochaineDate == null ? '—' : formatJourMois(prochaineDate!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ accès rapides

/// Les quatre gestes de la semaine, au pouce (iOS) : Déclarer, Inviter,
/// Échéancier, Membres.
class AccesRapides extends StatelessWidget {
  const AccesRapides({required this.acces, super.key});

  final List<({String libelle, IconData icone, VoidCallback? onTap, bool principal})> acces;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      // Tuiles de 72 px quand il y a la place, plus petites sinon : cinq
      // raccourcis tiennent sur un petit téléphone sans déborder.
      child: LayoutBuilder(builder: (context, contraintes) {
      final cote = (contraintes.maxWidth / acces.length - AppSpacing.xs).clamp(48.0, 72.0);
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final a in acces)
            Expanded(
              child: Semantics(
                button: true,
                label: a.libelle,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: a.onTap == null
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          a.onTap!();
                        },
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        Container(
                          width: cote,
                          height: cote,
                          decoration: BoxDecoration(
                            color: a.principal ? AppColors.accent : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppSpacing.lg),
                            boxShadow: const [BoxShadow(color: Color(0x14101B45), blurRadius: 10, offset: Offset(0, 4))],
                          ),
                          child: Icon(a.icone, color: a.principal ? AppColors.ink : AppColors.indigo, size: cote * 0.42),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          a.libelle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(fontWeight: FontWeight.w500, fontSize: cote < 64 ? 13 : null),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
      }),
    );
  }
}

// ------------------------------------------------------ sélecteur de groupe

/// En-tête du téléphone : le groupe affiché, touché pour en changer.
class SelecteurGroupe extends StatelessWidget {
  const SelecteurGroupe({required this.nom, required this.detail, required this.onTap, super.key});

  final String nom;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ios = context.styleAppli == StyleAppli.ios;
    return Semantics(
      button: true,
      label: context.l10n.groupsSwitch,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: Row(
            children: [
              ios
                  ? Monogram(nom: nom, size: 44)
                  : ClipOval(child: Monogram(nom: nom, size: 52)),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle.copyWith(fontSize: ios ? 20 : 22, fontWeight: ios ? FontWeight.w700 : FontWeight.w600),
                    ),
                    if (!ios) Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Icon(ios ? Icons.keyboard_arrow_down_rounded : Icons.arrow_drop_down_rounded, color: AppColors.slate),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rang d'un tour à venir : carré sable (iOS, bureau) ou rond lavande
/// (Android).
class RangTour extends StatelessWidget {
  const RangTour({required this.position, super.key});

  final int position;

  @override
  Widget build(BuildContext context) {
    final android = context.styleAppli == StyleAppli.android;
    return Container(
      width: android ? 48 : 40,
      height: android ? 48 : 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: android ? AppColors.indigoSoft : AppColors.sand.withValues(alpha: 0.7),
        shape: android ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: android ? null : BorderRadius.circular(AppSpacing.xs + 2),
      ),
      child: Text('$position', style: AppTypography.bodyStrong.copyWith(color: android ? AppColors.indigo : AppColors.ink, fontWeight: FontWeight.w800)),
    );
  }
}

/// Pastille « À venir » / « En cours » des listes de tours.
AppPill pastilleTour(AppLocalizations l10n, {required bool enCours}) =>
    AppPill(label: enCours ? l10n.statusInProgress : l10n.statusUpcoming, tone: enCours ? AppTone.warning : AppTone.info);
