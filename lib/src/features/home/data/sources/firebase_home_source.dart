import '../../domain/repositories/message_mutations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/combine_latest.dart';
import '../models/models.dart';
import 'sources.dart';

abstract interface class LiveHomeDataSource {
  Stream<List<ChatSummaryModel>> watchChats();
  Stream<List<Map<String, dynamic>>> watchMessages(String chatId);
}

/// Text messaging backend. Attachments require Storage and are rejected here
/// rather than publishing device-local paths to other users.
class FirebaseHomeDataSource
    implements HomeRemoteDataSource, LiveHomeDataSource {
  FirebaseHomeDataSource(this.db, this.auth);
  final FirebaseFirestore db;
  final FirebaseAuth auth;
  String get _uid => auth.currentUser!.uid;
  CollectionReference<Map<String, dynamic>> get _chats =>
      db.collection('chats');
  CollectionReference<Map<String, dynamic>> get _preferences =>
      db.collection('profiles').doc(_uid).collection('chatPreferences');
  final _visibleMessages = <String, List<Map<String, dynamic>>>{};

  int _millis(dynamic value) =>
      value is Timestamp ? value.millisecondsSinceEpoch : 0;
  String _time(dynamic value) => value is Timestamp
      ? DateFormat('HH:mm').format(value.toDate().toLocal())
      : '';

  ChatSummaryModel _summary(
      String id, Map<String, dynamic> data, Map<String, dynamic> prefs) {
    final members = List<String>.from(data['members'] as List);
    final names = Map<String, dynamic>.from(data['names'] as Map);
    final other = members.firstWhere((id) => id != _uid, orElse: () => _uid);
    final updated = _millis(data['updatedAt']);
    final cleared = _millis(prefs['clearedAt']);
    return ChatSummaryModel(
      id: id,
      name: data['isGroup'] == true
          ? data['name'] as String
          : names[other] as String? ?? 'User',
      avatar: 'assets/images/circle.png',
      lastMessage:
          updated <= cleared ? '' : data['lastMessage'] as String? ?? '',
      time: _time(data['updatedAt']),
      unreadCount: prefs['markedUnread'] == true ||
              (data['lastSenderId'] != _uid &&
                  updated > _millis(prefs['readAt']))
          ? 1
          : 0,
      isPinned: prefs['isPinned'] == true,
      isMuted: prefs['isMuted'] == true,
      isArchived: prefs['isArchived'] == true,
      isGroup: data['isGroup'] == true,
      memberPhones: List<String>.from(data['phones'] as List? ?? []),
    );
  }

  @override
  Stream<List<ChatSummaryModel>> watchChats() => combineLatest(
        _chats.where('members', arrayContains: _uid).snapshots(),
        _preferences.snapshots(),
        (chats, preferences) {
          final prefs = {
            for (final doc in preferences.docs) doc.id: doc.data()
          };
          final docs = chats.docs.toList()
            ..sort((a, b) => _millis(b.data()['updatedAt'])
                .compareTo(_millis(a.data()['updatedAt'])));
          final result = docs
              .where((doc) {
                final hiddenAt = prefs[doc.id]?['hiddenAt'];
                return hiddenAt == null ||
                    _millis(doc.data()['updatedAt']) > _millis(hiddenAt);
              })
              .map((doc) => _summary(doc.id, doc.data(), prefs[doc.id] ?? {}))
              .toList();
          return [
            ...result.where((c) => c.isPinned),
            ...result.where((c) => !c.isPinned)
          ];
        },
      );

  @override
  Future<List<ChatSummaryModel>> getChats() => watchChats().first;
  @override
  Future<List<ChatSummaryModel>> searchChats(String query) async {
    final q = query.trim().toLowerCase();
    return (await getChats())
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.lastMessage.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _toggle(String chatId, String key) =>
      db.runTransaction((tx) async {
        final ref = _preferences.doc(chatId);
        final snapshot = await tx.get(ref);
        tx.set(
            ref, {key: snapshot.data()?[key] != true}, SetOptions(merge: true));
      });
  @override
  Future<void> pinChat(String chatId) => _toggle(chatId, 'isPinned');
  @override
  Future<void> muteChat(String chatId) => _toggle(chatId, 'isMuted');
  @override
  Future<void> archiveChat(String chatId) => _toggle(chatId, 'isArchived');
  @override
  Future<void> toggleUnreadChat(String chatId) =>
      _toggle(chatId, 'markedUnread');
  @override
  Future<void> deleteChat(String chatId) => _preferences
      .doc(chatId)
      .set({'hiddenAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  @override
  Future<void> markAsRead(String chatId) => _preferences.doc(chatId).set(
      {'readAt': FieldValue.serverTimestamp(), 'markedUnread': false},
      SetOptions(merge: true));
  @override
  Future<void> updateLastMessage(
      String chatId, String message, String time) async {
    // Only addMessage may update the shared preview, atomically with the message.
  }

  @override
  Future<ChatSummaryModel> addChat(ChatSummaryModel chat) async {
    final phones = chat.memberPhones
        .map((p) => p.replaceAll(RegExp(r'[\s()-]'), ''))
        .toSet();
    if (phones.isEmpty ||
        phones.length > 49 ||
        phones.any((p) => !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(p))) {
      throw StateError(
          'Enter registered phone numbers in international format.');
    }
    final user = auth.currentUser!;
    final names = <String, String>{_uid: user.displayName ?? user.phoneNumber!};
    for (final phone in phones) {
      final entry = (await db.collection('directory').doc(phone).get()).data();
      if (entry == null) throw StateError('No registered account for $phone.');
      names[entry['uid'] as String] = entry['name'] as String;
    }
    final members = names.keys.toList()..sort();
    if (members.length < 2 || (!chat.isGroup && members.length != 2)) {
      throw StateError('Choose another registered user.');
    }
    final ref =
        chat.isGroup ? _chats.doc() : _chats.doc('direct_${members.join('_')}');
    final data = <String, dynamic>{
      'members': members,
      'names': names,
      'phones': {...phones, user.phoneNumber!}.toList(),
      'name': chat.name.trim(),
      'isGroup': chat.isGroup,
      'createdBy': _uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageId': '',
      'lastSenderId': _uid,
    };
    await db.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (!existing.exists) tx.set(ref, data);
    });
    await _preferences
        .doc(ref.id)
        .set({'hiddenAt': FieldValue.delete()}, SetOptions(merge: true));
    final saved = (await ref.get()).data()!;
    return _summary(ref.id, saved, {});
  }

  @override
  Stream<List<Map<String, dynamic>>> watchMessages(String chatId) =>
      combineLatest(
        _chats
            .doc(chatId)
            .collection('messages')
            .orderBy('createdAt')
            .snapshots(includeMetadataChanges: true),
        _preferences.doc(chatId).snapshots(),
        (messages, preferences) {
          final prefs = preferences.data() ?? {};
          final hidden =
              List<String>.from(prefs['hiddenMessages'] as List? ?? []);
          final starred = List<String>.from(prefs['starred'] as List? ?? []);
          final pinned = List<String>.from(prefs['pinned'] as List? ?? []);
          final result = messages.docs
              .where((doc) =>
                  !hidden.contains(doc.id) &&
                  (_millis(doc.data()['createdAt']) >
                          _millis(prefs['clearedAt']) ||
                      doc.metadata.hasPendingWrites))
              .map((doc) {
            final data = doc.data();
            return <String, dynamic>{
              'id': doc.id,
              'msg': data['text'],
              'isMe': data['senderId'] == _uid,
              'time': _time(data['createdAt']),
              'createdAt': _millis(data['createdAt']),
              'isStarred': starred.contains(doc.id),
              'isPinned': pinned.contains(doc.id),
              'replyTo': data['replyTo'],
              'reaction': (data['reactions'] as Map?)?[_uid],
              'reactions': data['reactions'] ?? {},
              'deliveryStatus':
                  doc.metadata.hasPendingWrites ? 'pending' : 'sent',
            };
          }).toList();
          _visibleMessages[chatId] = result;
          return result;
        },
      );
  @override
  Future<List<Map<String, dynamic>>> getMessages(String chatId) =>
      watchMessages(chatId).first;

  @override
  Future<void> addMessage(String chatId, Map<String, dynamic> message) async {
    final text = (message['msg'] as String? ?? '').trim();
    if (text.isEmpty || text.length > 10000) {
      throw StateError('Message must contain 1–10000 characters.');
    }
    if (message['audioPath'] != null ||
        [
          '📷 Image:',
          '📸 Photo:',
          '📄 Document:',
          '🎵 Audio:',
          '🎤 Voice message',
          '📍 Location:',
          '📍 Exact Location:',
          '👤 Contact:'
        ].any(text.startsWith)) {
      throw UnsupportedError(
          'Media upload and location sharing are not connected yet. Send a text message.');
    }
    final reply = message['replyTo'] as Map?;
    final ref = _chats.doc(chatId);
    final batch = db.batch();
    batch.set(ref.collection('messages').doc(message['id'] as String), {
      'text': text,
      'senderId': _uid,
      'createdAt': FieldValue.serverTimestamp(),
      'reactions': <String, String>{},
      'replyTo':
          reply == null ? null : {'id': reply['id'], 'msg': reply['msg']},
    });
    batch.update(ref, {
      'lastMessage': text,
      'lastSenderId': _uid,
      'lastMessageId': message['id'],
      'updatedAt': FieldValue.serverTimestamp()
    });
    await batch.commit();
  }

  Future<void> mutateMessage(String chatId, String id, MessageMutation mutation,
      {String? reaction}) async {
    final prefs = _preferences.doc(chatId);
    switch (mutation) {
      case MessageMutation.delete:
        await prefs.set({
          'hiddenMessages': FieldValue.arrayUnion([id])
        }, SetOptions(merge: true));
      case MessageMutation.star:
      case MessageMutation.pin:
        final field = mutation == MessageMutation.star ? 'starred' : 'pinned';
        await db.runTransaction((tx) async {
          final snapshot = await tx.get(prefs);
          final ids = List<String>.from(snapshot.data()?[field] as List? ?? []);
          if (!ids.remove(id)) ids.add(id);
          tx.set(prefs, {field: ids}, SetOptions(merge: true));
        });
      case MessageMutation.react:
        await _chats.doc(chatId).collection('messages').doc(id).update({
          'reactions.$_uid': reaction ?? FieldValue.delete(),
        });
    }
  }

  Future<String> _messageId(String chatId, int index) async {
    final messages = _visibleMessages[chatId] ?? await getMessages(chatId);
    if (index < 0 || index >= messages.length) {
      throw StateError('Message no longer exists.');
    }
    return messages[index]['id'] as String;
  }

  @override
  Future<void> deleteMessage(String chatId, int index) async {
    final id = await _messageId(chatId, index);
    await _preferences.doc(chatId).set({
      'hiddenMessages': FieldValue.arrayUnion([id])
    }, SetOptions(merge: true));
  }

  @override
  Future<void> clearMessages(String chatId) => _preferences.doc(chatId).set(
      {'clearedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));

  Future<void> _toggleMessage(String chatId, int index, String field) async {
    final id = await _messageId(chatId, index);
    await db.runTransaction((tx) async {
      final ref = _preferences.doc(chatId);
      final prefs = await tx.get(ref);
      final ids = List<String>.from(prefs.data()?[field] as List? ?? []);
      if (!ids.remove(id)) ids.add(id);
      tx.set(ref, {field: ids}, SetOptions(merge: true));
    });
  }

  @override
  Future<void> toggleStarMessage(String chatId, int index) =>
      _toggleMessage(chatId, index, 'starred');
  @override
  Future<void> togglePinMessage(String chatId, int index) =>
      _toggleMessage(chatId, index, 'pinned');
  @override
  Future<void> reactToMessage(
      String chatId, int index, String? reaction) async {
    final id = await _messageId(chatId, index);
    await _chats.doc(chatId).collection('messages').doc(id).update({
      'reactions.$_uid': reaction ?? FieldValue.delete(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getStarredMessages() async {
    final result = <Map<String, dynamic>>[];
    for (final chat in await getChats()) {
      final messages = await getMessages(chat.id);
      for (var i = 0; i < messages.length; i++) {
        final message = messages[i];
        if (message['isStarred'] == true) {
          result.add({
            'chatId': chat.id,
            'chatName': chat.name,
            'sender': message['isMe'] == true ? 'You' : chat.name,
            'date': message['time'],
            'message': message['msg'],
            'index': i,
          });
        }
      }
    }
    return result;
  }
}
