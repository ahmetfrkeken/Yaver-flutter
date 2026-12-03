import 'package:json_annotation/json_annotation.dart';

/// Backend'de "LOW" / "NORMAL" / "HIGH". Sıralama index'e göre yapılır (high en büyük).
@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum TaskPriority { low, normal, high }
