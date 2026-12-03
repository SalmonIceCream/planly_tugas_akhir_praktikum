import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_tokens.dart';

Widget _label(BuildContext context, String label, IconData? icon, Color color) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    if (icon != null) ...[Icon(icon, size: 20, color: color), const SizedBox(width: 8)],
    Text(label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 15, color: color)),
  ],
);

/// Tombol utama: pill gradien oranye, tinggi 56. Dipakai untuk aksi utama.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading; // true = spinner & tombol nonaktif

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: AppGradients.of(context).ctaButton,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: AppShadows.orange,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: loading
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
                  : _label(context, label, icon, Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol hitam (ink) untuk aksi sekunder yang tegas, mis. "Get Started".
class InkButton extends StatelessWidget {
  const InkButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: AppColors.ink),
        onPressed: onPressed,
        child: _label(context, label, icon, AppColors.onInk),
      ),
    );
  }
}

/// Tombol outline pill, mis. "Cancel" atau opsi biometrik.
class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: _label(context, label, icon, AppColors.ink),
      ),
    );
  }
}