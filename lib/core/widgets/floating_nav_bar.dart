import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Navigasi bawah berbentuk pill putih melayang. Item aktif = lingkaran oranye
/// dengan ikon putih + label; item tidak aktif = ikon abu-abu.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.bodySmall;
    return Container(
      // Warna kanvas di belakang pill supaya konten yang digulir tidak tembus.
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenH, 4, AppSpacing.screenH, 16),
      child: SafeArea(
        top: false,
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: AppShadows.nav,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: i == currentIndex ? AppColors.primary : Colors.transparent,
                            shape: BoxShape.circle,
                            boxShadow: i == currentIndex ? AppShadows.orange : null,
                          ),
                          child: Icon(items[i].icon,
                              size: 22,
                              color: i == currentIndex ? Colors.white : AppColors.textTertiary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].label,
                          style: label?.copyWith(
                            fontSize: 11,
                            color: i == currentIndex ? AppColors.primary : AppColors.textTertiary,
                            fontWeight: i == currentIndex ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}