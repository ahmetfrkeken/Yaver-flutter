import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/data_state.dart';
import '../../../auth/data/auth_repository.dart';

part 'delete_account_provider.g.dart';

/// Hesap silme isteğinin durumu (diyalogdaki yükleniyor / hata gösterimi için).
@riverpod
class DeleteAccountNotifier extends _$DeleteAccountNotifier {
  @override
  DataState<void> build() => const DataInitial();

  /// Başarılıysa oturum kapatılmış olur; yönlendirme çağıranın işi.
  Future<DataState<void>> deleteAccount(String password) async {
    state = const DataLoading();
    final result = await getIt<AuthRepository>().deleteAccount(password);
    if (ref.mounted) state = result;
    return result;
  }

  /// Kullanıcı şifreyi düzeltmeye başlayınca eski hata kalkar.
  void clearError() {
    if (state is DataError) state = const DataInitial();
  }
}
