import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../features/auth/data/models/token_models.dart';
import '../config/app_config.dart';
import '../routing/app_router.dart';
import '../session/session_manager.dart';
import '../storage/storage_utils.dart';
import '../utils/general_data_holder.dart';

enum _RefreshResult {
  /// Yeni token alındı, istek tekrarlanabilir.
  refreshed,

  /// Sunucu refresh token'ı kabul etmedi (süresi dolmuş, çıkış yapılmış ya da çalınmış): oturum bitti.
  rejected,

  /// Sunucuya ulaşılamadı: oturum kapatılmaz, hata olduğu gibi döner.
  failed,
}

/// Yenilemenin sonucu; [failed] ise sunucuya ulaşılamama hatası da yanında gelir.
typedef _Refresh = ({_RefreshResult result, DioException? error});

/// Her isteğe dil ve token ekler; token'ın süresi dolunca (401) yenileyip isteği tekrarlar.
@injectable
class AuthInterceptor extends Interceptor {
  /// Yenileme ve tekrar istekleri bu interceptor'dan geçmeyen ayrı bir Dio ile atılır.
  /// Aynı Dio kullanılsa yenilemenin kendisi 401 alınca tekrar buraya düşerdi.
  final Dio _bareDio;
  final Future<void> Function() _onSessionExpired;

  /// Aynı anda birden fazla istek 401 alırsa hepsi bu tek yenilemeyi bekler.
  /// İki ayrı yenileme gitseydi ikincisi kullanılmış token göndermiş olurdu ve
  /// sunucu bunu çalınma sayıp tüm oturumları kapatırdı.
  Future<_Refresh>? _ongoingRefresh;

  AuthInterceptor()
    : _bareDio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          contentType: Headers.jsonContentType,
        ),
      ),
      _onSessionExpired = _goToAuthWithSessionExpired;

  @visibleForTesting
  AuthInterceptor.forTest(this._bareDio, this._onSessionExpired);

  static Future<void> _goToAuthWithSessionExpired() async {
    appRouter.go(AppRoutes.auth, extra: const AuthScreenArgs(sessionExpired: true));
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 1. Dil
    options.headers['Accept-Language'] = StorageUtils.getLanguageCode() ?? AppConfig.defaultLanguageCode;

    // 2. Token (RAM'den okunur)
    final token = GeneralDataHolder.jwtToken;
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // 3. Token'lı bir istek 401 aldıysa access token'ın süresi dolmuştur: yenile ve tekrarla.
    // Not: Yanlış şifreyle login de 401 döner; o istekte token olmadığı için buraya girmez.
    final sentAuth = err.requestOptions.headers['Authorization'];
    if (err.response?.statusCode != 401 || sentAuth is! String || !GeneralDataHolder.isLoggedIn) {
      handler.next(err);
      return;
    }

    final sentToken = sentAuth.substring('Bearer '.length);
    final refresh = await _refreshOnce(sentToken);

    switch (refresh.result) {
      case _RefreshResult.refreshed:
        final options = err.requestOptions..headers['Authorization'] = 'Bearer ${GeneralDataHolder.jwtToken}';
        try {
          handler.resolve(await _bareDio.fetch(options));
        } on DioException catch (retryError) {
          handler.next(retryError);
        }
      case _RefreshResult.rejected:
        // Aynı anda bekleyen diğer istekler de buraya gelir; oturumu sadece ilki kapatır
        if (GeneralDataHolder.isLoggedIn) {
          await SessionManager.logout();
          await _onSessionExpired();
        }
        handler.next(err);
      case _RefreshResult.failed:
        // Asıl hata "sunucuya ulaşılamadı"; 401 yerine onu göster
        handler.next(refresh.error ?? err);
    }
  }

  /// [sentToken] ile atılan istek 401 aldı. Başka bir istek token'ı çoktan yenilediyse tekrar yenilemez.
  Future<_Refresh> _refreshOnce(String sentToken) async {
    if (GeneralDataHolder.jwtToken != sentToken) return (result: _RefreshResult.refreshed, error: null);
    return _ongoingRefresh ??= _refresh().whenComplete(() => _ongoingRefresh = null);
  }

  Future<_Refresh> _refresh() async {
    final refreshToken = GeneralDataHolder.refreshToken;
    // Refresh token'dan önceki sürümden kalan oturumlarda refresh token yok
    if (refreshToken.isEmpty) return (result: _RefreshResult.rejected, error: null);

    try {
      final response = await _bareDio.post<Map<String, dynamic>>(
        'auth/refresh',
        data: RefreshRequest(refreshToken: refreshToken).toJson(),
      );
      final pair = TokenResponse.fromJson(response.data!);
      await SessionManager.updateTokens(token: pair.token, refreshToken: pair.refreshToken);
      return (result: _RefreshResult.refreshed, error: null);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return (result: _RefreshResult.rejected, error: null);
      return (result: _RefreshResult.failed, error: e);
    } catch (e) {
      // Beklenmeyen cevap (bozuk JSON vb.): oturumu kapatma, sadece bu istek hata alsın
      return (result: _RefreshResult.failed, error: null);
    }
  }
}
