/// Libellés traduits des notions du domaine (jours, périodicités, pénalités,
/// modes de parts). Le domaine reste sans texte : c'est ici, et nulle part
/// ailleurs, qu'une valeur métier devient une phrase lisible.
library;

import '../domain/entities/marche.dart';
import '../domain/enums/categorie_boutique.dart';
import '../domain/enums/jour_semaine.dart';
import '../domain/enums/mode_parts.dart';
import '../domain/enums/occurrence_mensuelle.dart';
import '../domain/enums/operateur_mobile_money.dart';
import '../domain/enums/regle_penalite.dart';
import '../domain/enums/role_membre.dart';
import '../domain/enums/type_groupe.dart';
import '../domain/value_objects/regle_periodicite.dart';
import 'l10n.dart';

extension JourSemaineLabel on JourSemaine {
  /// « Lundi » / « Monday ».
  String label(AppLocalizations l10n) => switch (this) {
        JourSemaine.lundi => l10n.weekdayMonday,
        JourSemaine.mardi => l10n.weekdayTuesday,
        JourSemaine.mercredi => l10n.weekdayWednesday,
        JourSemaine.jeudi => l10n.weekdayThursday,
        JourSemaine.vendredi => l10n.weekdayFriday,
        JourSemaine.samedi => l10n.weekdaySaturday,
        JourSemaine.dimanche => l10n.weekdaySunday,
      };

  /// Forme utilisée au milieu d'une phrase : minuscule en français
  /// (« chaque lundi »), majuscule en anglais (« every Monday »).
  String labelInSentence(AppLocalizations l10n) {
    final texte = label(l10n);
    return l10n.localeName == 'fr' ? texte.toLowerCase() : texte;
  }
}

extension OccurrenceMensuelleLabel on OccurrenceMensuelle {
  String label(AppLocalizations l10n) => switch (this) {
        OccurrenceMensuelle.premier => l10n.occurrenceFirst,
        OccurrenceMensuelle.deuxieme => l10n.occurrenceSecond,
        OccurrenceMensuelle.troisieme => l10n.occurrenceThird,
        OccurrenceMensuelle.quatrieme => l10n.occurrenceFourth,
        OccurrenceMensuelle.dernier => l10n.occurrenceLast,
      };
}

extension ModePartsLabel on ModeParts {
  String label(AppLocalizations l10n) => switch (this) {
        ModeParts.montantFixe => l10n.sharesModeFixed,
        ModeParts.proportionnel => l10n.sharesModeProportional,
        ModeParts.partEgale => l10n.sharesModeEqual,
      };

  String description(AppLocalizations l10n) => switch (this) {
        ModeParts.montantFixe => l10n.sharesModeFixedDescription,
        ModeParts.proportionnel => l10n.sharesModeProportionalDescription,
        ModeParts.partEgale => l10n.sharesModeEqualDescription,
      };
}

extension ReglePenaliteLabel on ReglePenalite {
  String label(AppLocalizations l10n) => switch (this) {
        ReglePenalite.aucune => l10n.penaltyNone,
        ReglePenalite.forfaitaire => l10n.penaltyFlat,
        ReglePenalite.proportionnelle => l10n.penaltyProportional,
      };
}

/// « Chaque lundi », « Every 7 days », « First Monday of the month »…
String periodiciteLabel(ReglePeriodicite regle, AppLocalizations l10n) => switch (regle) {
      RegleTousLesNJours(:final jours) => l10n.periodEveryNDays(jours),
      RegleChaqueSemaine(:final jour) => l10n.periodWeekly(jour.labelInSentence(l10n)),
      RegleToutesLesDeuxSemaines(:final jour) => l10n.periodBiweekly(jour.labelInSentence(l10n)),
      RegleChaqueMoisJourFixe(:final jour) => l10n.periodMonthlyDay(jour),
      RegleChaqueMoisSemaine(:final occurrence, :final jour) =>
        l10n.periodMonthlyWeekday(occurrence.label(l10n), jour.labelInSentence(l10n)),
    };

extension RoleMembreLabel on RoleMembre {
  String label(AppLocalizations l10n) => switch (this) {
        RoleMembre.proprietaire => l10n.roleOwner,
        RoleMembre.president => l10n.rolePresident,
        RoleMembre.tresorier => l10n.roleTreasurer,
        RoleMembre.commissaire => l10n.roleAuditor,
        RoleMembre.membre => l10n.roleMember,
      };
}

