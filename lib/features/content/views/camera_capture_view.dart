import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../l10n/l10n.dart';

enum _Decision { use, retake }

/// NATIVE: Kamera (image_picker).
/// Alur: buka kamera -> ambil foto -> PREVIEW -> "Gunakan foto" atau "Ulangi".
/// Mengembalikan file foto yang disetujui pengguna, atau null jika dibatalkan.
/// Foto dikecilkan (maks 1600 px, kualitas 85) langsung oleh plugin native
/// supaya ukuran unggahan kecil.
Future<File?> captureAsset(BuildContext context, ImageSource source) async {
  final picker = ImagePicker();

  while (true) {
    XFile? shot;
    try {
      // NATIVE: memanggil aplikasi kamera (atau galeri) milik sistem.
      shot = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              context.l10n.cameraOpenFailed),
        ));
      }
      return null;
    }
    if (shot == null || !context.mounted) return null;

    final path = shot.path;
    final decision = await Navigator.of(context).push<_Decision>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _PreviewView(
          file: File(path),
          retakeLabel: source == ImageSource.camera ? context.l10n.retake : context.l10n.chooseAnother,
        ),
      ),
    );

    if (decision == _Decision.use) return File(path);
    if (decision != _Decision.retake) return null; // ditutup = batal
    if (!context.mounted) return null;
  }
}

/// Layar preview hasil foto sebelum dijadikan aset konten.
class _PreviewView extends StatelessWidget {
  const _PreviewView({required this.file, required this.retakeLabel});

  final File file;
  final String retakeLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Preview',
            style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                child: Center(child: Image.file(file)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => Navigator.pop(context, _Decision.retake),
                      child: Text(retakeLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, _Decision.use),
                      child: Text(context.l10n.usePhoto),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}