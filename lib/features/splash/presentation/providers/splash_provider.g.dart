// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'splash_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SplashNotifier)
final splashProvider = SplashNotifierProvider._();

final class SplashNotifierProvider
    extends $NotifierProvider<SplashNotifier, DataState<User>> {
  SplashNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splashProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splashNotifierHash();

  @$internal
  @override
  SplashNotifier create() => SplashNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState<User> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataState<User>>(value),
    );
  }
}

String _$splashNotifierHash() => r'07ebd0f136a1776cc5beb106a57a15a7a09f980c';

abstract class _$SplashNotifier extends $Notifier<DataState<User>> {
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
