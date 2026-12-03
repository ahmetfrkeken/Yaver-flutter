// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$TaskInputToJson(TaskInput instance) => <String, dynamic>{
  'title': instance.title,
  'note': instance.note,
  'dueDate': const DateOnlyConverter().toJson(instance.dueDate),
  'priority': _$TaskPriorityEnumMap[instance.priority]!,
  'categoryId': instance.categoryId,
  'tags': instance.tags,
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'LOW',
  TaskPriority.normal: 'NORMAL',
  TaskPriority.high: 'HIGH',
};
