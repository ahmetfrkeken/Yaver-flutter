/// Uygulama açıkken RAM'de tutulan veriler (Android'deki GeneralDataHolder karşılığı).
/// Sadece gerçekten kullanılan alanlar burada durur.
class GeneralDataHolder {
  GeneralDataHolder._();

  /// AuthInterceptor her istekte buradan okur.
  /// Login'de [SessionManager.startSession], çıkışta [SessionManager.logout] günceller.
  static String jwtToken = '';

  /// Access token'ın süresi dolunca AuthInterceptor bununla yenisini alır.
  static String refreshToken = '';

  static bool get isLoggedIn => jwtToken.isNotEmpty;
}
