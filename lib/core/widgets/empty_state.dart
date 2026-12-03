import 'package:flutter/material.dart';

import 'buttons.dart';
import 'glow_orb.dart';

/// Orb kecil + satu judul + teks bantuan + satu tombol aksi.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 36),
          const GlowOrb(size: 72, breathing: true),
          const SizedBox(height: 56),
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: 220,
              child: InkButton(label: actionLabel!, onPressed: onAction),
            ),
          ],
        ],
      ),
    );
  }
}// Empty State Widget Placeholder
