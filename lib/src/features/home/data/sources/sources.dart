import 'package:clone_whatsapp_round34/src/features/home/data/models/models.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

abstract class HomeRemoteDataSource {
  Future<List<ChatSummaryModel>> getChats();
  Future<List<ChatSummaryModel>> searchChats(String query);
  Future<void> pinChat(String chatId);
  Future<void> muteChat(String chatId);
  Future<void> archiveChat(String chatId);
  Future<void> toggleUnreadChat(String chatId);
  Future<void> deleteChat(String chatId);
  Future<void> markAsRead(String chatId);
  Future<void> updateLastMessage(String chatId, String message, String time);
  Future<ChatSummaryModel> addChat(ChatSummaryModel chat);
  Future<List<Map<String, dynamic>>> getMessages(String chatId);
  Future<void> addMessage(String chatId, Map<String, dynamic> message);
  Future<void> deleteMessage(String chatId, int index);
  Future<void> clearMessages(String chatId);
  Future<void> toggleStarMessage(String chatId, int index);
  Future<void> togglePinMessage(String chatId, int index);
  Future<void> reactToMessage(String chatId, int index, String? reaction);
  Future<List<Map<String, dynamic>>> getStarredMessages();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final SharedPreferences? prefs;
  final String Function()? accountId;
  String? _loadedKey;
  late final String _seed;
  HomeRemoteDataSourceImpl({this.prefs, this.accountId}) {
    _seed = _encode();
  }
  String _encode() => jsonEncode({
        'chats': _mockChats.map((c) => c.toJson()).toList(),
        'messages': _messagesByChatId,
      });
  void _load() {
    if (prefs == null) return;
    final key = 'demo_chats_v1_${accountId?.call() ?? 'preview'}';
    if (_loadedKey == key) return;
    final data =
        jsonDecode(prefs!.getString(key) ?? _seed) as Map<String, dynamic>;
    final chats = (data['chats'] as List)
        .map((c) =>
            ChatSummaryModel.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList();
    final messages = (data['messages'] as Map).map((key, value) => MapEntry(
        key as String,
        (value as List)
            .map((m) => Map<String, dynamic>.from(m as Map))
            .toList()));
    _mockChats
      ..clear()
      ..addAll(chats);
    _messagesByChatId
      ..clear()
      ..addAll(messages);
    _loadedKey = key;
  }

  Future<void> _persist() async {
    if (prefs != null && !await prefs!.setString(_loadedKey!, _encode())) {
      throw StateError('Unable to save local messages.');
    }
  }

  final List<ChatSummaryModel> _mockChats = [
    const ChatSummaryModel(
      id: '1',
      name: 'Ahmed Ali',
      avatar: 'assets/images/circle.png',
      lastMessage: 'Hey! Are we still meeting for lunch today?',
      time: '11:42 AM',
      unreadCount: 2,
      isOnline: true,
      isPinned: true,
    ),
    const ChatSummaryModel(
      id: '2',
      name: 'Sarah Connor',
      avatar: 'assets/images/circle.png',
      lastMessage: '📄 Document: Design_System_v2.pdf',
      time: '10:15 AM',
      unreadCount: 0,
      isOnline: false,
    ),
    const ChatSummaryModel(
      id: '3',
      name: 'Flutter Developers EG',
      avatar: 'assets/images/circle.png',
      lastMessage: 'Omar: Flutter 3.44 is amazing!',
      time: 'Yesterday',
      unreadCount: 5,
      isOnline: true,
      isPinned: true,
      isGroup: true,
    ),
    const ChatSummaryModel(
      id: '4',
      name: 'Mohamed Abouzaid',
      avatar: 'assets/images/circle.png',
      lastMessage: 'Great job on the clean architecture implementation!',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: true,
    ),
    const ChatSummaryModel(
      id: '5',
      name: 'Mariam Khaled',
      avatar: 'assets/images/circle.png',
      lastMessage: '🎤 Voice message (0:34)',
      time: 'Monday',
      unreadCount: 0,
      isOnline: false,
    ),
    const ChatSummaryModel(
      id: '6',
      name: 'Khaled Hassan',
      avatar: 'assets/images/circle.png',
      lastMessage: '📷 Image: Sunset_Beach.jpg',
      time: 'Sunday',
      unreadCount: 1,
      isOnline: false,
    ),
  ];

  final Map<String, List<Map<String, dynamic>>> _messagesByChatId = {
    '1': [
      {
        "id": "1_1",
        "msg": "Hello Ahmed! How are you doing today?",
        "isMe": true,
        "time": "11:40 AM",
        "isStarred": false,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
      {
        "id": "1_2",
        "msg": "I'm doing great! Just finished reviewing the Sprint tasks.",
        "isMe": false,
        "time": "11:41 AM",
        "isStarred": false,
        "isPinned": false,
        "reaction": "👍",
        "replyTo": null,
      },
      {
        "id": "1_3",
        "msg": "Hey! Are we still meeting for lunch today?",
        "isMe": false,
        "time": "11:42 AM",
        "isStarred": true,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
    ],
    '2': [
      {
        "id": "2_0",
        "msg": "Good morning Sarah! Could you send the updated Figma specs?",
        "isMe": true,
        "time": "10:12 AM",
        "isStarred": false,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
      {
        "id": "2_1",
        "msg": "📄 Document: Design_System_v2.pdf",
        "isMe": false,
        "time": "10:15 AM",
        "isStarred": false,
        "isPinned": false,
        "reaction": "❤️",
        "replyTo": null,
      },
    ],
    '3': [
      {
        "id": "3_0",
        "msg": "Check out the clean architecture guidelines file!",
        "isMe": false,
        "time": "Yesterday",
        "isStarred": true,
        "isPinned": true,
        "reaction": "🔥",
        "replyTo": null,
      },
      {
        "id": "3_1",
        "msg": "Omar: Flutter 3.44 is amazing!",
        "isMe": false,
        "time": "Yesterday",
        "isStarred": false,
        "isPinned": false,
        "reaction": "🎉",
        "replyTo": null,
      },
    ],
    '4': [
      {
        "id": "4_0",
        "msg":
            "Thanks Mohamed! We refactored everything into BLoC & Clean Architecture.",
        "isMe": true,
        "time": "Yesterday",
        "isStarred": false,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
      {
        "id": "4_1",
        "msg": "Great job on the clean architecture implementation!",
        "isMe": false,
        "time": "Yesterday",
        "isStarred": true,
        "isPinned": false,
        "reaction": "🙏",
        "replyTo": null,
      },
    ],
    '5': [
      {
        "id": "5_0",
        "msg": "Let me know once you're free to sync on the call.",
        "isMe": true,
        "time": "Monday",
        "isStarred": false,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
      {
        "id": "5_1",
        "msg": "🎤 Voice message (0:34)",
        "isMe": false,
        "time": "Monday",
        "isStarred": false,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
    ],
    '6': [
      {
        "id": "6_0",
        "msg": "Look at this shot from the North Coast trip!",
        "isMe": false,
        "time": "Sunday",
        "isStarred": false,
        "isPinned": false,
        "reaction": null,
        "replyTo": null,
      },
      {
        "id": "6_1",
        "msg": "📷 Image: Sunset_Beach.jpg",
        "isMe": false,
        "time": "Sunday",
        "isStarred": false,
        "isPinned": false,
        "reaction": "❤️",
        "replyTo": null,
      },
    ],
  };

  @override
  Future<List<ChatSummaryModel>> getChats() async {
    _load();
    final sorted = List<ChatSummaryModel>.from(_mockChats);
    sorted.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return 0;
    });
    return sorted;
  }

  @override
  Future<List<ChatSummaryModel>> searchChats(String query) async {
    _load();
    final q = query.toLowerCase().trim();
    final all = await getChats();
    if (q.isEmpty) return all;
    return all.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.lastMessage.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<void> pinChat(String chatId) async {
    _load();
    final index = _mockChats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _mockChats[index] =
          _mockChats[index].copyWith(isPinned: !_mockChats[index].isPinned);
    }
    await _persist();
  }

  @override
  Future<void> muteChat(String chatId) async {
    _load();
    final index = _mockChats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _mockChats[index] =
          _mockChats[index].copyWith(isMuted: !_mockChats[index].isMuted);
    }
    await _persist();
  }

  @override
  Future<void> archiveChat(String chatId) async {
    _load();
    final index = _mockChats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _mockChats[index] =
          _mockChats[index].copyWith(isArchived: !_mockChats[index].isArchived);
    }
    await _persist();
  }

  @override
  Future<void> toggleUnreadChat(String chatId) async {
    _load();
    final index = _mockChats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      final current = _mockChats[index].unreadCount;
      _mockChats[index] =
          _mockChats[index].copyWith(unreadCount: current > 0 ? 0 : 1);
    }
    await _persist();
  }

  @override
  Future<void> deleteChat(String chatId) async {
    _load();
    _mockChats.removeWhere((c) => c.id == chatId);
    _messagesByChatId.remove(chatId);
    await _persist();
  }

  @override
  Future<void> markAsRead(String chatId) async {
    _load();
    final index = _mockChats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _mockChats[index] = _mockChats[index].copyWith(unreadCount: 0);
    }
    await _persist();
  }

  @override
  Future<void> updateLastMessage(
      String chatId, String message, String time) async {
    _load();
    final index = _mockChats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      final updated = _mockChats.removeAt(index).copyWith(
            lastMessage: message,
            time: time,
            unreadCount: 0,
          );
      _mockChats.insert(0, updated);
    }
    await _persist();
  }

