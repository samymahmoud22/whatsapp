import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });
  const chat = ChatSummaryModel(
      id: 'test', name: 'Test', avatar: '', lastMessage: '', time: '');
  Map<String, dynamic> message(String id) =>
      {'id': id, 'msg': 'Hello', 'time': '12:30', 'isMe': true};

  test('messages and personal flags survive source recreation', () async {
    final first = HomeRemoteDataSourceImpl(prefs: prefs);
    await first.addChat(chat);
    await first.addMessage(chat.id, message('m1'));
    await first.pinChat(chat.id);
    await first.archiveChat(chat.id);
    await first.toggleStarMessage(chat.id, 0);
    await first.reactToMessage(chat.id, 0, '👍');
    final restored = HomeRemoteDataSourceImpl(prefs: prefs);
    final saved =
        (await restored.getChats()).firstWhere((c) => c.id == chat.id);
    expect(saved.isPinned && saved.isArchived, isTrue);
    final messages = await restored.getMessages(chat.id);
    expect(messages.single['isStarred'], isTrue);
    expect(messages.single['reaction'], '👍');
  });
  test(
      'new chats have no fabricated message and deleting the last message clears preview',
      () async {
    final source = HomeRemoteDataSourceImpl(prefs: prefs);
    await source.addChat(chat);
    expect(await source.getMessages(chat.id), isEmpty);
    await source.addMessage(chat.id, message('m1'));
    await source.deleteMessage(chat.id, 0);
    final restored = HomeRemoteDataSourceImpl(prefs: prefs);
    expect(await restored.getMessages(chat.id), isEmpty);
    expect(
        (await restored.getChats())
            .firstWhere((c) => c.id == chat.id)
            .lastMessage,
        '');
  });
  test('switching demo accounts cannot expose the previous account messages',
      () async {
    var account = 'alice';
    final source =
        HomeRemoteDataSourceImpl(prefs: prefs, accountId: () => account);
    await source.addChat(chat);
    await source.addMessage(chat.id, message('alice-message'));
    account = 'bob';
    expect(await source.getMessages(chat.id), isEmpty);
    account = 'alice';
    expect((await source.getMessages(chat.id)).single['id'], 'alice-message');
  });
  test('deleted chats stay deleted after restart', () async {
    final source = HomeRemoteDataSourceImpl(prefs: prefs);
    await source.deleteChat('1');
    final restored = HomeRemoteDataSourceImpl(prefs: prefs);
    expect((await restored.getChats()).any((c) => c.id == '1'), isFalse);
  });
}
