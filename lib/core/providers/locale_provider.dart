import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/app_config.dart';
import '../storage/storage_utils.dart';

part 'locale_provider.g.dart';

/// Seçili dil. MaterialApp bunu izler; değişince tüm uygulama yeni dille çizilir.
/// AuthInterceptor da aynı kodu Accept-Language olarak gönderir.
@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Locale build() {
    final saved = StorageUtils.getLanguageCode();
    if (saved != null && AppConfig.supportedLanguageCodes.contains(saved)) {
      return Locale(saved);
    }
    return const Locale(AppConfig.defaultLanguageCode);
  }

  Future<void> setLocale(String languageCode) async {
    await StorageUtils.setLanguageCode(languageCode);
    state = Locale(languageCode);
  }
}
