import 'package:flutter/material.dart';

/// Uygulamadaki tüm sabit renkler. Ekranlarda `Color(0x...)` yazılmaz;
/// ya buradan ya da `Theme.of(context).colorScheme` üzerinden okunur.
class AppColors {
  AppColors._();

  /// Material 3 paleti bu renkten türetilir (primary, container, surface…)
  static const Color seed = Color(0xFF2E5BBA);

  static const Color success = Color(0xFF2E7D32);
  static const Color danger = Color(0xFFC62828);

  /// Kategori renk seçenekleri (açık ve koyu temada okunabilir tonlar)
  static const List<Color> categoryPalette = [
    Color(0xFF3366CC), // mavi
    Color(0xFF2E7D32), // yeşil
    Color(0xFFEF6C00), // turuncu
    Color(0xFFC62828), // kırmızı
    Color(0xFF6A1B9A), // mor
    Color(0xFF00838F), // camgöbeği
    Color(0xFFAD1457), // pembe
    Color(0xFF6D4C41), // kahverengi
  ];
}
