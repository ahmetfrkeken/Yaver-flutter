import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaver/core/network/auth_interceptor.dart';
import 'package:yaver/core/session/session_manager.dart';
import 'package:yaver/core/storage/storage_utils.dart';
import 'package:yaver/core/utils/general_data_holder.dart';

/// Backend'in token davranışını taklit eder:
/// - `tasks` sadece geçerli access token ile 200, yoksa 401
/// - `auth/refresh` geçerli refresh token'a yeni çift verir (her seferinde ikisi de değişir)
class FakeBackend implements HttpClientAdapter {
  String? validAccess; // başta yok: uygulamadaki token'ın süresi dolmuş
  String validRefresh = 'refresh-1';
  int refreshCalls = 0;
  int generation = 0;
  bool refreshRejects = false;
  bool offline = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    switch (options.path) {
      case 'auth/refresh':
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (offline) throw DioException.connectionError(requestOptions: options, reason: 'çevrimdışı');
        final body = jsonDecode(await utf8.decodeStream(requestStream!)) as Map<String, dynamic>;
        if (refreshRejects || body['refreshToken'] != validRefresh) return _json(401, {'error': 'Oturum bitti'});
        generation++;
        validAccess = 'access-$generation';
        validRefresh = 'refresh-${generation + 1}';
        return _json(200, {'token': validAccess, 'refreshToken': validRefresh});
      case 'auth/login':
        return _json(401, {'error': 'E-posta veya şifre yanlış'});
      default:
        if (options.headers['Authorization'] == 'Bearer $validAccess') return _json(200, <Object>[]);
        return _json(401, {'error': 'Geçersiz veya süresi dolmuş token'});
    }
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeBackend backend;
  late Dio dio;
  late int sessionExpiredCalls;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await StorageUtils.init();

    backend = FakeBackend();
    sessionExpiredCalls = 0;
    final bareDio = Dio(BaseOptions(baseUrl: 'http://yaver.test/'))..httpClientAdapter = backend;
    dio = Dio(BaseOptions(baseUrl: 'http://yaver.test/'))
      ..httpClientAdapter = backend
      ..interceptors.add(AuthInterceptor.forTest(bareDio, () async => sessionExpiredCalls++));

    // Uygulamadaki oturum: access token'ın süresi dolmuş, refresh token geçerli
    await SessionManager.updateTokens(token: 'access-0', refreshToken: 'refresh-1');
  });

  test('süresi dolmuş token yenilenir ve istek tekrarlanır', () async {
    final response = await dio.get<List<dynamic>>('tasks');

    expect(response.statusCode, 200);
    expect(backend.refreshCalls, 1);
    expect(GeneralDataHolder.jwtToken, 'access-1');
    expect(GeneralDataHolder.refreshToken, 'refresh-2');
    expect(await StorageUtils.getToken(), 'access-1');
    expect(await StorageUtils.getRefreshToken(), 'refresh-2');
    expect(sessionExpiredCalls, 0);
  });

  test('aynı anda 401 alan istekler tek yenilemeyi bekler', () async {
    final responses = await Future.wait([dio.get<List<dynamic>>('tasks'), dio.get<List<dynamic>>('categories'), dio.get<List<dynamic>>('conversations')]);

    expect(responses.map((r) => r.statusCode), [200, 200, 200]);
    expect(backend.refreshCalls, 1);
  });

  test('yenileme reddedilirse oturum bir kez kapanır', () async {
    backend.refreshRejects = true;

    final results = await Future.wait([
      dio.get<List<dynamic>>('tasks').then<Object>((r) => r).catchError((Object e) => e),
      dio.get<List<dynamic>>('categories').then<Object>((r) => r).catchError((Object e) => e),
    ]);

    for (final result in results) {
      expect(result, isA<DioException>().having((e) => e.response?.statusCode, 'status', 401));
    }
    expect(backend.refreshCalls, 1);
    expect(sessionExpiredCalls, 1);
    expect(GeneralDataHolder.isLoggedIn, isFalse);
    expect(await StorageUtils.getRefreshToken(), isNull);
  });

  test('sunucuya ulaşılamazsa oturum kapanmaz, bağlantı hatası döner', () async {
    backend.offline = true;

    await expectLater(
      dio.get<List<dynamic>>('tasks'),
      throwsA(isA<DioException>().having((e) => e.type, 'type', DioExceptionType.connectionError)),
    );
    expect(sessionExpiredCalls, 0);
    expect(GeneralDataHolder.jwtToken, 'access-0');
    expect(GeneralDataHolder.refreshToken, 'refresh-1');
  });

  test('refresh token yoksa (eski sürümden kalan oturum) yenileme denenmez, oturum kapanır', () async {
    await SessionManager.updateTokens(token: 'access-0', refreshToken: '');

    await expectLater(dio.get<List<dynamic>>('tasks'), throwsA(isA<DioException>()));
    expect(backend.refreshCalls, 0);
    expect(sessionExpiredCalls, 1);
  });

  test('token’sız istekteki 401 (yanlış şifre) yenileme tetiklemez', () async {
    await SessionManager.logout();

    await expectLater(
      dio.post<Map<String, dynamic>>('auth/login', data: {'email': 'a@b.c', 'password': 'x'}),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)),
    );
    expect(backend.refreshCalls, 0);
    expect(sessionExpiredCalls, 0);
  });
}
