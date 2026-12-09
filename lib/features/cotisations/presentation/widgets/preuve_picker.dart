import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';

/// Taille maximale d'une preuve compressée, en octets (150 Ko — voir
/// `Preuve`, stockée encodée en base64 dans Firestore).
const preuveTailleMaxOctets = 150 * 1024;

/// Sélecteur de preuve de paiement (photo) : capture ou choix depuis la
/// galerie, puis compression sous [preuveTailleMaxOctets] avant d'exposer
/// les octets via [onChanged]. Entièrement contrôlé — le formulaire
/// appelant reste responsable de l'encodage/l'enregistrement final
/// (`Preuve`).
class PreuvePicker extends StatefulWidget {
  const PreuvePicker({
    required this.onChanged,
    this.value,
    this.obligatoire = false,
    this.libelle,
    this.tailleMaxOctets = preuveTailleMaxOctets,
    super.key,
  });

  final Uint8List? value;
  final ValueChanged<Uint8List?> onChanged;

  /// Affiche « Preuve obligatoire » plutôt que « Preuve (optionnelle) ».
  final bool obligatoire;

  /// Titre au-dessus du sélecteur (photo d'un produit, de la remise…), à la
  /// place de « Preuve (obligatoire/optionnelle) ».
  final String? libelle;

  /// Taille visée après compression.
  final int tailleMaxOctets;

  @override
  State<PreuvePicker> createState() => _PreuvePickerState();
}

class _PreuvePickerState extends State<PreuvePicker> {
  var _enCours = false;
  String? _erreur;

  Future<void> _choisir(ImageSource source) async {
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      final fichier = await ImagePicker().pickImage(source: source, imageQuality: 90);
      if (fichier == null) {
        setState(() => _enCours = false);
        return;
      }
      final octets = await _compresser(await fichier.readAsBytes());
      widget.onChanged(octets);
    } catch (_) {
      setState(() => _erreur = context.l10n.proofImageError);
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  /// Réduit la qualité JPEG par paliers jusqu'à passer sous
  /// [preuveTailleMaxOctets] ; conserve le meilleur résultat obtenu si la
  /// limite reste hors d'atteinte (photo intrinsèquement très détaillée).
  ///
  /// Sur Windows et Linux, où la compression n'existe pas, l'image est
  /// gardée telle quelle si elle tient dans la limite.
  Future<Uint8List> _compresser(Uint8List original) async {
    var meilleur = original;
    for (final qualite in [85, 65, 45, 30, 15]) {
      final Uint8List compresse;
      try {
        compresse = await FlutterImageCompress.compressWithList(
          original,
          quality: qualite,
          minWidth: 1024,
          minHeight: 1024,
        );
      } on UnimplementedError {
        break;
      } on MissingPluginException {
        break;
      }
      if (compresse.lengthInBytes < meilleur.lengthInBytes) meilleur = compresse;
      if (compresse.lengthInBytes <= widget.tailleMaxOctets) return compresse;
    }
    if (meilleur.lengthInBytes > widget.tailleMaxOctets * 4) throw StateError('image trop lourde');
    return meilleur;
  }

  Future<void> _ouvrirChoix() async {
    // Ordinateur : pas d'appareil photo, on ouvre directement les fichiers.
    final picker = ImagePicker();
    if (!picker.supportsImageSource(ImageSource.camera)) {
      await _choisir(ImageSource.gallery);
      return;
    }
    final source = await montrerFeuille<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.cardRadius)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.proofTakePhoto),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.proofChooseFromGallery),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _choisir(source);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.libelle ?? (widget.obligatoire ? context.l10n.proofRequired : context.l10n.proofOptional),
          style: AppTypography.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.xs),
        if (widget.value != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            child: Stack(
              children: [
                Image.memory(widget.value!, height: 160, width: double.infinity, fit: BoxFit.cover),
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: CircleAvatar(
                    backgroundColor: AppColors.surface,
                    radius: 16,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      icon: const Icon(Icons.close, color: AppColors.danger),
                      tooltip: context.l10n.proofRemove,
                      onPressed: () => widget.onChanged(null),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: _enCours ? null : _ouvrirChoix,
            icon: _enCours
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_a_photo_outlined),
            label: Text(
              _enCours
                  ? context.l10n.proofCompressing
                  : widget.libelle == null
                      ? context.l10n.proofAdd
                      : context.l10n.photoAdd,
            ),
          ),
        if (_erreur != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(_erreur!, style: AppTypography.secondary.copyWith(color: AppColors.danger)),
        ],
      ],
    );
  }
}
