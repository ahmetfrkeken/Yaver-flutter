import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/data_state.dart';
import '../../data/models/task.dart';
import '../../data/models/task_input.dart';
import '../../data/tasks_repository.dart';

part 'tasks_provider.g.dart';

/// Görev listesi. Ekleme/güncelleme/silme sonrası liste yeniden çekilmez,
/// sunucunun döndürdüğü görevle yerel liste güncellenir.
/// Tamamlama ve silme "iyimser" (optimistic): önce ekranda değişir, hata olursa geri alınır.
@riverpod
class TasksNotifier extends _$TasksNotifier {
  TasksRepository get _repository => getIt<TasksRepository>();

  @override
  DataState<List<Task>> build() {
    Future.microtask(fetchTasks);
    return const DataLoading();
  }

  List<Task>? get _currentTasks => switch (state) {
        DataSuccess(:final data) => data,
        _ => null,
      };

  void _setTasks(List<Task> tasks) => state = DataSuccess([...tasks]..sort(compareTasks));

  /// [silent] true ise (pull-to-refresh) ekran loading'e geçmez; hata olursa
  /// mevcut liste korunur ve hata sadece geri döndürülür (UI snackbar gösterir).
  Future<DataState<List<Task>>> fetchTasks({bool silent = false}) async {
    if (!silent) state = const DataLoading();

    final result = await _repository.getTasks();
    if (!ref.mounted) return result;

    if (result is DataSuccess<List<Task>>) {
      _setTasks(result.data);
    } else if (!silent || _currentTasks == null) {
      state = result;
    }
    return result;
  }

  Future<DataState<Task>> addTask(TaskInput input) async {
    final result = await _repository.createTask(input);
    if (!ref.mounted) return result;

    final tasks = _currentTasks;
    if (result is DataSuccess<Task> && tasks != null) {
      _setTasks([...tasks, result.data]);
    }
    return result;
  }

  /// Formdan düzenleme (PUT). Başarısız olursa liste değişmez, form açık kalır.
  Future<DataState<Task>> editTask(Task task, TaskInput input) async {
    final result = await _repository.replaceTask(task.id, input);
    if (!ref.mounted) return result;

    if (result is DataSuccess<Task>) _replace(result.data);
    return result;
  }

  Future<DataState<Task>> toggleDone(Task task) async {
    final optimistic = task.copyWith(done: !task.done);
    _replace(optimistic);

    final result = await _repository.setDone(task.id, optimistic.done);
    if (!ref.mounted) return result;

    _replace(result is DataSuccess<Task> ? result.data : task);
    return result;
  }

  Future<DataState<void>> deleteTask(Task task) async {
    final before = _currentTasks;
    if (before != null) _setTasks(before.where((t) => t.id != task.id).toList());

    final result = await _repository.deleteTask(task.id);
    if (!ref.mounted) return result;

    if (result is DataError && before != null) _setTasks(before);
    return result;
  }

  void _replace(Task updated) {
    final tasks = _currentTasks;
    if (tasks == null) return;
    _setTasks([for (final t in tasks) t.id == updated.id ? updated : t]);
  }
}

/// Görevlerde kullanılan tüm etiketler (form önerileri için), alfabetik.
/// "Acil" ve "acil" tek etiket sayılır.
List<String> collectTags(List<Task> tasks) {
  final result = <String>[];
  for (final tag in tasks.expand((t) => t.tags)) {
    if (!result.any((t) => t.toLowerCase() == tag.toLowerCase())) result.add(tag);
  }
  return result..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
}
