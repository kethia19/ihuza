import 'package:cloud_firestore/cloud_firestore.dart';

/// A 1:1 chat thread between a student and a startup, scoped to the role the
/// student applied for. Mirrors `conversations/{id}`.
///
/// The document id is the same as the application id (`studentId_opportunityId`)
/// so there is exactly one thread per application — opening chat from either
/// side lands in the same conversation with no duplicates.
///
/// [participants] holds both user ids so each side can query its own threads
/// with a single `arrayContains` — cheap and index-free.
class Conversation {
  final String id;
  final List<String> participants; // [studentId, startupAdminUid]
  final String studentId;
  final String studentName;
  final String startupId;
  final String startupName;
  final String startupAdminUid;
  final String opportunityId;
  final String opportunityTitle;

  // Denormalised preview fields for the inbox list.
  final String lastMessage;
  final DateTime lastMessageAt;
  final String lastSenderId;
  final DateTime createdAt;

  const Conversation({
    required this.id,
    required this.participants,
    required this.studentId,
    required this.studentName,
    required this.startupId,
    required this.startupName,
    required this.startupAdminUid,
    required this.opportunityId,
    required this.opportunityTitle,
    this.lastMessage = '',
    required this.lastMessageAt,
    this.lastSenderId = '',
    required this.createdAt,
  });

  /// Name of the *other* participant, from [uid]'s point of view — so a student
  /// sees the startup's name and vice-versa.
  String otherName(String uid) => uid == studentId ? startupName : studentName;

  factory Conversation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Conversation(
      id: doc.id,
      participants:
          List<String>.from(data['participants'] as List? ?? const []),
      studentId: data['studentId'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      startupId: data['startupId'] as String? ?? '',
      startupName: data['startupName'] as String? ?? '',
      startupAdminUid: data['startupAdminUid'] as String? ?? '',
      opportunityId: data['opportunityId'] as String? ?? '',
      opportunityTitle: data['opportunityTitle'] as String? ?? '',
      lastMessage: data['lastMessage'] as String? ?? '',
      lastMessageAt:
          (data['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastSenderId: data['lastSenderId'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'participants': participants,
        'studentId': studentId,
        'studentName': studentName,
        'startupId': startupId,
        'startupName': startupName,
        'startupAdminUid': startupAdminUid,
        'opportunityId': opportunityId,
        'opportunityTitle': opportunityTitle,
        'lastMessage': lastMessage,
        'lastMessageAt': Timestamp.fromDate(lastMessageAt),
        'lastSenderId': lastSenderId,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

/// A single chat message. Mirrors `conversations/{id}/messages/{id}`.
class Message {
  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  factory Message.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Message(
      id: doc.id,
      senderId: data['senderId'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'senderId': senderId,
        'text': text,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
