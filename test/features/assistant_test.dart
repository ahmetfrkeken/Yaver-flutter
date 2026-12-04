import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaver/core/di/injection.dart';
import 'package:yaver/core/network/data_state.dart';
import 'package:yaver/core/theme/app_theme.dart';
import 'package:yaver/features/assistant/data/assistant_repository.dart';
import 'package:yaver/features/assistant/data/models/chat_message.dart';
import 'package:yaver/features/assistant/data/models/conversation.dart';
import 'package:yaver/features/assistant/presentation/providers/chat_provider.dart';
import 'package:yaver/features/assistant/presentation/providers/conversations_provider.dart';
import 'package:yaver/features/assistant/presentation/widgets/chat_bubble.dart';
import 'package:yaver/features/assistant/presentation/widgets/delete_proposal_card.dart';
import 'package:yaver/features/assistant/presentation/widgets/tag_text.dart';
import 'package:yaver/features/tasks/data/models/task.dart';
import 'package:yaver/features/tasks/data/tasks_repository.dart';
import 'package:yaver/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:yaver/l10n/app_localizations.dart';

final _now = DateTime.utc(2026, 12, 4);

ChatMessage _message(int id, MessageRole role, String content, {MessageAction? action}) =>
    ChatMessage(id: id, role: role, content: content, action: action, createdAt: _now);

MessageAction _proposal(ActionStatus status) => MessageAction(
  type: ActionType.deleteTasks,
  status: status,
  tasks: const [ActionTask(id: 7, title: 'Eski görev')],
);

class FakeAssistantRepository implements AssistantRepository {
  List<Conversation> conversations = [];
  List<ChatMessage> messages = [];
  DataState<SendMessageResponse>? nextSend;
  DataState<ActionResponse>? nextAction;
  bool failNextDelete = false;
  int getMessagesCalls = 0;

  @override
  Future<DataState<List<Conversation>>> getConversations() async => DataSuccess([...conversations]);

  @override
  Future<DataState<Conversation>> createConversation() async {
    final conversation = Conversation(
      id: conversations.length + 1,
      title: 'Yeni sohbet',
      createdAt: _now,
      updatedAt: _now,
    );
    conversations.add(conversation);
    return DataSuccess(conversation);
  }

  @override
  Future<DataState<void>> deleteConversation(int id) async {
    if (failNextDelete) return const DataError(message: 'hata');
    conversations.removeWhere((c) => c.id == id);
    return const DataSuccess(null);
  }

  @override
  Future<DataState<List<ChatMessage>>> getMessages(int conversationId) async {
    getMessagesCalls++;
    return DataSuccess([...messages]);
  }

  @override
  Future<DataState<SendMessageResponse>> sendMessage(int conversationId, String content, {DateTime? today}) async =>
      nextSend!;

  @override
  Future<DataState<ActionResponse>> confirmAction(int conversationId, int messageId) async => nextAction!;

  @override
  Future<DataState<ActionResponse>> cancelAction(int conversationId, int messageId) async => nextAction!;
}

class CountingTasksRepository implements TasksRepository {
  int getTasksCalls = 0;

