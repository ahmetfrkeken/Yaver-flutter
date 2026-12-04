import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/data_state.dart';
import '../../../tasks/presentation/providers/tasks_provider.dart';
import '../../data/assistant_repository.dart';
import '../../data/models/chat_message.dart';
import 'conversations_provider.dart';

part 'chat_provider.g.dart';

class ChatState {
  final DataState<List<ChatMessage>> messages;

  /// Gönderilmiş ama cevabı beklenen mesaj. Ekranda hemen gösterilir, altında "yazıyor…" çıkar.
  final String? sendingText;

  /// Onay / vazgeç isteği süren mesajlar (kartın butonları bu sırada kapalı)
  final Set<int> resolvingIds;

  const ChatState({required this.messages, this.sendingText, this.resolvingIds = const {}});

  bool get isSending => sendingText != null;

  ChatState copyWith({
    DataState<List<ChatMessage>>? messages,
    String? Function()? sendingText,
    Set<int>? resolvingIds,
  }) => ChatState(
    messages: messages ?? this.messages,
    sendingText: sendingText != null ? sendingText() : this.sendingText,
    resolvingIds: resolvingIds ?? this.resolvingIds,
  );
}

/// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
/// sohbet listesi (başlık, sıra) arka planda yenilenir.
@riverpod
class ChatNotifier extends _$ChatNotifier {
  AssistantRepository get _repository => getIt<AssistantRepository>();

  @override
  ChatState build(int conversationId) {
    Future.microtask(fetchMessages);
    return const ChatState(messages: DataLoading());
  }

  List<ChatMessage>? get _messages => switch (state.messages) {
    DataSuccess(:final data) => data,
    _ => null,
  };

  Future<DataState<List<ChatMessage>>> fetchMessages({bool silent = false}) async {
    if (!silent) state = state.copyWith(messages: const DataLoading());

    final result = await _repository.getMessages(conversationId);
    if (!ref.mounted) return result;

    if (result is DataSuccess<List<ChatMessage>> || !silent || _messages == null) {
      state = state.copyWith(messages: result);
    }
    return result;
  }

  /// Hata olursa mesaj listeye eklenmez; ekran metni giriş kutusuna geri koyar.
  Future<DataState<SendMessageResponse>> send(String text) async {
    final content = text.trim();
    if (content.isEmpty || state.isSending) return const DataInitial();

    state = state.copyWith(sendingText: () => content);
    final result = await _repository.sendMessage(conversationId, content);
    if (!ref.mounted) return result;

    final messages = _messages;
    if (result is DataSuccess<SendMessageResponse> && messages != null) {
      state = state.copyWith(
        messages: DataSuccess([...messages, result.data.userMessage, result.data.reply]),
        sendingText: () => null,
      );
      _afterChange(tasksChanged: result.data.tasksChanged);
    } else {
      state = state.copyWith(sendingText: () => null);
    }
    return result;
  }

  Future<DataState<ActionResponse>> confirmAction(ChatMessage message) =>
      _resolve(message, () => _repository.confirmAction(conversationId, message.id));

  Future<DataState<ActionResponse>> cancelAction(ChatMessage message) =>
      _resolve(message, () => _repository.cancelAction(conversationId, message.id));

  Future<DataState<ActionResponse>> _resolve(
    ChatMessage message,
    Future<DataState<ActionResponse>> Function() call,
  ) async {
    if (state.resolvingIds.contains(message.id)) return const DataInitial();
    state = state.copyWith(resolvingIds: {...state.resolvingIds, message.id});

    final result = await call();
    if (!ref.mounted) return result;

    state = state.copyWith(resolvingIds: {...state.resolvingIds}..remove(message.id));
    switch (result) {
      case DataSuccess(:final data):
        _replace(data.message);
        _afterChange(tasksChanged: data.tasksChanged);
      case DataError(statusCode: 409):
        // Öneri başka yerden (ör. diğer cihaz) sonuçlanmış: güncel hâlini çek
        fetchMessages(silent: true);
      default:
        break;
    }
    return result;
  }

  void _replace(ChatMessage message) {
    final messages = _messages;
    if (messages == null) return;
    state = state.copyWith(messages: DataSuccess([for (final m in messages) m.id == message.id ? message : m]));
  }

  void _afterChange({required bool tasksChanged}) {
    if (tasksChanged) ref.read(tasksProvider.notifier).fetchTasks(silent: true);
    ref.read(conversationsProvider.notifier).fetchConversations(silent: true);
  }
}