  @override
  Future<ChatSummaryModel> addChat(ChatSummaryModel chat) async {
    _load();
    final existing = _mockChats.where((c) => c.id == chat.id);
    if (existing.isNotEmpty) return existing.first;
    _mockChats.insert(0, chat);
    _messagesByChatId[chat.id] = [];
    await _persist();
    return chat;
  }

  @override
  Future<List<Map<String, dynamic>>> getMessages(String chatId) async {
    _load();
    if (!_messagesByChatId.containsKey(chatId)) {
      _messagesByChatId[chatId] = [];
    }
    return List<Map<String, dynamic>>.from(
        _messagesByChatId[chatId]!.map((m) => Map<String, dynamic>.from(m)));
  }

  @override
  Future<void> addMessage(String chatId, Map<String, dynamic> message) async {
    _load();
    if (!_messagesByChatId.containsKey(chatId)) {
      _messagesByChatId[chatId] = [];
    }
    _messagesByChatId[chatId]!.add(Map<String, dynamic>.from(message));
    await updateLastMessage(
      chatId,
      message['msg'] as String? ?? '',
      message['time'] as String? ?? 'Just now',
    );
    await _persist();
  }

  @override
  Future<void> deleteMessage(String chatId, int index) async {
    _load();
    final list = _messagesByChatId[chatId];
    if (list != null && index >= 0 && index < list.length) {
      list.removeAt(index);
      if (list.isEmpty) {
        await updateLastMessage(chatId, '', '');
      } else {
        final last = list.last;
        await updateLastMessage(
          chatId,
          last['msg'] as String? ?? '',
          last['time'] as String? ?? 'Just now',
        );
      }
    }
    await _persist();
  }

