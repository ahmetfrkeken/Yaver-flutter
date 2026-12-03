import 'package:json_annotation/json_annotation.dart';

import '../../../../core/utils/json_converters.dart';
import 'task_priority.dart';

part 'task.g.dart';

@JsonSerializable()
class Task {
  final int id;
  final String title;
  final bool done;
  final String? note;

  /// Saatsiz gün (yerel). Yoksa null.
  @DateOnlyConverter()
  final DateTime? dueDate;

  final TaskPriority priority;
  final int? categoryId;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Task({
    required this.id,
    required this.title,
    required this.done,
    this.note,
    this.dueDate,
    this.priority = TaskPriority.normal,
    this.categoryId,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
  Map<String, dynamic> toJson() => _$TaskToJson(this);

  /// Listeden tamamlama (iyimser güncelleme) için yeterli. Diğer alanlar formdan PUT ile değişir.
  Task copyWith({bool? done}) => Task(
        id: id,
        title: title,
        done: done ?? this.done,
        note: note,
        dueDate: dueDate,
        priority: priority,
        categoryId: categoryId,
        tags: tags,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  /// Son tarihi bugünden önce olan ve tamamlanmamış görev
  bool isOverdue(DateTime today) => !done && dueDate != null && dueDate!.isBefore(today);
}

/// Yapılacaklar sırası: son tarihi yakın olan önce (tarihsizler sonda),
/// sonra yüksek öncelik, sonra en yeni.
int compareTasks(Task a, Task b) {
  if (a.dueDate != b.dueDate) {
    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;
    final byDate = a.dueDate!.compareTo(b.dueDate!);
    if (byDate != 0) return byDate;
  }
  final byPriority = b.priority.index.compareTo(a.priority.index);
  if (byPriority != 0) return byPriority;
  return b.id.compareTo(a.id);
}
