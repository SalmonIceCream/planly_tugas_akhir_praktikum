import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import 'camera_capture_view.dart';
import '../../../l10n/l10n.dart';

/// Bagian "Aset visual" di form konten: thumbnail + tombol kamera / galeri / hapus.
/// Foto baru ditahan di memori form (`file`) dan baru diunggah saat konten disimpan.
class AssetPicker extends StatelessWidget {
  const AssetPicker({
    super.key,
    required this.file,
    required this.url,
    required this.onPicked,
    required this.onRemove,
  });

  final File? file; // foto baru yang belum diunggah
  final String? url; // aset yang sudah tersimpan
  final ValueChanged<File> onPicked;
  final VoidCallback onRemove;

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final picked = await captureAsset(context, source);
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasAsset = file != null || url != null;

    Widget placeholder(IconData icon, String label) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: AppColors.inkSoft),
          const SizedBox(height: 8),
          Text(label, style: text.bodyMedium),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 180,
            width: double.infinity,
            color: AppColors.surface,
            child: file != null
                ? Image.file(file!, fit: BoxFit.cover)
                : url != null
                ? Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder(
                  Icons.broken_image_outlined, context.l10n.photoLoadFailed),
            )
                : placeholder(
                Icons.add_photo_alternate_outlined, context.l10n.noPhotoYet),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: () => _pick(context, ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(hasAsset ? context.l10n.retakePhoto : context.l10n.takePhoto),
            ),
            OutlinedButton.icon(
              onPressed: () => _pick(context, ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(context.l10n.gallery),
            ),
            if (hasAsset)
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(context.l10n.delete),
              ),
          ],
        ),
      ],
    );
  }
}