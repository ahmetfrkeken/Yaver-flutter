import 'package:injectable/injectable.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/data_state.dart';
import '../../../core/network/safe_api_call.dart';
import 'models/chat_message.dart';
import 'models/conversation.dart';

@lazySingleton
class AssistantRepository {
  final ApiClient _apiClient;

  AssistantRepository(this._apiClient);

  Future<DataState<List<Conversation>>> getConversations() => safeApiCall(() => _apiClient.getConversations());

  Future<DataState<Conversation>> createConversation() => safeApiCall(() => _apiClient.createConversation());

  Future<DataState<void>> deleteConversation(int id) => safeApiCall(() => _apiClient.deleteConversation(id));

  Future<DataState<List<ChatMessage>>> getMessages(int conversationId) =>
      safeApiCall(() => _apiClient.getMessages(conversationId));

  /// [today] cihazın bugünü; asistan "yarın" gibi ifadeleri buna göre hesaplar
  Future<DataState<SendMessageResponse>> sendMessage(int conversationId, String content, {DateTime? today}) =>
      safeApiCall(
        () => _apiClient.sendMessage(
          conversationId,
          SendMessageRequest(content: content, today: today ?? DateTime.now()),
        ),
      );

  Future<DataState<ActionResponse>> confirmAction(int conversationId, int messageId) =>
      safeApiCall(() => _apiClient.confirmAction(conversationId, messageId));

  Future<DataState<ActionResponse>> cancelAction(int conversationId, int messageId) =>
      safeApiCall(() => _apiClient.cancelAction(conversationId, messageId));
}
