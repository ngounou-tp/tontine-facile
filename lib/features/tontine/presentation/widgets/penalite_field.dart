import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../domain/enums/regle_penalite.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/assistant.dart' show ChoixCartes;
import '../../../../shared/widgets/labeled_field.dart';

/// Valeur portée par [PenaliteField] : la règle, sa valeur (montant ou
/// pourcentage selon la règle — `null` tant que non renseignée ou que la
/// règle est [ReglePenalite.aucune]) et le délai de grâce en jours.
typedef PenaliteValue = ({
  ReglePenalite regle,
  int? valeurPenalite,
  int delaiGraceJours,
});

/// Sélecteur de la règle de pénalité de retard (`ReglePenalite`), de sa
/// valeur (montant ou pourcentage, masquée si [ReglePenalite.aucune]) et du
/// délai de grâce avant application (voir `ValidationTontine` : 0 à 30
/// jours, et une valeur strictement positive exigée dès qu'une pénalité est
/// active).
///
/// Gère son propre état interne à partir de [initialValue] ; appelle
/// [onChanged] à chaque saisie, même incomplète — la validation finale (avant
/// de passer à l'étape suivante) reste à la charge de l'écran appelant.
///
/// Les trois règles sont visibles en cartes ; [afficherErreurs] montre les
/// erreurs sous les champs (étape déjà quittée).
class PenaliteField extends StatefulWidget {
  const PenaliteField({required this.initialValue, required this.onChanged, this.afficherErreurs = false, super.key});

  final PenaliteValue initialValue;
  final ValueChanged<PenaliteValue> onChanged;
  final bool afficherErreurs;

  @override
  State<PenaliteField> createState() => _PenaliteFieldState();
}

class _PenaliteFieldState extends State<PenaliteField> {
  late ReglePenalite _regle;
  late final TextEditingController _valeurController;
  late final TextEditingController _delaiController;

  @override
  void initState() {
    super.initState();
    _regle = widget.initialValue.regle;
    _valeurController = TextEditingController(
      text: widget.initialValue.valeurPenalite?.toString() ?? '',
    );
    _delaiController = TextEditingController(text: '${widget.initialValue.delaiGraceJours}');
  }

  @override
  void dispose() {
    _valeurController.dispose();
    _delaiController.dispose();
    super.dispose();
  }

  void _emettre() {
    widget.onChanged((
      regle: _regle,
      valeurPenalite: _regle == ReglePenalite.aucune ? null : int.tryParse(_valeurController.text),
      delaiGraceJours: int.tryParse(_delaiController.text) ?? 0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final valeur = int.tryParse(_valeurController.text);
    final delai = int.tryParse(_delaiController.text);
    final erreurValeur = widget.afficherErreurs && _regle != ReglePenalite.aucune && (valeur == null || valeur <= 0)
        ? l10n.createErrorPenaltyValue
        : null;
    final erreurDelai = widget.afficherErreurs && (delai == null || delai < 0 || delai > 30) ? l10n.createErrorGraceDays : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.fieldPenaltyRule, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        ChoixCartes<ReglePenalite>(
          colonnes: 3,
          options: [
            for (final r in ReglePenalite.values)
              (
                valeur: r,
                titre: r.label(l10n),
                texte: null,
                icone: switch (r) {
                  ReglePenalite.aucune => Icons.block_rounded,
                  ReglePenalite.forfaitaire => Icons.payments_outlined,
                  _ => Icons.percent_rounded,
                },
              ),
          ],
          valeur: _regle,
          onChanged: (r) {
            setState(() => _regle = r);
            _emettre();
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            if (_regle != ReglePenalite.aucune)
              SizedBox(
                width: 240,
                child: LabeledField(
                  label: _regle == ReglePenalite.forfaitaire ? l10n.fieldPenaltyAmount : l10n.fieldPenaltyPercent,
                  child: TextFormField(
                    controller: _valeurController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(errorText: erreurValeur, suffixText: _regle == ReglePenalite.forfaitaire ? 'FCFA' : '%'),
                    onChanged: (_) {
                      setState(() {});
                      _emettre();
                    },
                  ),
                ),
              ),
            SizedBox(
              width: 240,
              child: LabeledField(
                label: l10n.fieldGraceDays,
                child: TextFormField(
                  controller: _delaiController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(errorText: erreurDelai),
                  onChanged: (_) {
                    setState(() {});
                    _emettre();
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
