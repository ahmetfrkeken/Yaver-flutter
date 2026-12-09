import '../models/user.dart';
import '../storage/storage_utils.dart';
import '../utils/general_data_holder.dart';

/// Oturum açma / kapatma işlemlerinin tek adresi.
/// Token'lar hem RAM'e (GeneralDataHolder) hem güvenli depolamaya birlikte yazılır/silinir,
/// böylece ikisi asla birbirinden ayrışmaz.
class SessionManager {
  SessionManager._();

  /// Çıkışta yerel oturumla birlikte temizlenecek diğer şeyler (ör. kurulu hatırlatıcılar).
  /// main() içinde atanır; testlerde boş kalır.
  static Future<void> Function()? onLogout;

  /// main() içinde, uygulama açılırken kayıtlı token'ları RAM'e alır.
  static Future<void> restore() async {
    GeneralDataHolder.jwtToken = await StorageUtils.getToken() ?? '';
    GeneralDataHolder.refreshToken = await StorageUtils.getRefreshToken() ?? '';
  }

  static Future<void> startSession({required String token, required String refreshToken, required User user}) async {
    await updateTokens(token: token, refreshToken: refreshToken);
    await StorageUtils.setUser(user);
  }

  /// Token yenilenince (AuthInterceptor) yeni çift yazılır; eski refresh token artık geçersizdir.
  static Future<void> updateTokens({required String token, required String refreshToken}) async {
    GeneralDataHolder.jwtToken = token;
    GeneralDataHolder.refreshToken = refreshToken;
    await StorageUtils.setToken(token);
    await StorageUtils.setRefreshToken(refreshToken);
  }

  /// Yerel oturumu kapatır. Çıkış, hesap silme ve oturum süresi dolması aynı fonksiyonu kullanır.
  /// (Sunucudaki oturumu kapatmak AuthRepository.logout'un işi.)
  /// Kullanıcıya ait yeni bir veri eklenirse temizliği buraya eklenmeli.
  static Future<void> logout() async {
    GeneralDataHolder.jwtToken = '';
    GeneralDataHolder.refreshToken = '';
    await StorageUtils.clearToken();
    await StorageUtils.clearRefreshToken();
    await StorageUtils.clearUser();
    await onLogout?.call();
  }
}
