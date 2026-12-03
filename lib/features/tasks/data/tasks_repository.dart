import 'package:injectable/injectable.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/data_state.dart';
import '../../../core/network/safe_api_call.dart';
import 'models/task.dart';
import 'models/task_input.dart';
import 'models/update_task_request.dart';

@lazySingleton
class TasksRepository {
  final ApiClient _apiClient;

  TasksRepository(this._apiClient);

  Future<DataState<List<Task>>> getTasks() => safeApiCall(() => _apiClient.getTasks());

  Future<DataState<Task>> createTask(TaskInput input) => safeApiCall(() => _apiClient.createTask(input));

  Future<DataState<Task>> replaceTask(int id, TaskInput input) =>
      safeApiCall(() => _apiClient.replaceTask(id, input));

  Future<DataState<Task>> setDone(int id, bool done) =>
      safeApiCall(() => _apiClient.updateTask(id, UpdateTaskRequest(done: done)));

  Future<DataState<void>> deleteTask(int id) => safeApiCall(() => _apiClient.deleteTask(id));
}
