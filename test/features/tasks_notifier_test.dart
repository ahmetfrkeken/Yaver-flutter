import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaver/core/di/injection.dart';
import 'package:yaver/core/network/data_state.dart';
import 'package:yaver/features/tasks/data/models/task.dart';
import 'package:yaver/features/tasks/data/models/task_input.dart';
import 'package:yaver/features/tasks/data/models/task_priority.dart';
import 'package:yaver/features/tasks/data/tasks_repository.dart';
import 'package:yaver/features/tasks/presentation/providers/tasks_provider.dart';

final _now = DateTime.utc(2026, 12, 2);

Task _task(int id, String title, {bool done = false, DateTime? dueDate, TaskPriority? priority, List<String>? tags}) =>
    Task(
      id: id,
      title: title,
      done: done,
      dueDate: dueDate,
      priority: priority ?? TaskPriority.normal,
      tags: tags ?? const [],
      createdAt: _now,
      updatedAt: _now,
    );

Task _fromInput(int id, TaskInput input, {bool done = false}) => Task(
      id: id,
      title: input.title,
      done: done,
      note: input.note,
      dueDate: input.dueDate,
      priority: input.priority,
      categoryId: input.categoryId,
      tags: input.tags,
      createdAt: _now,
      updatedAt: _now,
    );

class FakeTasksRepository implements TasksRepository {
  List<Task> tasks = [];
  bool failNextUpdate = false;
  bool failNextDelete = false;

  @override
  Future<DataState<List<Task>>> getTasks() async => DataSuccess([...tasks]);

  @override
  Future<DataState<Task>> createTask(TaskInput input) async {
    final task = _fromInput(tasks.length + 1, input);
    tasks.add(task);
    return DataSuccess(task);
  }

  @override
  Future<DataState<Task>> replaceTask(int id, TaskInput input) async {
    if (failNextUpdate) return const DataError(message: 'hata');
    final i = tasks.indexWhere((t) => t.id == id);
    tasks[i] = _fromInput(id, input, done: tasks[i].done);
    return DataSuccess(tasks[i]);
  }

  @override
  Future<DataState<Task>> setDone(int id, bool done) async {
    if (failNextUpdate) return const DataError(message: 'hata');
    final i = tasks.indexWhere((t) => t.id == id);
    tasks[i] = tasks[i].copyWith(done: done);
    return DataSuccess(tasks[i]);
  }

  @override
  Future<DataState<void>> deleteTask(int id) async {
    if (failNextDelete) return const DataError(message: 'hata');
    tasks.removeWhere((t) => t.id == id);
    return const DataSuccess(null);
  }
}

void main() {
  late FakeTasksRepository repo;
  late ProviderContainer container;

  setUp(() async {
    await getIt.reset();
    repo = FakeTasksRepository()..tasks = [_task(1, 'Eski'), _task(2, 'Yeni')];
    getIt.registerSingleton<TasksRepository>(repo);
    container = ProviderContainer();
    // autoDispose provider'ı test boyunca canlı tut
    container.listen(tasksProvider, (_, _) {});
    await container.read(tasksProvider.notifier).fetchTasks();
  });

  tearDown(() => container.dispose());

  List<Task> tasks() => (container.read(tasksProvider) as DataSuccess<List<Task>>).data;

  test('tarihsiz ve aynı öncelikli görevlerde en yeni üstte', () {
    expect(tasks().map((t) => t.id), [2, 1]);
  });

  test('eklenen görev listeye girer', () async {
    await container.read(tasksProvider.notifier).addTask(const TaskInput(title: 'Üçüncü'));
    expect(tasks().first.title, 'Üçüncü');
    expect(tasks().length, 3);
  });

  test('düzenlenen görev listede güncellenir ve yeniden sıralanır', () async {
    final notifier = container.read(tasksProvider.notifier);
    await notifier.editTask(
      tasks().last,
      TaskInput(title: 'Eski (acil)', priority: TaskPriority.high, dueDate: DateTime(2026, 12, 3)),
    );
    expect(tasks().first.title, 'Eski (acil)');
    expect(tasks().first.priority, TaskPriority.high);
  });

  test('düzenleme başarısız olursa liste değişmez', () async {
    repo.failNextUpdate = true;
    final result = await container.read(tasksProvider.notifier).editTask(
          tasks().last,
          const TaskInput(title: 'Değişmemeli'),
        );
    expect(result, isA<DataError>());
    expect(tasks().map((t) => t.title), ['Yeni', 'Eski']);
  });

  test('tamamlama başarısız olursa eski hâline döner', () async {
    repo.failNextUpdate = true;
    final result = await container.read(tasksProvider.notifier).toggleDone(tasks().last);
    expect(result, isA<DataError>());
    expect(tasks().every((t) => !t.done), isTrue);
  });

  test('silme başarısız olursa görev geri gelir', () async {
    repo.failNextDelete = true;
    final notifier = container.read(tasksProvider.notifier);
    final future = notifier.deleteTask(tasks().first);
    expect(tasks().length, 1); // iyimser: hemen kalkar
    await future;
    expect(tasks().length, 2);
  });

  group('compareTasks', () {
    test('son tarihi yakın olan önce, tarihsizler sonda', () {
      final list = [
        _task(1, 'tarihsiz'),
        _task(2, 'sonra', dueDate: DateTime(2026, 12, 10)),
        _task(3, 'yakın', dueDate: DateTime(2026, 12, 3)),
      ]..sort(compareTasks);
      expect(list.map((t) => t.title), ['yakın', 'sonra', 'tarihsiz']);
    });

    test('aynı tarihte yüksek öncelik önce', () {
      final day = DateTime(2026, 12, 5);
      final list = [
        _task(1, 'düşük', dueDate: day, priority: TaskPriority.low),
        _task(2, 'yüksek', dueDate: day, priority: TaskPriority.high),
        _task(3, 'normal', dueDate: day),
      ]..sort(compareTasks);
      expect(list.map((t) => t.title), ['yüksek', 'normal', 'düşük']);
    });
  });

  test('collectTags etiketleri büyük/küçük harf farkı gözetmeden tekilleştirir', () {
    final result = collectTags([
      _task(1, 'a', tags: ['market', 'Acil']),
      _task(2, 'b', tags: ['acil', 'iş']),
    ]);
    expect(result, ['Acil', 'iş', 'market']);
  });

  test('isOverdue sadece tamamlanmamış ve tarihi geçmiş görevde true', () {
    final today = DateTime(2026, 12, 2);
    expect(_task(1, 'dün', dueDate: DateTime(2026, 12, 1)).isOverdue(today), isTrue);
    expect(_task(2, 'bugün', dueDate: today).isOverdue(today), isFalse);
    expect(_task(3, 'bitti', done: true, dueDate: DateTime(2026, 12, 1)).isOverdue(today), isFalse);
  });
}
