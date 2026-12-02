import 'package:flutter/material.dart';

/// Uygulamadaki tüm sabit renkler. Ekranlarda `Color(0x...)` yazılmaz;
/// ya buradan ya da `Theme.of(context).colorScheme` üzerinden okunur.
class AppColors {
  AppColors._();

  /// Material 3 paleti bu renkten türetilir (primary, container, surface…)
  static const Color seed = Color(0xFF2E5BBA);

  static const Color success = Color(0xFF2E7D32);
  static const Color danger = Color(0xFFC62828);
}
