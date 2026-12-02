import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../network/data_state.dart';

extension DataErrorText on DataError {
  /// Kullanıcıya gösterilecek metin:
  /// backend mesajı → bağlantı hatası metni → genel hata metni
  String userMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (message != null) return message!;
    if (isConnectionError) return l10n.connectionError;
    return l10n.anErrorOccurred;
  }
}
