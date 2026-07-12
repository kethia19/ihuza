import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/conversation.dart';

/// Reads/writes `conversations/{id}` and its `messages` subcollection.
class ChatRepository {
  ChatRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _conversations =>
      _db.collection('conversations');

  /// Live inbox for a user: every thread they're part of, most-recent first
  /// (client-side sort → no composite index).
  Stream<List<Conversation>> watchConversations(String uid) {
    return _conversations
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Conversation.fromDoc).toList();
      list.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
      return list;
    });
  }

  /// Live message stream for one thread, oldest → newest.
  Stream<List<Message>> watchMessages(String conversationId) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Message.fromDoc).toList();
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  /// Creates the conversation only if it doesn't exist yet, so re-opening a
  /// chat never wipes its history.
  Future<void> ensureConversation(Conversation conversation) async {
    final ref = _conversations.doc(conversation.id);
    final snap = await ref.get();
    if (!snap.exists) await ref.set(conversation.toMap());
  }

  /// Adds a message and updates the thread's preview fields in one atomic batch
  /// so the inbox ordering/preview stays consistent with the messages.
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final now = DateTime.now();
    final msgRef =
        _conversations.doc(conversationId).collection('messages').doc();

    final batch = _db.batch();
    batch.set(msgRef, {
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(now),
    });
    batch.update(_conversations.doc(conversationId), {
      'lastMessage': text,
      'lastMessageAt': Timestamp.fromDate(now),
      'lastSenderId': senderId,
    });
    await batch.commit();
  }
}
