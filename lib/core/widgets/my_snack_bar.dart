import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';

/// App-wide snackbars so success/error feedback looks the same everywhere.
class MySnackBar extends SnackBar {
  const MySnackBar({super.key, required super.content});

  static void success(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
    bool clearOtherSnackBars = true,
  }) {
    if (clearOtherSnackBars) {
      ScaffoldMessenger.of(context).clearSnackBars();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.success,
        content: Text(message),
        duration: duration,
      ),
    );
  }

  static void error(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 6),
    bool clearOtherSnackBars = true,
  }) {
    if (clearOtherSnackBars) {
      ScaffoldMessenger.of(context).clearSnackBars();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.danger,
        content: Text(message),
        duration: duration,
      ),
    );
  }
}
