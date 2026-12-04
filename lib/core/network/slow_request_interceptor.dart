import 'package:dio/dio.dart';

/// Varsayılan 15 sn'lik cevap bekleme süresi asistan için kısa: model birkaç araç çağrısı yapıp
/// meşgulse yeniden deneyebiliyor. ApiClient'ta `@Extra({SlowRequestInterceptor.key: true})`
/// ile işaretlenen isteklerde bekleme süresi [timeout] olur.
class SlowRequestInterceptor extends Interceptor {
  static const key = 'slowRequest';
  static const timeout = Duration(seconds: 120);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[key] == true) {
      options.receiveTimeout = timeout;
    }
    handler.next(options);
  }
}
