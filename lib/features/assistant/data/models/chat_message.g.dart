// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActionTask _$ActionTaskFromJson(Map<String, dynamic> json) =>
    ActionTask(id: (json['id'] as num).toInt(), title: json['title'] as String);

Map<String, dynamic> _$ActionTaskToJson(ActionTask instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
};

MessageAction _$MessageActionFromJson(Map<String, dynamic> json) => MessageAction(
  type: $enumDecode(_$ActionTypeEnumMap, json['type']),
  status: $enumDecode(_$ActionStatusEnumMap, json['status']),
  tasks: (json['tasks'] as List<dynamic>).map((e) => ActionTask.fromJson(e as Map<String, dynamic>)).toList(),
);

Map<String, dynamic> _$MessageActionToJson(MessageAction instance) => <String, dynamic>{
  'type': _$ActionTypeEnumMap[instance.type]!,
  'status': _$ActionStatusEnumMap[instance.status]!,
  'tasks': instance.tasks,
};

const _$ActionTypeEnumMap = {ActionType.deleteTasks: 'DELETE_TASKS'};

const _$ActionStatusEnumMap = {
  ActionStatus.pending: 'PENDING',
  ActionStatus.confirmed: 'CONFIRMED',
  ActionStatus.cancelled: 'CANCELLED',
};

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  id: (json['id'] as num).toInt(),
  role: $enumDecode(_$MessageRoleEnumMap, json['role']),
  content: json['content'] as String,
  action: json['action'] == null ? null : MessageAction.fromJson(json['action'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) => <String, dynamic>{
  'id': instance.id,
  'role': _$MessageRoleEnumMap[instance.role]!,
  'content': instance.content,
  'action': instance.action,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$MessageRoleEnumMap = {MessageRole.user: 'USER', MessageRole.assistant: 'ASSISTANT'};

Map<String, dynamic> _$SendMessageRequestToJson(SendMessageRequest instance) => <String, dynamic>{
  'content': instance.content,
  'today': const DateOnlyConverter().toJson(instance.today),
};

SendMessageResponse _$SendMessageResponseFromJson(Map<String, dynamic> json) => SendMessageResponse(
  userMessage: ChatMessage.fromJson(json['userMessage'] as Map<String, dynamic>),
  reply: ChatMessage.fromJson(json['reply'] as Map<String, dynamic>),
  tasksChanged: json['tasksChanged'] as bool,
);

Map<String, dynamic> _$SendMessageResponseToJson(SendMessageResponse instance) => <String, dynamic>{
  'userMessage': instance.userMessage,
  'reply': instance.reply,
  'tasksChanged': instance.tasksChanged,
};

ActionResponse _$ActionResponseFromJson(Map<String, dynamic> json) => ActionResponse(
  message: ChatMessage.fromJson(json['message'] as Map<String, dynamic>),
  tasksChanged: json['tasksChanged'] as bool,
);

Map<String, dynamic> _$ActionResponseToJson(ActionResponse instance) => <String, dynamic>{
  'message': instance.message,
  'tasksChanged': instance.tasksChanged,
};
