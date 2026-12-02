import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/models/user.dart';
import '../../../../core/network/data_state.dart';
import '../../../../core/utils/general_data_holder.dart';
import '../../../auth/data/auth_repository.dart';

part 'splash_provider.g.dart';

enum SplashDestination { auth, tasks }

@riverpod
class SplashNotifier extends _$SplashNotifier {
  @override
  DataState<User> build() => const DataInitial();

  /// Nereye gidileceğine karar verir. Token yoksa giriş ekranı;
  /// varsa kullanıcı tazelenir. Ağ hatasında bile görevlere gidilir
  /// (görev ekranı kendi hata durumunu gösterir). 401'de interceptor zaten
  /// giriş ekranına yönlendirdiği için null döner.
  Future<SplashDestination?> resolveDestination() async {
    if (!GeneralDataHolder.isLoggedIn) return SplashDestination.auth;

    state = const DataLoading();
    final result = await getIt<AuthRepository>().refreshCurrentUser();
    if (ref.mounted) state = result;

    if (!GeneralDataHolder.isLoggedIn) return null;
    return SplashDestination.tasks;
  }
}