extension TypeGroupeLabel on TypeGroupe {
  String label(AppLocalizations l10n) => switch (this) {
        TypeGroupe.tontine => l10n.groupTypeTontine,
        TypeGroupe.caisse => l10n.groupTypeSavings,
        TypeGroupe.commerce => l10n.groupTypeShop,
      };
}

extension CategorieBoutiqueLabel on CategorieBoutique {
  String label(AppLocalizations l10n) => switch (this) {
        CategorieBoutique.electromenager => l10n.categoryAppliances,
        CategorieBoutique.telephonie => l10n.categoryPhones,
        CategorieBoutique.modeBeaute => l10n.categoryFashion,
        CategorieBoutique.maison => l10n.categoryHome,
        CategorieBoutique.alimentation => l10n.categoryFood,
        CategorieBoutique.materiaux => l10n.categoryBuilding,
        CategorieBoutique.services => l10n.categoryServices,
        CategorieBoutique.autre => l10n.categoryOther,
      };
}

extension OperateurMobileMoneyLabel on OperateurMobileMoney {
  String label(AppLocalizations l10n) => switch (this) {
        OperateurMobileMoney.mtn => l10n.operatorMtn,
        OperateurMobileMoney.orange => l10n.operatorOrange,
      };
}

extension StatutCommandeLabel on StatutCommande {
  String label(AppLocalizations l10n) => switch (this) {
        StatutCommande.enAttente => l10n.orderStatusPending,
        StatutCommande.refusee => l10n.orderStatusRejected,
        StatutCommande.annulee => l10n.orderStatusCancelled,
        StatutCommande.enCours => l10n.orderStatusActive,
        StatutCommande.soldee => l10n.orderStatusPaid,
        StatutCommande.livree => l10n.orderStatusDelivered,
        StatutCommande.litige => l10n.orderStatusDisputed,
      };
}

extension StatutPaiementCommandeLabel on StatutPaiementCommande {
  String label(AppLocalizations l10n) => switch (this) {
        StatutPaiementCommande.enAttente => l10n.paymentStatusPending,
        StatutPaiementCommande.confirme => l10n.paymentStatusConfirmed,
        StatutPaiementCommande.conteste => l10n.paymentStatusContested,
        StatutPaiementCommande.sequestre => l10n.paymentStatusEscrow,
        StatutPaiementCommande.verse => l10n.paymentStatusReleased,
        StatutPaiementCommande.rembourse => l10n.paymentStatusRefunded,
      };
}

extension PeriodiciteAchatLabel on PeriodiciteAchat {
  /// « 6 × 30 000 FCFA par mois ».
  String plan(AppLocalizations l10n, int echeances, String montant) => switch (this) {
        PeriodiciteAchat.hebdomadaire => l10n.planWeekly(echeances, montant),
        PeriodiciteAchat.mensuelle => l10n.planMonthly(echeances, montant),
      };

  String label(AppLocalizations l10n) => switch (this) {
        PeriodiciteAchat.hebdomadaire => l10n.periodicityWeekly,
        PeriodiciteAchat.mensuelle => l10n.periodicityMonthly,
      };
}

extension ModePaiementLabel on ModePaiement {
  String label(AppLocalizations l10n) => switch (this) {
        ModePaiement.application => l10n.paymentModeApp,
        ModePaiement.horsApplication => l10n.paymentModeOffApp,
        ModePaiement.especes => l10n.paymentModeCash,
      };
}

extension PolitiqueAnnulationLabel on PolitiqueAnnulation {
  String label(AppLocalizations l10n) => switch (this) {
        PolitiqueAnnulation.remboursementIntegral => l10n.policyFullRefund,
        PolitiqueAnnulation.remboursementMoinsFrais => l10n.policyRefundMinusFee,
        PolitiqueAnnulation.avoir => l10n.policyCredit,
      };

  /// Ce qui arrive à l'argent payé, en une phrase.
  String description(AppLocalizations l10n, int pourcentage) => switch (this) {
        PolitiqueAnnulation.remboursementIntegral => l10n.policyFullRefundText,
        PolitiqueAnnulation.remboursementMoinsFrais => l10n.policyRefundMinusFeeText(pourcentage),
        PolitiqueAnnulation.avoir => l10n.policyCreditText,
      };
}

extension StatutPenaliteLabel on StatutPenalite {
  String label(AppLocalizations l10n) => switch (this) {
        StatutPenalite.due => l10n.feeStatusDue,
        StatutPenalite.contestee => l10n.feeStatusContested,
        StatutPenalite.annulee => l10n.feeStatusWaived,
      };
}
