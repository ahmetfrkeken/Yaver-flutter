import '../models/user.dart';
import '../storage/storage_utils.dart';
import '../utils/general_data_holder.dart';

/// Oturum açma / kapatma işlemlerinin tek adresi.
/// Token hem RAM'e (GeneralDataHolder) hem güvenli depolamaya birlikte yazılır/silinir,
/// böylece ikisi asla birbirinden ayrışmaz.
class SessionManager {
  SessionManager._();

  /// main() içinde, uygulama açılırken kayıtlı token'ı RAM'e alır.
  static Future<void> restore() async {
    GeneralDataHolder.jwtToken = await StorageUtils.getToken() ?? '';
  }

  static Future<void> startSession({required String token, required User user}) async {
    GeneralDataHolder.jwtToken = token;
    await StorageUtils.setToken(token);
    await StorageUtils.setUser(user);
  }

  /// Çıkış ve 401 (token süresi doldu) aynı fonksiyonu kullanır.
  /// Kullanıcıya ait yeni bir veri eklenirse temizliği buraya eklenmeli.
  static Future<void> logout() async {
    GeneralDataHolder.jwtToken = '';
    await StorageUtils.clearToken();
    await StorageUtils.clearUser();
  }
}
