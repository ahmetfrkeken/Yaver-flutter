import 'package:json_annotation/json_annotation.dart';

/// Backend'in saatsiz tarih alanları ("2026-12-31") ile yerel gün arasında çevirir.
/// Saat dilimi kayması olmasın diye UTC'ye çevrilmez, gün olarak kalır.
class DateOnlyConverter implements JsonConverter<DateTime?, String?> {
  const DateOnlyConverter();

  @override
  DateTime? fromJson(String? json) {
    if (json == null || json.isEmpty) return null;
    final parts = json.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  @override
  String? toJson(DateTime? date) {
    if (date == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
  }
}
