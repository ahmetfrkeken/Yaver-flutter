import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/models/user.dart';
import '../../../../core/network/data_state.dart';
import '../../data/auth_repository.dart';

part 'auth_provider.g.dart';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  DataState<User> build() => const DataInitial();

  Future<void> login(String email, String password) async {
    state = const DataLoading();
    final result = await getIt<AuthRepository>().login(email, password);
    if (!ref.mounted) return;
    state = result;
  }

  Future<void> register(String email, String password) async {
    state = const DataLoading();
    final result = await getIt<AuthRepository>().register(email, password);
    if (!ref.mounted) return;
    state = result;
  }

  /// Giriş/kayıt modu değişince eski hata mesajını temizlemek için
  void reset() => state = const DataInitial();
}
