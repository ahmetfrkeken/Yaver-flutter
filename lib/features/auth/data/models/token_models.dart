import 'package:json_annotation/json_annotation.dart';

part 'token_models.g.dart';

/// POST /auth/refresh ve /auth/logout gövdesi.
@JsonSerializable(createFactory: false)
class RefreshRequest {
  final String refreshToken;

  const RefreshRequest({required this.refreshToken});

  Map<String, dynamic> toJson() => _$RefreshRequestToJson(this);
}

/// POST /auth/refresh cevabı: yeni çift. Gönderilen refresh token artık geçersizdir.
@JsonSerializable(createToJson: false)
class TokenResponse {
  final String token;
  final String refreshToken;

  const TokenResponse({required this.token, required this.refreshToken});

  factory TokenResponse.fromJson(Map<String, dynamic> json) => _$TokenResponseFromJson(json);
}
