import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../data/models/conversation.dart';

/// Backend yeni sohbete Türkçe "Yeni sohbet" başlığı yazar (ilk mesajla değişir); uygulama dilinde gösterilir.
const _backendNewConversationTitle = 'Yeni sohbet';

String conversationTitle(BuildContext context, Conversation conversation) =>
    conversation.title == _backendNewConversationTitle
    ? AppLocalizations.of(context)!.newConversation
    : conversation.title;

/// Bugünse "14:05", bu yılsa "5 Ara", değilse "5 Ara 2025"
String formatConversationTime(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toString();
  final local = time.toLocal();
  final now = DateTime.now();
  if (DateUtils.isSameDay(local, now)) return DateFormat.Hm(locale).format(local);
  if (local.year == now.year) return DateFormat.MMMd(locale).format(local);
  return DateFormat.yMMMd(locale).format(local);
}
