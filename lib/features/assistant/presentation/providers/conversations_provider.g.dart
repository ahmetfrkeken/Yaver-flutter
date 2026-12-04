// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversations_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Asistan sohbetleri, en son konuşulan en üstte.

@ProviderFor(ConversationsNotifier)
final conversationsProvider = ConversationsNotifierProvider._();

/// Asistan sohbetleri, en son konuşulan en üstte.
final class ConversationsNotifierProvider
    extends $NotifierProvider<ConversationsNotifier, DataState<List<Conversation>>> {
  /// Asistan sohbetleri, en son konuşulan en üstte.
  ConversationsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationsNotifierHash();

  @$internal
  @override
  ConversationsNotifier create() => ConversationsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState<List<Conversation>> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DataState<List<Conversation>>>(value));
  }
}

String _$conversationsNotifierHash() => r'7df883f61a7b6b101c87f382e7911ecb6b9e4318';

/// Asistan sohbetleri, en son konuşulan en üstte.

abstract class _$ConversationsNotifier extends $Notifier<DataState<List<Conversation>>> {
  DataState<List<Conversation>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DataState<List<Conversation>>, DataState<List<Conversation>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DataState<List<Conversation>>, DataState<List<Conversation>>>,
              DataState<List<Conversation>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
