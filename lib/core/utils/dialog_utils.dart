import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class DialogUtils {
  DialogUtils._();

  static void showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Onay/red diyaloğu. Onaylanırsa true, vazgeçilirse false/null döner.
  static Future<bool?> showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String confirmText,
    IconData? icon,
    bool isDestructive = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = isDestructive ? colorScheme.error : colorScheme.primary;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: icon != null ? Icon(icon, color: accent, size: 32) : null,
        title: Text(title, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: accent),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }
}
