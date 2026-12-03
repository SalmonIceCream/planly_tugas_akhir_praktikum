import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Bottom sheet standar: radius 32 di atas, drag handle, permukaan putih.
/// Dipakai untuk reschedule, filter, dan quick create.
Future<T?> showAppBottomSheet<T>(
    BuildContext context, {
      required WidgetBuilder builder,
    }) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        0,
        AppSpacing.xxl,
        AppSpacing.xxl + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: builder(ctx),
    ),
  );
}