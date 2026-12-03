import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

/// Halaman sementara untuk tab yang belum dikerjakan.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.title, required this.phase});

  final String title;
  final String phase;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(title, style: text.displaySmall),
              const SizedBox(height: 8),
              Text(context.l10n.comingSoon(phase), style: text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}