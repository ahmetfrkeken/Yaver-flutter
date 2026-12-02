// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AuthNotifier)
final authProvider = AuthNotifierProvider._();

final class AuthNotifierProvider
    extends $NotifierProvider<AuthNotifier, DataState<User>> {
  AuthNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authNotifierHash();

  @$internal
  @override
  AuthNotifier create() => AuthNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState<User> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataState<User>>(value),
    );
  }
}

String _$authNotifierHash() => r'81fb0a0eee3f174c819bad33c07ab24dbed823df';

abstract class _$AuthNotifier extends $Notifier<DataState<User>> {
  DataState<User> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DataState<User>, DataState<User>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DataState<User>, DataState<User>>,
              DataState<User>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
