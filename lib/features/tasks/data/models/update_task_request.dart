import 'package:json_annotation/json_annotation.dart';

part 'update_task_request.g.dart';

/// PATCH: sadece gönderilen alanlar güncellenir, null alanlar JSON'a hiç yazılmaz.
@JsonSerializable(includeIfNull: false)
class UpdateTaskRequest {
  final String? title;
  final bool? done;

  const UpdateTaskRequest({this.title, this.done});

  factory UpdateTaskRequest.fromJson(Map<String, dynamic> json) => _$UpdateTaskRequestFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateTaskRequestToJson(this);
}
