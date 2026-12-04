import 'package:json_annotation/json_annotation.dart';

import '../../../../core/models/user.dart';

part 'login_response.g.dart';

@JsonSerializable()
class LoginResponse {
  /// Kısa ömürlü (15 dk) access token, her istekte gider
  final String token;

  /// Access token'ın süresi dolunca yenisini almak için (30 gün, her kullanımda değişir)
  final String refreshToken;
  final User user;

  const LoginResponse({required this.token, required this.refreshToken, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}
