import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/marche.dart';
import '../../domain/value_objects/numero_cameroun.dart';
import '../../l10n/domain_labels.dart';
import '../../l10n/l10n.dart';
import '../utils/amount_formatter.dart';
import '../utils/date_formatter.dart';

/// Documents PDF du marché : reçu d'un paiement, attestation de paiement
/// d'un achat, relevé mensuel d'une boutique.
///
/// Chaque document porte l'empreinte SHA-256 de son contenu (les lignes
/// affichées, dans l'ordre) : la même empreinte recalculée depuis les
/// données prouve qu'aucun chiffre n'a été retouché.
abstract final class DocumentsPdf {
  /// Reçu d'un paiement acquis (numéroté par la boutique).
  static Future<Uint8List> recu(Commande commande, PaiementCommande paiement) async {
    final l10n = L10n.current;
    final numero = paiement.numeroRecu;
    final lignes = <(String, String)>[
      (l10n.docShop, commande.nomBoutique),
      (l10n.docCustomer, '${commande.nomClient} · ${_telephone(commande.telephoneClient)}'),
      (l10n.docProduct, commande.nomProduit),
      (l10n.docAmount, formatAmount(paiement.montant)),
      (l10n.docDate, formatDate(paiement.datePaiement)),
      (l10n.docMode, paiement.mode.label(l10n)),
      if (paiement.referenceFournisseur != null) (l10n.docReference, paiement.referenceFournisseur!),
      if (paiement.note != null) (l10n.docNote, paiement.note!),
      (l10n.docTotalPaid, l10n.purchasePaidOf(formatAmount(commande.paye), formatAmount(commande.du))),
    ];
    return _document(
      titre: numero == null ? l10n.docReceipt : l10n.receiptNumber('$numero'),
      sousTitre: commande.nomBoutique,
      lignes: lignes,
      identifiant: 'recu:${paiement.id}',
    );
  }

  /// Attestation de paiement d'un achat : tous les paiements acquis.
  static Future<Uint8List> attestation(Commande commande) async {
    final l10n = L10n.current;
    final acquis = commande.paiements.where((p) => p.statut.acquis).toList()
      ..sort((a, b) => a.datePaiement.compareTo(b.datePaiement));
    final lignes = <(String, String)>[
      (l10n.docShop, '${commande.nomBoutique} · ${_telephone(commande.telephoneBoutique)}'),
      (l10n.docCustomer, '${commande.nomClient} · ${_telephone(commande.telephoneClient)}'),
      (l10n.docProduct, commande.nomProduit),
      (l10n.docPrice, formatAmount(commande.total)),
      if (commande.penalitesDues > 0) (l10n.docLateFees, formatAmount(commande.penalitesDues)),
      if (commande.conditionsAccepteesLe != null) (l10n.docTermsAccepted, formatDate(commande.conditionsAccepteesLe!)),
      (l10n.docStatus, commande.statut.label(l10n)),
      (l10n.docTotalPaid, formatAmount(commande.paye)),
      (l10n.docRemaining, formatAmount(commande.reste)),
    ];
    final tableau = [
      for (final p in acquis)
        [
          formatDate(p.datePaiement),
          p.mode.label(l10n),
          p.numeroRecu == null ? '—' : '${p.numeroRecu}',
          formatAmount(p.montant),
        ],
    ];
    return _document(
      titre: l10n.docAttestation,
      sousTitre: l10n.docAttestationText(commande.nomClient, formatAmount(commande.paye), commande.nomProduit),
      lignes: lignes,
      entetes: [l10n.docDate, l10n.docMode, l10n.docReceiptShort, l10n.docAmount],
      tableau: tableau,
      identifiant: 'attestation:${commande.id}',
    );
  }

