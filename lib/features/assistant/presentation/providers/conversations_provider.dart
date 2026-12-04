import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/data_state.dart';
import '../../data/assistant_repository.dart';
import '../../data/models/conversation.dart';

part 'conversations_provider.g.dart';

/// Asistan sohbetleri, en son konuşulan en üstte.
@riverpod
class ConversationsNotifier extends _$ConversationsNotifier {
  AssistantRepository get _repository => getIt<AssistantRepository>();

  @override
  DataState<List<Conversation>> build() {
    Future.microtask(fetchConversations);
    return const DataLoading();
  }

  List<Conversation>? get _current => switch (state) {
    DataSuccess(:final data) => data,
    _ => null,
  };

  void _set(List<Conversation> conversations) =>
      state = DataSuccess([...conversations]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));

  /// [silent]: mesaj gönderildikten sonra başlık/sıra güncellensin diye arka planda yenileme
  Future<DataState<List<Conversation>>> fetchConversations({bool silent = false}) async {
    if (!silent) state = const DataLoading();

    final result = await _repository.getConversations();
    if (!ref.mounted) return result;

    if (result is DataSuccess<List<Conversation>>) {
      _set(result.data);
    } else if (!silent || _current == null) {
      state = result;
    }
    return result;
  }

  Future<DataState<Conversation>> createConversation() async {
    final result = await _repository.createConversation();
    if (!ref.mounted) return result;

    final current = _current;
    if (result is DataSuccess<Conversation> && current != null) _set([result.data, ...current]);
    return result;
  }

  /// İyimser: önce listeden kalkar, hata olursa geri gelir
  Future<DataState<void>> deleteConversation(Conversation conversation) async {
    final before = _current;
    if (before != null) _set(before.where((c) => c.id != conversation.id).toList());

    final result = await _repository.deleteConversation(conversation.id);
    if (!ref.mounted) return result;

    if (result is DataError && before != null) _set(before);
    return result;
  }
}
