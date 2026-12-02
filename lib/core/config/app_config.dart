import 'dart:io';

import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// Build sırasında verilebilir: --dart-define=BASE_URL=https://api.yaver.com/
  /// Sonu mutlaka `/` ile bitmeli, endpoint path'leri `/` ile başlamaz.
  static const String _baseUrlFromEnv = String.fromEnvironment('BASE_URL');

  /// Verilmezse lokal backend kullanılır.
  /// Android emülatöründe bilgisayarın localhost'u 10.0.2.2'dir, iOS simülatöründe localhost'tur.
  static String get baseUrl {
    if (_baseUrlFromEnv.isNotEmpty) return _baseUrlFromEnv;
    return Platform.isAndroid ? 'http://10.0.2.2:8080/' : 'http://localhost:8080/';
  }

  /// Current build type ('release' or 'debug')
  static const String buildType = kReleaseMode ? 'release' : 'debug';

  /// Desteklenen diller (ilk eleman varsayılan)
  static const List<String> supportedLanguageCodes = ['tr', 'en'];
  static const String defaultLanguageCode = 'tr';
}
