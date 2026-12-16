import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../domain/enums/jour_semaine.dart';
import '../../../../domain/enums/occurrence_mensuelle.dart';
import '../../../../domain/value_objects/regle_periodicite.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/choix_deroulant.dart';
import '../../../../shared/widgets/labeled_field.dart';

enum _TypePeriodicite {
  tousLesNJours,
  chaqueSemaine,
  toutesLesDeuxSemaines,
  chaqueMoisJourFixe,
  chaqueMoisSemaine;

  String label(AppLocalizations l10n) => switch (this) {
        tousLesNJours => l10n.periodTypeEveryNDays,
        chaqueSemaine => l10n.periodTypeWeekly,
        toutesLesDeuxSemaines => l10n.periodTypeBiweekly,
        chaqueMoisJourFixe => l10n.periodTypeMonthlyDay,
        chaqueMoisSemaine => l10n.periodTypeMonthlyWeekday,
      };
}

_TypePeriodicite _typeDe(ReglePeriodicite regle) => switch (regle) {
      RegleTousLesNJours() => _TypePeriodicite.tousLesNJours,
      RegleChaqueSemaine() => _TypePeriodicite.chaqueSemaine,
      RegleToutesLesDeuxSemaines() => _TypePeriodicite.toutesLesDeuxSemaines,
      RegleChaqueMoisJourFixe() => _TypePeriodicite.chaqueMoisJourFixe,
      RegleChaqueMoisSemaine() => _TypePeriodicite.chaqueMoisSemaine,
    };

/// Sélecteur de la règle de périodicité des échéances (`ReglePeriodicite`) :
/// choix du type, puis des paramètres propres à ce type.
///
/// Gère son propre état interne (contrôleurs de texte, sélections) à partir
/// de [initialValue] ; n'appelle [onChanged] que lorsque la saisie produit
/// une règle valide — en particulier, ne construit jamais
/// `ReglePeriodicite.tousLesNJours` avec une valeur ≤ 0, ce qui déclencherait
/// l'assertion du constructeur.
///
/// Toutes les options sont visibles d'emblée (cartes, puces) : aucune liste
/// déroulante ne cache le choix. [onValide] dit si la saisie forme une règle.
class PeriodiciteField extends StatefulWidget {
  const PeriodiciteField({required this.initialValue, required this.onChanged, this.onValide, super.key});

  final ReglePeriodicite initialValue;
  final ValueChanged<ReglePeriodicite> onChanged;
  final ValueChanged<bool>? onValide;

  @override
  State<PeriodiciteField> createState() => _PeriodiciteFieldState();
}

class _PeriodiciteFieldState extends State<PeriodiciteField> {
  late _TypePeriodicite _type;
  late final TextEditingController _joursController;
  late final TextEditingController _jourMoisController;
  late JourSemaine _jourSemaine;
  late OccurrenceMensuelle _occurrence;

  @override
  void initState() {
    super.initState();
    final regle = widget.initialValue;
    _type = _typeDe(regle);
    _joursController = TextEditingController(
      text: regle is RegleTousLesNJours ? '${regle.jours}' : '7',
    );
    _jourMoisController = TextEditingController(
      text: regle is RegleChaqueMoisJourFixe ? '${regle.jour}' : '1',
    );
    _jourSemaine = switch (regle) {
      RegleChaqueSemaine(:final jour) => jour,
      RegleToutesLesDeuxSemaines(:final jour) => jour,
      RegleChaqueMoisSemaine(:final jour) => jour,
      _ => JourSemaine.lundi,
    };
    _occurrence = regle is RegleChaqueMoisSemaine ? regle.occurrence : OccurrenceMensuelle.premier;
  }

  @override
  void dispose() {
    _joursController.dispose();
    _jourMoisController.dispose();
    super.dispose();
  }

  void _emettre() {
    final regle = switch (_type) {
      _TypePeriodicite.tousLesNJours => _tousLesNJours(),
      _TypePeriodicite.chaqueSemaine => ReglePeriodicite.chaqueSemaine(_jourSemaine),
      _TypePeriodicite.toutesLesDeuxSemaines =>
        ReglePeriodicite.toutesLesDeuxSemaines(_jourSemaine),
      _TypePeriodicite.chaqueMoisJourFixe => _chaqueMoisJourFixe(),
      _TypePeriodicite.chaqueMoisSemaine =>
        ReglePeriodicite.chaqueMoisSemaine(_occurrence, _jourSemaine),
    };
    if (regle != null) widget.onChanged(regle);
    widget.onValide?.call(regle != null);
  }

