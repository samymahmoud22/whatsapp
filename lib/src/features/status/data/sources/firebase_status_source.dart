import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/entities.dart';
import 'sources.dart';

class FirebaseStatusDataSource implements StatusRemoteDataSource {
  FirebaseStatusDataSource(this.db, this.auth);
  final FirebaseFirestore db;
  final FirebaseAuth auth;
  String get _uid => auth.currentUser!.uid;
  CollectionReference<Map<String, dynamic>> get _stories =>
      db.collection('stories');

  @override
  Future<List<UserStatusEntity>> getStatuses() async {
    final snapshot =
        await _stories.where('audience', arrayContains: _uid).get();
    final groups =
        <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
    final now = DateTime.now();
    for (final doc in snapshot.docs) {
      final expires = doc.data()['expiresAt'] as Timestamp?;
      if (expires == null || !expires.toDate().isAfter(now)) continue;
      groups.putIfAbsent(doc.data()['ownerId'] as String, () => []).add(doc);
    }
    groups.putIfAbsent(_uid, () => []);
    final result = groups.entries.map((entry) {
      final docs = entry.value
        ..sort((a, b) => (a.data()['createdAt'] as Timestamp)
            .compareTo(b.data()['createdAt'] as Timestamp));
      return UserStatusEntity(
        id: entry.key,
        userName: entry.key == _uid
            ? auth.currentUser!.displayName ?? 'User'
            : docs.last.data()['ownerName'] as String,
        userAvatar: 'assets/images/circle.png',
        isMyStatus: entry.key == _uid,
        lastUpdated: docs.isEmpty
            ? ''
            : DateFormat('HH:mm').format(
                (docs.last.data()['createdAt'] as Timestamp)
                    .toDate()
                    .toLocal()),
        isViewed: docs
            .every((doc) => (doc.data()['viewedBy'] as Map).containsKey(_uid)),
        stories: docs
            .map((doc) => StatusStoryItemEntity(
                  id: doc.id,
                  text: doc.data()['text'] as String,
                  colorValue: doc.data()['color'] as int,
                  timestamp: DateFormat('HH:mm').format(
                      (doc.data()['createdAt'] as Timestamp)
                          .toDate()
                          .toLocal()),
                  viewedBy: (doc.data()['viewedBy'] as Map)
                      .values
                      .cast<String>()
                      .toList(),
                ))
            .toList(),
      );
    }).toList();
    result.sort((a, b) => a.isMyStatus
        ? -1
        : b.isMyStatus
            ? 1
            : a.userName.compareTo(b.userName));
    return result;
  }

  @override
  Future<void> addTextStatus(String text, int colorValue) async {
    if (text.trim().isEmpty || text.length > 700) {
      throw StateError('Status must contain 1–700 characters.');
    }
    final chats = await db
        .collection('chats')
        .where('members', arrayContains: _uid)
        .get();
    final audience = <String>{_uid};
    for (final chat in chats.docs) {
      audience.addAll(List<String>.from(chat.data()['members'] as List));
    }
    await _stories.add({
      'ownerId': _uid,
      'ownerName': auth.currentUser!.displayName ?? 'User',
      'audience': audience.toList(),
      'text': text.trim(),
      'color': colorValue,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt':
          Timestamp.fromDate(DateTime.now().add(const Duration(hours: 24))),
      'viewedBy': <String, String>{},
    });
  }

  @override
  Future<void> addMediaStatus(String mediaPath, String caption) async {
    throw UnsupportedError('Media status upload is not connected yet.');
  }

  @override
  Future<void> deleteMyStory(String storyId) => _stories.doc(storyId).delete();
  @override
  Future<void> markAsViewed(String statusId) async {
    if (statusId == _uid) return;
    final snapshot =
        await _stories.where('audience', arrayContains: _uid).get();
    final now = DateTime.now();
    for (final doc in snapshot.docs) {
      if (doc.data()['ownerId'] != statusId ||
          !(doc.data()['expiresAt'] as Timestamp).toDate().isAfter(now)) {
        continue;
      }
      await doc.reference
          .update({'viewedBy.$_uid': auth.currentUser!.displayName ?? 'User'});
    }
  }
}