  /// Relevé du mois [mois] : paiements acquis ce mois-là, par mode.
  static Future<Uint8List> releveMensuel({
    required String nomBoutique,
    required DateTime mois,
    required List<Commande> commandes,
  }) async {
    final l10n = L10n.current;
    final debut = DateTime(mois.year, mois.month);
    final fin = DateTime(mois.year, mois.month + 1);
    final paiements = [
      for (final c in commandes)
        for (final p in c.paiements)
          if ((p.statut.acquis || p.statut == StatutPaiementCommande.rembourse) &&
              !p.datePaiement.isBefore(debut) &&
              p.datePaiement.isBefore(fin))
            (c, p),
    ]..sort((a, b) => a.$2.datePaiement.compareTo(b.$2.datePaiement));
    int somme(bool Function(PaiementCommande) garder) =>
        paiements.where((e) => e.$2.statut.acquis && garder(e.$2)).fold(0, (t, e) => t + e.$2.montant);
    final app = somme((p) => p.mode == ModePaiement.application);
    final declare = somme((p) => p.mode == ModePaiement.horsApplication);
    final especes = somme((p) => p.mode == ModePaiement.especes);
    final sequestre = somme((p) => p.statut == StatutPaiementCommande.sequestre);
    final rembourse = paiements
        .where((e) => e.$2.statut == StatutPaiementCommande.rembourse)
        .fold(0, (t, e) => t + e.$2.montantRembourse);
    return _document(
      titre: l10n.docMonthlyStatement(formatMois(debut)),
      sousTitre: nomBoutique,
      lignes: [
        (l10n.docCollectedApp, formatAmount(app)),
        (l10n.docCollectedDeclared, formatAmount(declare)),
        (l10n.docCollectedCash, formatAmount(especes)),
        (l10n.docTotal, formatAmount(app + declare + especes)),
        (l10n.docStillInEscrow, formatAmount(sequestre)),
        if (rembourse > 0) (l10n.docRefunded, formatAmount(rembourse)),
        (l10n.docPaymentsCount, '${paiements.length}'),
      ],
      entetes: [l10n.docDate, l10n.docCustomer, l10n.docMode, l10n.docReceiptShort, l10n.docAmount],
      tableau: [
        for (final (c, p) in paiements)
          [
            formatDate(p.datePaiement),
            c.nomClient,
            p.mode.label(l10n),
            p.numeroRecu == null ? '—' : '${p.numeroRecu}',
            p.statut == StatutPaiementCommande.rembourse ? '−${formatAmount(p.montantRembourse)}' : formatAmount(p.montant),
          ],
      ],
      identifiant: 'releve:$nomBoutique:${debut.year}-${debut.month}',
    );
  }

  /// Échéancier d'un groupe : un tour par ligne (rang, bénéficiaire, date,
  /// statut), dans l'ordre de remise.
  static Future<Uint8List> echeancier({
    required String groupe,
    required String progression,
    required List<(int position, String beneficiaire, DateTime date, String statut)> tours,
  }) {
    final l10n = L10n.current;
    return _document(
      titre: l10n.docSchedule,
      sousTitre: groupe,
      lignes: [(l10n.scheduleProgress, progression)],
      entetes: [l10n.scheduleColTurn, l10n.scheduleColBeneficiary, l10n.scheduleColDate, l10n.scheduleColStatus],
      tableau: [
        for (final (position, beneficiaire, date, statut) in tours) ['$position', beneficiaire, formatDate(date), statut],
      ],
      identifiant: 'echeancier:$groupe',
    );
  }

  /// Relevé des achats à crédit d'un client : un achat par ligne (article,
  /// boutique, payé, reste, statut) et le total restant.
  static Future<Uint8List> mesAchats({
    required String client,
    required int reste,
    required List<(String article, String boutique, int paye, int du, String statut)> achats,
  }) {
    final l10n = L10n.current;
    return _document(
      titre: l10n.docPurchases,
      sousTitre: client,
      lignes: [(l10n.purchasesLeftToPay, formatAmount(reste))],
      entetes: [l10n.purchasesColItem, l10n.purchasesColShop, l10n.purchasesColPaid, l10n.purchasesColLeft, l10n.purchasesColStatus],
      tableau: [
        for (final (article, boutique, paye, du, statut) in achats)
          [article, boutique, formatAmount(paye), formatAmount((du - paye).clamp(0, du)), statut],
      ],
      identifiant: 'achats:$client',
    );
  }

