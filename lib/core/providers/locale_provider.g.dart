// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Seçili dil. MaterialApp bunu izler; değişince tüm uygulama yeni dille çizilir.
/// AuthInterceptor da aynı kodu Accept-Language olarak gönderir.

@ProviderFor(LocaleNotifier)
final localeProvider = LocaleNotifierProvider._();

/// Seçili dil. MaterialApp bunu izler; değişince tüm uygulama yeni dille çizilir.
/// AuthInterceptor da aynı kodu Accept-Language olarak gönderir.
final class LocaleNotifierProvider
    extends $NotifierProvider<LocaleNotifier, Locale> {
  /// Seçili dil. MaterialApp bunu izler; değişince tüm uygulama yeni dille çizilir.
  /// AuthInterceptor da aynı kodu Accept-Language olarak gönderir.
  LocaleNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeNotifierHash();

  @$internal
  @override
  LocaleNotifier create() => LocaleNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$localeNotifierHash() => r'13d6cc44d9e1eaf4a0ae6aa7b8fdf14db5fab327';

/// Seçili dil. MaterialApp bunu izler; değişince tüm uygulama yeni dille çizilir.
/// AuthInterceptor da aynı kodu Accept-Language olarak gönderir.

abstract class _$LocaleNotifier extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
