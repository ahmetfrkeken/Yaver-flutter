import 'dart:ui';

import 'package:json_annotation/json_annotation.dart';

import '../../../../core/utils/color_utils.dart';

part 'category.g.dart';

@JsonSerializable()
class Category {
  final int id;
  final String name;

  /// "#RRGGBB"
  final String color;

  const Category({required this.id, required this.name, required this.color});

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);

  Color get displayColor => ColorUtils.fromHex(color);
}

/// POST /categories ve PUT /categories/{id} gövdesi
@JsonSerializable(createFactory: false)
class CategoryInput {
  final String name;
  final String color;

  const CategoryInput({required this.name, required this.color});

  Map<String, dynamic> toJson() => _$CategoryInputToJson(this);
}
