import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/assistant/data/models/chat_message.dart';
import '../../features/assistant/data/models/conversation.dart';
import '../../features/auth/data/models/auth_request.dart';
import '../../features/auth/data/models/delete_account_request.dart';
import '../../features/auth/data/models/login_response.dart';
import '../../features/auth/data/models/token_models.dart';
import '../../features/categories/data/models/category.dart';
import '../../features/tasks/data/models/task.dart';
import '../../features/tasks/data/models/task_input.dart';
import '../../features/tasks/data/models/update_task_request.dart';
import '../models/user.dart';
import 'slow_request_interceptor.dart';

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

  /// Bu cihazın sunucudaki oturumunu kapatır (204). Token'sız çağrılır.
  /// (Yenileme /auth/refresh ise AuthInterceptor'da, ayrı bir Dio ile yapılır.)
  @POST('auth/logout')
  Future<void> logout(@Body() RefreshRequest request);

  /// Hesabı ve tüm verisini kalıcı olarak siler (204). Yanlış şifre 403 döner.
  @POST('auth/delete-account')
  Future<void> deleteAccount(@Body() DeleteAccountRequest request);

  // ── Tasks ─────────────────────────────────────

  @GET('tasks')
  Future<List<Task>> getTasks();

  @POST('tasks')
  Future<Task> createTask(@Body() TaskInput request);

  /// Formdan düzenleme: tüm alanlar yazılır
  @PUT('tasks/{id}')
  Future<Task> replaceTask(@Path('id') int id, @Body() TaskInput request);

  /// Listeden hızlı işlem: sadece gönderilen alanlar (ör. done)
  @PATCH('tasks/{id}')
  Future<Task> updateTask(@Path('id') int id, @Body() UpdateTaskRequest request);

  @DELETE('tasks/{id}')
  Future<void> deleteTask(@Path('id') int id);

  // ── Categories ────────────────────────────────

  @GET('categories')
  Future<List<Category>> getCategories();

  @POST('categories')
  Future<Category> createCategory(@Body() CategoryInput request);

  @PUT('categories/{id}')
  Future<Category> updateCategory(@Path('id') int id, @Body() CategoryInput request);

  /// Kategorideki görevler silinmez, kategorisiz kalır
  @DELETE('categories/{id}')
  Future<void> deleteCategory(@Path('id') int id);

  // ── Assistant ─────────────────────────────────

  /// En son güncellenen sohbet önce gelir
  @GET('conversations')
  Future<List<Conversation>> getConversations();

  @POST('conversations')
  Future<Conversation> createConversation();

  /// Sohbet ve tüm mesajları silinir
  @DELETE('conversations/{id}')
  Future<void> deleteConversation(@Path('id') int id);

  @GET('conversations/{id}/messages')
  Future<List<ChatMessage>> getMessages(@Path('id') int conversationId);

  /// Asistan araç çağırırken birkaç model isteği yapabilir, bu yüzden uzun timeout'lu
  @POST('conversations/{id}/messages')
  @Extra({SlowRequestInterceptor.key: true})
  Future<SendMessageResponse> sendMessage(@Path('id') int conversationId, @Body() SendMessageRequest request);

  /// Silme önerisini onaylar; görevler bu istekte silinir
  @POST('conversations/{id}/messages/{messageId}/confirm')
  Future<ActionResponse> confirmAction(@Path('id') int conversationId, @Path('messageId') int messageId);

  @POST('conversations/{id}/messages/{messageId}/cancel')
  Future<ActionResponse> cancelAction(@Path('id') int conversationId, @Path('messageId') int messageId);
}
