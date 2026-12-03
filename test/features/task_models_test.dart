import 'package:flutter_test/flutter_test.dart';
import 'package:yaver/core/utils/color_utils.dart';
import 'package:yaver/features/tasks/data/models/task.dart';
import 'package:yaver/features/tasks/data/models/task_input.dart';
import 'package:yaver/features/tasks/data/models/task_priority.dart';
import 'package:yaver/features/tasks/presentation/providers/task_filter_provider.dart';
import 'package:yaver/features/tasks/presentation/widgets/tag_editor.dart';

void main() {
  /// Backend'in gerçekte döndürdüğü cevap biçimi
  final json = {
    'id': 7,
    'title': 'Rapor',
    'done': false,
    'note': 'Pazartesiye',
    'dueDate': '2026-12-31',
    'priority': 'HIGH',
    'categoryId': 3,
    'tags': ['acil', 'iş'],
    'createdAt': '2026-12-02T17:09:52.426641Z',
    'updatedAt': '2026-12-02T17:10:00Z',
  };

  test('Task backend JSON\'unu okur', () {
    final task = Task.fromJson(json);
    expect(task.dueDate, DateTime(2026, 12, 31));
    expect(task.priority, TaskPriority.high);
    expect(task.categoryId, 3);
    expect(task.tags, ['acil', 'iş']);
    expect(task.createdAt.isUtc, isTrue);
  });

  test('TaskInput backend\'in beklediği JSON\'u üretir', () {
    final input = TaskInput.fromTask(Task.fromJson(json));
    expect(input.toJson(), {
      'title': 'Rapor',
      'note': 'Pazartesiye',
      'dueDate': '2026-12-31',
      'priority': 'HIGH',
      'categoryId': 3,
      'tags': ['acil', 'iş'],
    });
  });

  test('boş alanlar null olarak gönderilir (PUT alanı boşaltır)', () {
    expect(const TaskInput(title: 'x').toJson(), {
      'title': 'x',
      'note': null,
      'dueDate': null,
      'priority': 'NORMAL',
      'categoryId': null,
      'tags': <String>[],
    });
  });

  test('TaskFilter kategori ve etikete göre süzer', () {
    final task = Task.fromJson(json);
    expect(const TaskFilter().matches(task), isTrue);
    expect(const TaskFilter(categoryId: 3).matches(task), isTrue);
    expect(const TaskFilter(categoryId: 4).matches(task), isFalse);
    expect(const TaskFilter(tag: 'ACIL').matches(task), isTrue);
    expect(const TaskFilter(categoryId: 3, tag: 'market').matches(task), isFalse);
  });

  test('normalizeTag # işaretini ve fazla boşlukları temizler', () {
    expect(normalizeTag('  #Acil   iş '), 'Acil iş');
    expect(normalizeTag('#'), isNull);
    expect(normalizeTag('   '), isNull);
  });

  test('ColorUtils hex dönüşümü', () {
    final color = ColorUtils.fromHex('#3366cc');
    expect(ColorUtils.toHex(color), '#3366CC');
  });
}
