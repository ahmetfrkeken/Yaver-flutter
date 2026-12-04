import 'package:json_annotation/json_annotation.dart';

part 'delete_account_request.g.dart';

/// POST /auth/delete-account gövdesi: hesap silmeyi onaylamak için şifre tekrar girilir.
@JsonSerializable(createFactory: false)
class DeleteAccountRequest {
  final String password;

  const DeleteAccountRequest({required this.password});

  Map<String, dynamic> toJson() => _$DeleteAccountRequestToJson(this);
}
