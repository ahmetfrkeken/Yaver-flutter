// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
/// sohbet listesi (başlık, sıra) arka planda yenilenir.

@ProviderFor(ChatNotifier)
final chatProvider = ChatNotifierFamily._();

/// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
/// sohbet listesi (başlık, sıra) arka planda yenilenir.
final class ChatNotifierProvider extends $NotifierProvider<ChatNotifier, ChatState> {
  /// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
  /// sohbet listesi (başlık, sıra) arka planda yenilenir.
  ChatNotifierProvider._({required ChatNotifierFamily super.from, required int super.argument})
    : super(
        retry: null,
        name: r'chatProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatNotifierHash();

  @override
  String toString() {
    return r'chatProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChatNotifier create() => ChatNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<ChatState>(value));
  }

  @override
  bool operator ==(Object other) {
    return other is ChatNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatNotifierHash() => r'1fe3749c9de28e0d1ee6de76258f79703af2c0a4';

/// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
/// sohbet listesi (başlık, sıra) arka planda yenilenir.

final class ChatNotifierFamily extends $Family
    with $ClassFamilyOverride<ChatNotifier, ChatState, ChatState, ChatState, int> {
  ChatNotifierFamily._()
    : super(
        retry: null,
        name: r'chatProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
  /// sohbet listesi (başlık, sıra) arka planda yenilenir.

  ChatNotifierProvider call(int conversationId) => ChatNotifierProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'chatProvider';
}

/// Tek bir sohbetin mesajları. Asistan görevleri değiştirirse görev listesi ve
/// sohbet listesi (başlık, sıra) arka planda yenilenir.

abstract class _$ChatNotifier extends $Notifier<ChatState> {
  late final _$args = ref.$arg as int;
  int get conversationId => _$args;

  ChatState build(int conversationId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChatState, ChatState>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<ChatState, ChatState>, ChatState, Object?, Object?>;
    return element.handleCreate(ref, () => build(_$args));
  }
}
