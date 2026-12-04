import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme.dart';

/// Saisie d'un numéro mobile camerounais : préfixe +237 fixe, clavier
/// numérique, 9 chiffres au plus, groupés comme on les dicte
/// (`6 77 12 34 56`). La valeur se lit avec `NumeroCameroun.lire`.
class NumeroField extends StatelessWidget {
  const NumeroField({
    required this.controller,
    this.errorText,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.phone,
      textInputAction: textInputAction,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [NumeroCamerounFormatter()],
      style: AppTypography.body.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      decoration: InputDecoration(
        hintText: '6 77 12 34 56',
        errorText: errorText,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: AppSpacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('+237', style: AppTypography.body.copyWith(color: AppColors.slate)),
              const SizedBox(width: AppSpacing.xs),
              Container(width: 1, height: 20, color: AppColors.line),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

/// Garde 9 chiffres au plus (après retrait d'un éventuel indicatif 237
/// collé) et les groupe `6 77 12 34 56`. Le curseur reste en fin de saisie :
/// on tape un numéro d'un trait, on ne l'édite pas au milieu.
class NumeroCamerounFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue ancien, TextEditingValue nouveau) {
    var chiffres = nouveau.text.replaceAll(RegExp(r'\D'), '');
    if (chiffres.startsWith('00237')) {
      chiffres = chiffres.substring(5);
    } else if (chiffres.startsWith('237') && chiffres.length > 9) {
      chiffres = chiffres.substring(3);
    }
    if (chiffres.length > 9) chiffres = chiffres.substring(0, 9);
    final texte = grouper(chiffres);
    return TextEditingValue(
      text: texte,
      selection: TextSelection.collapsed(offset: texte.length),
    );
  }

  /// `677123456` → `6 77 12 34 56`, y compris en cours de saisie.
  static String grouper(String chiffres) {
    final tampon = StringBuffer();
    for (var i = 0; i < chiffres.length; i++) {
      if (i == 1 || i == 3 || i == 5 || i == 7) tampon.write(' ');
      tampon.write(chiffres[i]);
    }
    return tampon.toString();
  }
}
