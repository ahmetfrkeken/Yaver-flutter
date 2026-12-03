import 'package:flutter/material.dart';

/// Backend renkleri "#RRGGBB" olarak saklar.
class ColorUtils {
  ColorUtils._();

  static Color fromHex(String hex) {
    final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16) ?? 0x808080;
    return Color(0xFF000000 | value);
  }

  static String toHex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
