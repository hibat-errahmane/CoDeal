import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/locale/locale_cubit.dart';
import '../l10n/l10n.dart';
import 'package:codeal/core/theme/app_colors.dart';

/// Compact AppBar action button to toggle between English and Arabic.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final currentCode = context.watch<LocaleCubit>().state.languageCode;
    final nextLabel = currentCode == 'ar' ? 'EN' : 'العربية';

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: TextButton.icon(
        onPressed: () => context.read<LocaleCubit>().toggleLocale(),
        icon: const Icon(
          Icons.language,
          size: 18,
          color: AppColors.primary,
        ),
        label: Text(
          nextLabel,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// Shows a modal bottom sheet allowing the user to pick English or Arabic.
Future<void> showLanguagePickerSheet(BuildContext context) async {
  final l10n = context.l10n;
  final cubit = context.read<LocaleCubit>();
  final currentCode = cubit.state.languageCode;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Text(
                  l10n.selectLanguage,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.language,
                  color: AppColors.primary,
                ),
                title: Text(l10n.english),
                trailing: currentCode == 'en'
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () {
                  cubit.setLocale(const Locale('en'));
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.language,
                  color: AppColors.primary,
                ),
                title: Text(l10n.arabic),
                trailing: currentCode == 'ar'
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () {
                  cubit.setLocale(const Locale('ar'));
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
