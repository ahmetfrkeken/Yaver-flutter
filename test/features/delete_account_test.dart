import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaver/core/di/injection.dart';
import 'package:yaver/core/network/data_state.dart';
import 'package:yaver/core/theme/app_theme.dart';
import 'package:yaver/features/auth/data/auth_repository.dart';
import 'package:yaver/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:yaver/l10n/app_localizations.dart';

class FakeAuthRepository implements AuthRepository {
  final List<String> attempts = [];

  @override
  Future<DataState<void>> deleteAccount(String password) async {
    attempts.add(password);
    // Gerçek istek gibi biraz sürsün; diyalog arada yükleniyor durumuna geçer
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (password != 'dogru-sifre') return const DataError(message: 'Şifre yanlış', statusCode: 403);
    return const DataSuccess(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late FakeAuthRepository repo;
  bool? dialogResult;

  setUp(() async {
    await getIt.reset();
    repo = FakeAuthRepository();
    getIt.registerSingleton<AuthRepository>(repo);
    dialogResult = null;
  });

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => dialogResult = await showDeleteAccountDialog(context),
                child: const Text('aç'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
  }

  testWidgets('şifre girilmeden silme butonu kapalı', (tester) async {
    await openDialog(tester);
    final button = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Kalıcı olarak sil'));
    expect(button.onPressed, isNull);
  });

  testWidgets('yanlış şifrede hata diyalogda görünür, diyalog açık kalır', (tester) async {
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'yanlis');
    await tester.pump();
    await tester.tap(find.text('Kalıcı olarak sil'));
    await tester.pump(); // istek sürerken alan kapalı (yükleniyor karesi)
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    await tester.pumpAndSettle();

    expect(repo.attempts, ['yanlis']);
    expect(find.text('Şifre yanlış'), findsOneWidget);
    expect(find.text('Hesabın silinsin mi?'), findsOneWidget);
    expect(dialogResult, isNull);

    // Alan istek sırasında kapandığı için odağı kaybeder; hatadan sonra tekrar odaklanır
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus, isTrue);

    // Şifre düzeltilmeye başlanınca eski hata kalkar
    await tester.enterText(find.byType(TextField), 'yanlis2');
    await tester.pump();
    expect(find.text('Şifre yanlış'), findsNothing);
  });

  testWidgets('doğru şifreyle diyalog kapanır ve true döner', (tester) async {
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'dogru-sifre');
    await tester.pump();
    await tester.tap(find.text('Kalıcı olarak sil'));
    await tester.pumpAndSettle();

    expect(find.text('Hesabın silinsin mi?'), findsNothing);
    expect(dialogResult, isTrue);
  });

  testWidgets('vazgeçince false döner, istek atılmaz', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(dialogResult, isFalse);
    expect(repo.attempts, isEmpty);
  });
}
