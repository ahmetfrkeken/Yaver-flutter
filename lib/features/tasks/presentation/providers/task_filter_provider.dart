import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/task.dart';

part 'task_filter_provider.g.dart';

/// Görev listesinde seçili kategori ve/veya etiket. İkisi de null ise filtre yok.
class TaskFilter {
  final int? categoryId;
  final String? tag;

  const TaskFilter({this.categoryId, this.tag});

  bool get isActive => categoryId != null || tag != null;

  bool matches(Task task) {
    if (categoryId != null && task.categoryId != categoryId) return false;
    if (tag != null && !task.tags.any((t) => t.toLowerCase() == tag!.toLowerCase())) return false;
    return true;
  }
}

@riverpod
class TaskFilterNotifier extends _$TaskFilterNotifier {
  @override
  TaskFilter build() => const TaskFilter();

  /// Aynı kategoriye tekrar dokunulursa filtre kalkar
  void toggleCategory(int categoryId) => state = TaskFilter(
        categoryId: state.categoryId == categoryId ? null : categoryId,
        tag: state.tag,
      );

  void setTag(String? tag) => state = TaskFilter(categoryId: state.categoryId, tag: tag);

  void clear() => state = const TaskFilter();

  /// Silinen kategori seçiliyse filtreden çıkar
  void onCategoryDeleted(int categoryId) {
    if (state.categoryId == categoryId) state = TaskFilter(tag: state.tag);
  }
}
