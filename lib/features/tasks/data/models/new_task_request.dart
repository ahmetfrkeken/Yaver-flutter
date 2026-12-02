import 'package:json_annotation/json_annotation.dart';

part 'new_task_request.g.dart';

@JsonSerializable()
class NewTaskRequest {
  final String title;

  const NewTaskRequest({required this.title});

  factory NewTaskRequest.fromJson(Map<String, dynamic> json) => _$NewTaskRequestFromJson(json);
  Map<String, dynamic> toJson() => _$NewTaskRequestToJson(this);
}