  @override
  Future<void> clearMessages(String chatId) async {
    _load();
    _messagesByChatId[chatId] = [];
    await updateLastMessage(chatId, '', 'Now');
    await _persist();
  }

  @override
  Future<void> toggleStarMessage(String chatId, int index) async {
    _load();
    final list = _messagesByChatId[chatId];
    if (list != null && index >= 0 && index < list.length) {
      list[index]['isStarred'] = !(list[index]['isStarred'] == true);
    }
    await _persist();
  }

  @override
  Future<void> togglePinMessage(String chatId, int index) async {
    _load();
    final list = _messagesByChatId[chatId];
    if (list != null && index >= 0 && index < list.length) {
      list[index]['isPinned'] = !(list[index]['isPinned'] == true);
    }
    await _persist();
  }

  @override
  Future<void> reactToMessage(
      String chatId, int index, String? reaction) async {
    _load();
    final list = _messagesByChatId[chatId];
    if (list != null && index >= 0 && index < list.length) {
      if (list[index]['reaction'] == reaction) {
        list[index]['reaction'] = null;
      } else {
        list[index]['reaction'] = reaction;
      }
    }
    await _persist();
  }

  @override
  Future<List<Map<String, dynamic>>> getStarredMessages() async {
    _load();
    final result = <Map<String, dynamic>>[];
    for (final chat in _mockChats) {
      final msgs = _messagesByChatId[chat.id] ?? [];
      for (int i = 0; i < msgs.length; i++) {
        if (msgs[i]['isStarred'] == true) {
          result.add({
            'chatId': chat.id,
            'chatName': chat.name,
            'sender': msgs[i]['isMe'] == true ? 'You' : chat.name,
            'date': msgs[i]['time'] as String? ?? '',
            'message': msgs[i]['msg'] as String? ?? '',
            'index': i,
          });
        }
      }
    }
    return result;
  }
}
