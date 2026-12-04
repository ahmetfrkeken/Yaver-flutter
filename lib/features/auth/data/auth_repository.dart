import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../core/models/user.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/data_state.dart';
import '../../../core/network/safe_api_call.dart';
import '../../../core/session/session_manager.dart';
import '../../../core/storage/storage_utils.dart';
import '../../../core/utils/general_data_holder.dart';
import 'models/auth_request.dart';
import 'models/delete_account_request.dart';
import 'models/token_models.dart';

@lazySingleton
class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  /// Başarılıysa token + kullanıcı kaydedilir (SessionManager).
  Future<DataState<User>> login(String email, String password) async {
    final result = await safeApiCall(
      () => _apiClient.login(AuthRequest(email: email.trim(), password: password)),
    );

    switch (result) {
      case DataSuccess(:final data):
        await SessionManager.startSession(token: data.token, refreshToken: data.refreshToken, user: data.user);
        return DataSuccess(data.user);
      case DataError():
        return result.retype();
      default:
        return const DataError();
    }
  }

  /// Backend kayıt sonrası token dönmüyor; Android'deki gibi kayıt başarılıysa
  /// aynı bilgilerle otomatik giriş yapılır.
  Future<DataState<User>> register(String email, String password) async {
    final result = await safeApiCall(
      () => _apiClient.register(AuthRequest(email: email.trim(), password: password)),
    );

    if (result is DataError<User>) return result;
    return login(email, password);
  }

  /// Splash'ta çağrılır: kullanıcı bilgisini tazeler ve token'ın hâlâ geçerli olduğunu doğrular.
  /// Token geçersizse (401) AuthInterceptor oturumu kapatıp giriş ekranına yönlendirir.
  Future<DataState<User>> refreshCurrentUser() async {
    final result = await safeApiCall(() => _apiClient.getMe());
    if (result is DataSuccess<User>) {
      await StorageUtils.setUser(result.data);
    }
    return result;
  }

  /// Bu cihazdan çıkış. Yerel oturum hemen kapanır; sunucuya haber verme beklenmez
  /// (internet yoksa da çıkış anında olsun; sunucudaki token en geç 30 günde kendiliğinden düşer).
  Future<void> logout() async {
    final refreshToken = GeneralDataHolder.refreshToken;
    await SessionManager.logout();
    if (refreshToken.isNotEmpty) {
      unawaited(safeApiCall(() => _apiClient.logout(RefreshRequest(refreshToken: refreshToken))));
    }
  }

  /// Başarılıysa hesap silinmiştir ve yerel oturum da kapatılır.
  Future<DataState<void>> deleteAccount(String password) async {
    final result = await safeApiCall(
      () => _apiClient.deleteAccount(DeleteAccountRequest(password: password)),
    );
    if (result is DataSuccess) await SessionManager.logout();
    return result;
  }
}
