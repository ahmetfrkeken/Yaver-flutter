import 'package:json_annotation/json_annotation.dart';

import '../../../../core/utils/json_converters.dart';

part 'chat_message.g.dart';

@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum MessageRole { user, assistant }

/// Şimdilik sadece görev silme önerisi var
@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum ActionType { deleteTasks }

@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum ActionStatus { pending, confirmed, cancelled }

@JsonSerializable()
class ActionTask {
  final int id;
  final String title;

  const ActionTask({required this.id, required this.title});

  factory ActionTask.fromJson(Map<String, dynamic> json) => _$ActionTaskFromJson(json);
  Map<String, dynamic> toJson() => _$ActionTaskToJson(this);
}

/// Asistanın kullanıcı onayı isteyen önerisi. PENDING iken sohbette "Sil / Vazgeç" kartı gösterilir.
@JsonSerializable()
class MessageAction {
  final ActionType type;
  final ActionStatus status;
  final List<ActionTask> tasks;

  const MessageAction({required this.type, required this.status, required this.tasks});

  factory MessageAction.fromJson(Map<String, dynamic> json) => _$MessageActionFromJson(json);
  Map<String, dynamic> toJson() => _$MessageActionToJson(this);

  bool get isPending => status == ActionStatus.pending;
}

@JsonSerializable()
class ChatMessage {
  final int id;
  final MessageRole role;

  /// Düz metin (backend Markdown işaretlerini temizler). #etiketler renkli gösterilir.
  final String content;
  final MessageAction? action;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.action,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

  bool get isUser => role == MessageRole.user;
}

/// POST /conversations/{id}/messages gövdesi.
/// [today]: cihazın tarihi; asistan "yarın", "cuma" gibi ifadeleri buna göre çevirir.
@JsonSerializable(createFactory: false)
class SendMessageRequest {
  final String content;

  @DateOnlyConverter()
  final DateTime? today;

  const SendMessageRequest({required this.content, this.today});

  Map<String, dynamic> toJson() => _$SendMessageRequestToJson(this);
}

/// [tasksChanged]: asistan görev ekledi/değiştirdiyse true, görev listesi yenilenir.
@JsonSerializable()
class SendMessageResponse {
  final ChatMessage userMessage;
  final ChatMessage reply;
  final bool tasksChanged;

  const SendMessageResponse({required this.userMessage, required this.reply, required this.tasksChanged});

  factory SendMessageResponse.fromJson(Map<String, dynamic> json) => _$SendMessageResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SendMessageResponseToJson(this);
}

/// Onay / vazgeç cevabı: kartın yeni durumuyla güncellenmiş mesaj
@JsonSerializable()
class ActionResponse {
  final ChatMessage message;
  final bool tasksChanged;

  const ActionResponse({required this.message, required this.tasksChanged});

  factory ActionResponse.fromJson(Map<String, dynamic> json) => _$ActionResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ActionResponseToJson(this);
}
