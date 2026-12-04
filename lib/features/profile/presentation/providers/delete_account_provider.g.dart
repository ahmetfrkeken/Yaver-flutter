// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_account_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Hesap silme isteğinin durumu (diyalogdaki yükleniyor / hata gösterimi için).

@ProviderFor(DeleteAccountNotifier)
final deleteAccountProvider = DeleteAccountNotifierProvider._();

/// Hesap silme isteğinin durumu (diyalogdaki yükleniyor / hata gösterimi için).
final class DeleteAccountNotifierProvider extends $NotifierProvider<DeleteAccountNotifier, DataState<void>> {
  /// Hesap silme isteğinin durumu (diyalogdaki yükleniyor / hata gösterimi için).
  DeleteAccountNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteAccountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteAccountNotifierHash();

  @$internal
  @override
  DeleteAccountNotifier create() => DeleteAccountNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState<void> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DataState<void>>(value));
  }
}

String _$deleteAccountNotifierHash() => r'ffc4eab51468b06402064c752afee8e37f07604e';

/// Hesap silme isteğinin durumu (diyalogdaki yükleniyor / hata gösterimi için).

abstract class _$DeleteAccountNotifier extends $Notifier<DataState<void>> {
  DataState<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DataState<void>, DataState<void>>;
    final element =
        ref.element
            as $ClassProviderElement<AnyNotifier<DataState<void>, DataState<void>>, DataState<void>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
