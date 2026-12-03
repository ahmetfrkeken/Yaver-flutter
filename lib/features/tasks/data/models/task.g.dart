// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Task _$TaskFromJson(Map<String, dynamic> json) => Task(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  done: json['done'] as bool,
  note: json['note'] as String?,
  dueDate: const DateOnlyConverter().fromJson(json['dueDate'] as String?),
  priority:
      $enumDecodeNullable(_$TaskPriorityEnumMap, json['priority']) ??
      TaskPriority.normal,
  categoryId: (json['categoryId'] as num?)?.toInt(),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$TaskToJson(Task instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'done': instance.done,
  'note': instance.note,
  'dueDate': const DateOnlyConverter().toJson(instance.dueDate),
  'priority': _$TaskPriorityEnumMap[instance.priority]!,
  'categoryId': instance.categoryId,
  'tags': instance.tags,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'LOW',
  TaskPriority.normal: 'NORMAL',
  TaskPriority.high: 'HIGH',
};
