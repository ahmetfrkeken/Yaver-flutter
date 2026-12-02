import 'package:injectable/injectable.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/data_state.dart';
import '../../../core/network/safe_api_call.dart';
import 'models/new_task_request.dart';
import 'models/task.dart';
import 'models/update_task_request.dart';

@lazySingleton
class TasksRepository {
  final ApiClient _apiClient;

  TasksRepository(this._apiClient);

  Future<DataState<List<Task>>> getTasks() => safeApiCall(() => _apiClient.getTasks());

  Future<DataState<Task>> createTask(String title) =>
      safeApiCall(() => _apiClient.createTask(NewTaskRequest(title: title.trim())));

  Future<DataState<Task>> updateTask(int id, {String? title, bool? done}) => safeApiCall(
        () => _apiClient.updateTask(id, UpdateTaskRequest(title: title?.trim(), done: done)),
      );

  Future<DataState<void>> deleteTask(int id) => safeApiCall(() => _apiClient.deleteTask(id));
}
