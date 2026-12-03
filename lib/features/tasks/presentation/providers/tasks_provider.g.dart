// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Görev listesi. Ekleme/güncelleme/silme sonrası liste yeniden çekilmez,
/// sunucunun döndürdüğü görevle yerel liste güncellenir.
/// Tamamlama ve silme "iyimser" (optimistic): önce ekranda değişir, hata olursa geri alınır.

@ProviderFor(TasksNotifier)
final tasksProvider = TasksNotifierProvider._();

/// Görev listesi. Ekleme/güncelleme/silme sonrası liste yeniden çekilmez,
/// sunucunun döndürdüğü görevle yerel liste güncellenir.
/// Tamamlama ve silme "iyimser" (optimistic): önce ekranda değişir, hata olursa geri alınır.
final class TasksNotifierProvider
    extends $NotifierProvider<TasksNotifier, DataState<List<Task>>> {
  /// Görev listesi. Ekleme/güncelleme/silme sonrası liste yeniden çekilmez,
  /// sunucunun döndürdüğü görevle yerel liste güncellenir.
  /// Tamamlama ve silme "iyimser" (optimistic): önce ekranda değişir, hata olursa geri alınır.
  TasksNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasksNotifierHash();

  @$internal
  @override
  TasksNotifier create() => TasksNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState<List<Task>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataState<List<Task>>>(value),
    );
  }
}

String _$tasksNotifierHash() => r'3cd2460b64be65b39d535c60098d47f44f7a7845';

/// Görev listesi. Ekleme/güncelleme/silme sonrası liste yeniden çekilmez,
/// sunucunun döndürdüğü görevle yerel liste güncellenir.
/// Tamamlama ve silme "iyimser" (optimistic): önce ekranda değişir, hata olursa geri alınır.

abstract class _$TasksNotifier extends $Notifier<DataState<List<Task>>> {
  DataState<List<Task>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DataState<List<Task>>, DataState<List<Task>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DataState<List<Task>>, DataState<List<Task>>>,
              DataState<List<Task>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
