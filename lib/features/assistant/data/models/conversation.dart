import 'package:json_annotation/json_annotation.dart';

part 'conversation.g.dart';

/// Asistanla bir sohbet. Başlık ilk mesajdan oluşur; yeni sohbette backend "Yeni sohbet" yazar.
@JsonSerializable()
class Conversation {
  final int id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Conversation({required this.id, required this.title, required this.createdAt, required this.updatedAt});

  factory Conversation.fromJson(Map<String, dynamic> json) => _$ConversationFromJson(json);
  Map<String, dynamic> toJson() => _$ConversationToJson(this);
}