  ReglePeriodicite? _tousLesNJours() {
    final jours = int.tryParse(_joursController.text);
    if (jours == null || jours <= 0) return null;
    return ReglePeriodicite.tousLesNJours(jours);
  }

  ReglePeriodicite? _chaqueMoisJourFixe() {
    final jour = int.tryParse(_jourMoisController.text);
    if (jour == null || jour < 1 || jour > 31) return null;
    return ReglePeriodicite.chaqueMoisJourFixe(jour);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.fieldFrequency, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        // Cinq rythmes : un menu déroulant plutôt qu'une pile de cartes.
        ChoixDeroulant<_TypePeriodicite>(
          semantique: l10n.fieldFrequency,
          options: [
            for (final t in _TypePeriodicite.values)
              (valeur: t, titre: t.label(l10n), texte: null, icone: _icone(t)),
          ],
          valeur: _type,
          onChanged: (t) {
            setState(() => _type = t);
            _emettre();
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        ..._champsSpecifiques(),
      ],
    );
  }

  static IconData _icone(_TypePeriodicite t) => switch (t) {
        _TypePeriodicite.tousLesNJours => Icons.repeat_rounded,
        _TypePeriodicite.chaqueSemaine => Icons.view_week_outlined,
        _TypePeriodicite.toutesLesDeuxSemaines => Icons.date_range_outlined,
        _TypePeriodicite.chaqueMoisJourFixe => Icons.calendar_month_outlined,
        _TypePeriodicite.chaqueMoisSemaine => Icons.event_repeat_outlined,
      };

  List<Widget> _champsSpecifiques() {
    final l10n = context.l10n;
    switch (_type) {
      case _TypePeriodicite.tousLesNJours:
        return [_champEntier(l10n.fieldDaysBetweenDueDates, _joursController, (n) => n > 0, l10n.periodErrorDays)];
      case _TypePeriodicite.chaqueSemaine:
      case _TypePeriodicite.toutesLesDeuxSemaines:
        return [_champJourSemaine()];
      case _TypePeriodicite.chaqueMoisJourFixe:
        return [_champEntier(l10n.fieldDayOfMonth, _jourMoisController, (n) => n >= 1 && n <= 31, l10n.periodErrorDayOfMonth)];
      case _TypePeriodicite.chaqueMoisSemaine:
        return [_champOccurrence(), const SizedBox(height: AppSpacing.lg), _champJourSemaine()];
    }
  }

  Widget _champEntier(String label, TextEditingController controller, bool Function(int) accepte, String erreur) {
    final n = int.tryParse(controller.text);
    final invalide = n == null || !accepte(n);
    return LabeledField(
      label: label,
      // Un nombre court : un champ court, pas toute la largeur de la carte.
      child: Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
        width: 200,
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(errorText: invalide ? erreur : null),
          onChanged: (_) {
            setState(() {});
            _emettre();
          },
        ),
      ),
      ),
    );
  }

  Widget _champJourSemaine() {
    final l10n = context.l10n;
    return LabeledField(
      label: l10n.fieldWeekday,
      child: _Puces<JourSemaine>(
        valeurs: JourSemaine.values,
        libelle: (j) => j.label(l10n),
        valeur: _jourSemaine,
        onChanged: (j) {
          setState(() => _jourSemaine = j);
          _emettre();
        },
      ),
    );
  }

  Widget _champOccurrence() {
    final l10n = context.l10n;
    return LabeledField(
      label: l10n.fieldOccurrenceInMonth,
      child: _Puces<OccurrenceMensuelle>(
        valeurs: OccurrenceMensuelle.values,
        libelle: (o) => o.label(l10n),
        valeur: _occurrence,
        onChanged: (o) {
          setState(() => _occurrence = o);
          _emettre();
        },
      ),
    );
  }
}

/// Puces de choix, toutes visibles : le choix courant en encre.
class _Puces<T> extends StatelessWidget {
  const _Puces({required this.valeurs, required this.libelle, required this.valeur, required this.onChanged});

  final List<T> valeurs;
  final String Function(T) libelle;
  final T valeur;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final v in valeurs)
          ChoiceChip(
            label: Text(libelle(v)),
            selected: v == valeur,
            showCheckmark: false,
            selectedColor: AppColors.ink,
            backgroundColor: AppColors.surface,
            side: BorderSide(color: v == valeur ? AppColors.ink : AppColors.line),
            labelStyle: AppTypography.label.copyWith(color: v == valeur ? AppColors.surface : AppColors.ink, fontWeight: FontWeight.w600),
            onSelected: (_) => onChanged(v),
          ),
      ],
    );
  }
}
