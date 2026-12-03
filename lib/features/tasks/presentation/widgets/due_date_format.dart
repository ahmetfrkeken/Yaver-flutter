import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';

/// "Bugün", "Yarın", "Dün", aynı yılsa "5 Ara", değilse "5 Ara 2027"
String formatDueDate(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toString();
  final today = DateUtils.dateOnly(DateTime.now());
  final difference = DateUtils.dateOnly(date).difference(today).inDays;

  return switch (difference) {
    0 => l10n.today,
    1 => l10n.tomorrow,
    -1 => l10n.yesterday,
    _ when date.year == today.year => DateFormat.MMMd(locale).format(date),
    _ => DateFormat.yMMMd(locale).format(date),
  };
}
