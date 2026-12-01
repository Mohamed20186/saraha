import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../l10n/app_localizations.dart';

/// Switches ar <-> en. Shows the name of the OTHER language.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: sl<LocaleCubit>().toggle,
        icon: const Icon(Icons.language),
        label: Text(context.tr('language')),
      );
}