  @override
  Future<DataState<List<Task>>> getTasks() async {
    getTasksCalls++;
    return const DataSuccess([]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('modeller', () {
    test('silme önerili asistan mesajı çözülür', () {
      final message = ChatMessage.fromJson({
        'id': 3,
        'role': 'ASSISTANT',
        'content': 'Silmemi onaylar mısın?',
        'action': {
          'type': 'DELETE_TASKS',
          'status': 'PENDING',
          'tasks': [
            {'id': 7, 'title': 'Eski görev'},
          ],
        },
        'createdAt': '2026-12-04T10:00:00Z',
      });
      expect(message.isUser, isFalse);
      expect(message.action!.isPending, isTrue);
      expect(message.action!.tasks.single.title, 'Eski görev');
    });

    test('mesaj isteği bugünü saatsiz gönderir', () {
      final json = SendMessageRequest(content: 'yarın toplantı', today: DateTime(2026, 12, 4, 23, 30)).toJson();
      expect(json, {'content': 'yarın toplantı', 'today': '2026-12-04'});
    });
  });

  group('splitTags', () {
    List<String> tags(String text, [List<String> known = const []]) =>
        splitTags(text, knownTags: known).where((p) => p.isTag).map((p) => p.text).toList();

    test('tek kelimelik etiketleri Türkçe harflerle bulur', () {
      expect(tags('#toplantı ve #iş-planı eklendi.'), ['#toplantı', '#iş-planı']);
    });

    test('kelime içindeki # etiket sayılmaz', () {
      expect(tags('C# öğren, a#b'), isEmpty);
    });

    test('bilinen boşluklu etiket bütün olarak tanınır', () {
      expect(tags('Etiket: #iş planı.', ['iş planı']), ['#iş planı']);
      expect(tags('Etiket: #iş planları', ['iş planı']), ['#iş']);
    });

    test('parçalar birleşince metin aynen geri gelir', () {
      const text = '• Rapor #acil (yarın)\n• Sunum #iş';
      expect(splitTags(text).map((p) => p.text).join(), text);
    });
  });

  group('sohbet', () {
    late FakeAssistantRepository repo;
    late CountingTasksRepository tasksRepo;
    late ProviderContainer container;
    const id = 1;

    setUp(() async {
      await getIt.reset();
      repo = FakeAssistantRepository()
        ..conversations = [Conversation(id: id, title: 'Yeni sohbet', createdAt: _now, updatedAt: _now)]
        ..messages = [_message(1, MessageRole.user, 'merhaba'), _message(2, MessageRole.assistant, 'Merhaba!')];
      tasksRepo = CountingTasksRepository();
      getIt
        ..registerSingleton<AssistantRepository>(repo)
        ..registerSingleton<TasksRepository>(tasksRepo);
      container = ProviderContainer();
      // autoDispose provider'lar test boyunca canlı kalsın (ekranda görev listesi ve sohbet listesi açık)
      container.listen(chatProvider(id), (_, _) {});
      container.listen(tasksProvider, (_, _) {});
      container.listen(conversationsProvider, (_, _) {});
      await container.read(chatProvider(id).notifier).fetchMessages();
      await container.read(tasksProvider.notifier).fetchTasks();
      tasksRepo.getTasksCalls = 0;
    });

    tearDown(() => container.dispose());

    ChatState chat() => container.read(chatProvider(id));
    List<ChatMessage> messages() => (chat().messages as DataSuccess<List<ChatMessage>>).data;

    test('gönderilen mesaj ve cevap eklenir, görev değiştiyse görevler yenilenir', () async {
      repo.nextSend = DataSuccess(
        SendMessageResponse(
          userMessage: _message(3, MessageRole.user, 'rapor ekle'),
          reply: _message(4, MessageRole.assistant, '"Rapor" eklendi.'),
          tasksChanged: true,
        ),
      );
      final future = container.read(chatProvider(id).notifier).send('  rapor ekle ');
      expect(chat().sendingText, 'rapor ekle');

      await future;
      expect(chat().isSending, isFalse);
      expect(messages().map((m) => m.id), [1, 2, 3, 4]);
      await Future<void>.delayed(Duration.zero);
      expect(tasksRepo.getTasksCalls, 1);
    });

    test('görev değişmediyse görev listesi yenilenmez', () async {
      repo.nextSend = DataSuccess(
        SendMessageResponse(
          userMessage: _message(3, MessageRole.user, 'nasılsın'),
          reply: _message(4, MessageRole.assistant, 'İyiyim.'),
          tasksChanged: false,
        ),
      );
      await container.read(chatProvider(id).notifier).send('nasılsın');
      await Future<void>.delayed(Duration.zero);
      expect(tasksRepo.getTasksCalls, 0);
    });

    test('gönderim başarısızsa liste değişmez, bekleme durumu kalkar', () async {
      repo.nextSend = const DataError(message: 'Asistan şu an meşgul', statusCode: 503);
      final result = await container.read(chatProvider(id).notifier).send('rapor ekle');
      expect(result, isA<DataError>());
      expect(chat().isSending, isFalse);
      expect(messages().length, 2);
    });

    test('boş mesaj gönderilmez', () async {
      final result = await container.read(chatProvider(id).notifier).send('   ');
      expect(result, isA<DataInitial>());
      expect(chat().isSending, isFalse);
    });

    test('silme onaylanınca kart güncellenir ve görevler yenilenir', () async {
      repo.messages.add(_message(5, MessageRole.assistant, 'Silinsin mi?', action: _proposal(ActionStatus.pending)));
      await container.read(chatProvider(id).notifier).fetchMessages(silent: true);

      repo.nextAction = DataSuccess(
        ActionResponse(
          message: _message(5, MessageRole.assistant, 'Silinsin mi?', action: _proposal(ActionStatus.confirmed)),
          tasksChanged: true,
        ),
      );
      await container.read(chatProvider(id).notifier).confirmAction(messages().last);

      expect(messages().last.action!.status, ActionStatus.confirmed);
      expect(chat().resolvingIds, isEmpty);
      await Future<void>.delayed(Duration.zero);
      expect(tasksRepo.getTasksCalls, 1);
    });

    test('öneri zaten sonuçlanmışsa (409) mesajlar yeniden çekilir', () async {
      repo.messages.add(_message(5, MessageRole.assistant, 'Silinsin mi?', action: _proposal(ActionStatus.pending)));
      await container.read(chatProvider(id).notifier).fetchMessages(silent: true);
      final calls = repo.getMessagesCalls;

      repo.nextAction = const DataError(message: 'Bu öneri zaten sonuçlandı', statusCode: 409);
      await container.read(chatProvider(id).notifier).cancelAction(messages().last);
      await Future<void>.delayed(Duration.zero);

      expect(repo.getMessagesCalls, calls + 1);
    });

    test('sohbet silinemezse listeye geri döner', () async {
      repo.failNextDelete = true;
      final notifier = container.read(conversationsProvider.notifier);
      await notifier.fetchConversations();
      final conversation = (container.read(conversationsProvider) as DataSuccess<List<Conversation>>).data.single;

      final result = await notifier.deleteConversation(conversation);
      expect(result, isA<DataError>());
      expect((container.read(conversationsProvider) as DataSuccess<List<Conversation>>).data, hasLength(1));
    });
  });

  group('DeleteProposalCard', () {
    Future<void> pump(WidgetTester tester, MessageAction action, {VoidCallback? onConfirm}) => tester.pumpWidget(
      MaterialApp(
        // Uygulama teması şart: temadaki butonlar tam genişlik, kartın satırında hata vermemeli
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          // Sohbet ekranındaki gibi: liste içinde, balonun altında
          body: ListView(
            children: [
              ChatBubble(
                text: 'Silinsin mi?',
                isUser: false,
                footer: DeleteProposalCard(
                  action: action,
                  isResolving: false,
                  onConfirm: onConfirm ?? () {},
                  onCancel: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    testWidgets('bekleyen öneride Sil / Vazgeç butonları var', (tester) async {
      var confirmed = false;
      await pump(tester, _proposal(ActionStatus.pending), onConfirm: () => confirmed = true);

      expect(find.text('• Eski görev'), findsOneWidget);
      expect(find.text('Vazgeç'), findsOneWidget);
      await tester.tap(find.text('Sil'));
      expect(confirmed, isTrue);
    });

    testWidgets('sonuçlanan öneride buton yerine durum yazar', (tester) async {
      await pump(tester, _proposal(ActionStatus.confirmed));
      expect(find.text('Sil'), findsNothing);
      expect(find.text('Silindi'), findsOneWidget);
    });
  });
}
