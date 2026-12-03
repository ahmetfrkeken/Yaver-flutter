// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kullanıcının kategorileri (alfabetik). Görev listesi, görev formu ve kategori ekranı kullanır.

@ProviderFor(CategoriesNotifier)
final categoriesProvider = CategoriesNotifierProvider._();

/// Kullanıcının kategorileri (alfabetik). Görev listesi, görev formu ve kategori ekranı kullanır.
final class CategoriesNotifierProvider
    extends $NotifierProvider<CategoriesNotifier, DataState<List<Category>>> {
  /// Kullanıcının kategorileri (alfabetik). Görev listesi, görev formu ve kategori ekranı kullanır.
  CategoriesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesNotifierHash();

  @$internal
  @override
  CategoriesNotifier create() => CategoriesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState<List<Category>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataState<List<Category>>>(value),
    );
  }
}

String _$categoriesNotifierHash() =>
    r'43c4c765b221391a2261fd9dca3c45e37fd68f35';

/// Kullanıcının kategorileri (alfabetik). Görev listesi, görev formu ve kategori ekranı kullanır.

abstract class _$CategoriesNotifier
    extends $Notifier<DataState<List<Category>>> {
  DataState<List<Category>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<DataState<List<Category>>, DataState<List<Category>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DataState<List<Category>>, DataState<List<Category>>>,
              DataState<List<Category>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
