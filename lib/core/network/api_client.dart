import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/auth/data/models/auth_request.dart';
import '../../features/auth/data/models/login_response.dart';
import '../../features/tasks/data/models/new_task_request.dart';
import '../../features/tasks/data/models/task.dart';
import '../../features/tasks/data/models/update_task_request.dart';
import '../models/user.dart';

part 'api_client.g.dart';

/// Tüm endpoint'ler (yaver-backend). Yetki gereken istekler token'ı AuthInterceptor'dan alır.
@RestApi()
@lazySingleton
abstract class ApiClient {
  @factoryMethod
  factory ApiClient(Dio dio) = _ApiClient;

  // ── Auth ──────────────────────────────────────

  /// 201 + UserResponse döner (token dönmez, ardından login yapılır)
  @POST('auth/register')
  Future<User> register(@Body() AuthRequest request);

  @POST('auth/login')
  Future<LoginResponse> login(@Body() AuthRequest request);

  @GET('auth/me')
  Future<User> getMe();

  // ── Tasks ─────────────────────────────────────

  @GET('tasks')
  Future<List<Task>> getTasks();

  @POST('tasks')
  Future<Task> createTask(@Body() NewTaskRequest request);

  @PATCH('tasks/{id}')
  Future<Task> updateTask(@Path('id') int id, @Body() UpdateTaskRequest request);

  @DELETE('tasks/{id}')
  Future<void> deleteTask(@Path('id') int id);
}