  /// Partage (mobile), enregistre (ordinateur) ou télécharge (web) le PDF.
  static Future<void> partager(Uint8List octets, String nomFichier) =>
      Printing.sharePdf(bytes: octets, filename: nomFichier);

  /// Empreinte SHA-256 (hexadécimal) du contenu d'un document.
  static String empreinte(String identifiant, List<(String, String)> lignes, List<List<String>> tableau) {
    final contenu = [
      identifiant,
      for (final (cle, valeur) in lignes) '$cle=$valeur',
      for (final ligne in tableau) ligne.join('|'),
    ].join('\n');
    return sha256.convert(utf8.encode(contenu)).toString();
  }

  static String _telephone(String chiffres) => NumeroCameroun.lire(chiffres)?.affiche ?? chiffres;

  static Future<pw.ThemeData> _theme() async {
    Future<pw.Font> police(String fichier) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-$fichier.ttf'));
    return pw.ThemeData.withFont(base: await police('Regular'), bold: await police('Bold'));
  }

  static const _encre = PdfColor.fromInt(0xFF101B45);
  static const _ardoise = PdfColor.fromInt(0xFF586079);
  static const _indigo = PdfColor.fromInt(0xFF3148C4);
  static const _ligne = PdfColor.fromInt(0xFFE2E6F0);

  static Future<Uint8List> _document({
    required String titre,
    required String sousTitre,
    required List<(String, String)> lignes,
    required String identifiant,
    List<String> entetes = const [],
    List<List<String>> tableau = const [],
  }) async {
    final l10n = L10n.current;
    final hash = empreinte(identifiant, lignes, tableau);
    final genereLe = DateTime.now();
    final doc = pw.Document(title: titre, author: 'DjanguiBook', theme: await _theme());
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('DjanguiBook', style: pw.TextStyle(color: _indigo, fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.Text(formatDate(genereLe), style: const pw.TextStyle(color: _ardoise, fontSize: 10)),
          ],
        ),
        footer: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Divider(color: _ligne),
            pw.Text(l10n.docFingerprint, style: const pw.TextStyle(color: _ardoise, fontSize: 8)),
            pw.Text(hash, style: const pw.TextStyle(color: _encre, fontSize: 8)),
            pw.SizedBox(height: 2),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(l10n.docFingerprintHelp, style: const pw.TextStyle(color: _ardoise, fontSize: 7)),
                pw.Text('${context.pageNumber}/${context.pagesCount}', style: const pw.TextStyle(color: _ardoise, fontSize: 8)),
              ],
            ),
          ],
        ),
        build: (context) => [
          pw.SizedBox(height: 16),
          pw.Text(titre, style: pw.TextStyle(color: _encre, fontWeight: pw.FontWeight.bold, fontSize: 22)),
          pw.SizedBox(height: 4),
          pw.Text(sousTitre, style: const pw.TextStyle(color: _ardoise, fontSize: 11)),
          pw.SizedBox(height: 20),
          for (final (cle, valeur) in lignes)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 6),
              decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _ligne, width: 0.5))),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: 150, child: pw.Text(cle, style: const pw.TextStyle(color: _ardoise, fontSize: 10))),
                  pw.Expanded(
                    child: pw.Text(valeur, style: pw.TextStyle(color: _encre, fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
            ),
          if (tableau.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: entetes,
              data: tableau,
              border: null,
              headerStyle: pw.TextStyle(color: _ardoise, fontSize: 9, fontWeight: pw.FontWeight.bold),
              cellStyle: const pw.TextStyle(color: _encre, fontSize: 9),
              headerDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _ligne))),
              rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _ligne, width: 0.5))),
              cellAlignments: {entetes.length - 1: pw.Alignment.centerRight},
              headerAlignments: {entetes.length - 1: pw.Alignment.centerRight},
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }
}
