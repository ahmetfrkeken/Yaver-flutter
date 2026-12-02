import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../config/app_config.dart';
import '../routing/app_router.dart';
import '../session/session_manager.dart';
import '../storage/storage_utils.dart';
import '../utils/general_data_holder.dart';

@injectable
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 1. Dil
    options.headers['Accept-Language'] =
        StorageUtils.getLanguageCode() ?? AppConfig.defaultLanguageCode;

    // 2. Token (RAM'den okunur)
    final token = GeneralDataHolder.jwtToken;
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // 3. Token'lı bir istek 401 aldıysa token süresi dolmuş/geçersiz demektir → oturumu kapat.
    // Not: Yanlış şifreyle login de 401 döner; o istekte token olmadığı için buraya girmez.
    // Aynı anda birden fazla istek 401 alırsa sadece ilki oturumu kapatır (sonrakilerde token zaten boş).
    final sentWithToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && sentWithToken && GeneralDataHolder.isLoggedIn) {
      await SessionManager.logout();
      appRouter.go(AppRoutes.auth, extra: const AuthScreenArgs(sessionExpired: true));
    }
    handler.next(err);
  }
}
