import 'package:json_annotation/json_annotation.dart';

import '../../../../core/utils/json_converters.dart';
import 'task.dart';
import 'task_priority.dart';

part 'task_input.g.dart';

/// POST /tasks (yeni görev) ve PUT /tasks/{id} (formdan düzenleme) gövdesi.
/// PUT'ta tüm alanlar gönderilir; null olan alan backend'de boşaltılır. done değişmez.
@JsonSerializable(createFactory: false)
class TaskInput {
  final String title;
  final String? note;

  @DateOnlyConverter()
  final DateTime? dueDate;

  final TaskPriority priority;
  final int? categoryId;
  final List<String> tags;

  const TaskInput({
    required this.title,
    this.note,
    this.dueDate,
    this.priority = TaskPriority.normal,
    this.categoryId,
    this.tags = const [],
  });

  factory TaskInput.fromTask(Task task) => TaskInput(
        title: task.title,
        note: task.note,
        dueDate: task.dueDate,
        priority: task.priority,
        categoryId: task.categoryId,
        tags: task.tags,
      );

  Map<String, dynamic> toJson() => _$TaskInputToJson(this);
}
