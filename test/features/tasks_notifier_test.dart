import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaver/core/di/injection.dart';
import 'package:yaver/core/network/data_state.dart';
import 'package:yaver/features/tasks/data/models/task.dart';
import 'package:yaver/features/tasks/data/tasks_repository.dart';
import 'package:yaver/features/tasks/presentation/providers/tasks_provider.dart';

class FakeTasksRepository implements TasksRepository {
  List<Task> tasks = [];
  bool failNextUpdate = false;
  bool failNextDelete = false;

  @override
  Future<DataState<List<Task>>> getTasks() async => DataSuccess([...tasks]);

  @override
  Future<DataState<Task>> createTask(String title) async {
    final task = Task(id: tasks.length + 1, title: title, done: false);
    tasks.add(task);
    return DataSuccess(task);
  }

  @override
  Future<DataState<Task>> updateTask(int id, {String? title, bool? done}) async {
    if (failNextUpdate) return const DataError(message: 'hata');
    final i = tasks.indexWhere((t) => t.id == id);
    tasks[i] = tasks[i].copyWith(title: title, done: done);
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
    repo = FakeTasksRepository()
      ..tasks = [
        const Task(id: 1, title: 'Eski', done: false),
        const Task(id: 2, title: 'Yeni', done: false),
      ];
    getIt.registerSingleton<TasksRepository>(repo);
    container = ProviderContainer();
    // autoDispose provider'ı test boyunca canlı tut
    container.listen(tasksProvider, (_, _) {});
    await container.read(tasksProvider.notifier).fetchTasks();
  });

  tearDown(() => container.dispose());

  List<Task> tasks() => (container.read(tasksProvider) as DataSuccess<List<Task>>).data;

  test('liste en yeni görev üstte olacak şekilde sıralanır', () {
    expect(tasks().map((t) => t.id), [2, 1]);
  });

  test('eklenen görev listeye girer', () async {
    await container.read(tasksProvider.notifier).addTask('Üçüncü');
    expect(tasks().first.title, 'Üçüncü');
    expect(tasks().length, 3);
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
}
