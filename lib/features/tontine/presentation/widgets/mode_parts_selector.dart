import 'package:flutter/material.dart';

import '../../../../domain/enums/mode_parts.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/assistant.dart' show ChoixCartes;

/// Sélecteur du mode de répartition des parts fractionnaires d'un nom (voir
/// `ModeParts`). Entièrement contrôlé : [value]/[onChanged].
class ModePartsSelector extends StatelessWidget {
  const ModePartsSelector({required this.value, required this.onChanged, super.key});

  final ModeParts value;
  final ValueChanged<ModeParts> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Les modes, chacun avec son explication, tous visibles.
    return ChoixCartes<ModeParts>(
      colonnes: 1,
      options: [
        for (final mode in ModeParts.values) (valeur: mode, titre: mode.label(l10n), texte: mode.description(l10n), icone: null),
      ],
      valeur: value,
      onChanged: onChanged,
    );
  }
}
