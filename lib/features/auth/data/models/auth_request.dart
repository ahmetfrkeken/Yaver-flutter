import 'package:json_annotation/json_annotation.dart';

part 'auth_request.g.dart';

/// Backend: LoginRequest ve RegisterRequest aynı alanlara sahip (email, password)
@JsonSerializable()
class AuthRequest {
  final String email;
  final String password;

  const AuthRequest({required this.email, required this.password});

  factory AuthRequest.fromJson(Map<String, dynamic> json) => _$AuthRequestFromJson(json);
  Map<String, dynamic> toJson() => _$AuthRequestToJson(this);
}
