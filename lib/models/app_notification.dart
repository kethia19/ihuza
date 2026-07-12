import 'package:cloud_firestore/cloud_firestore.dart';

/// What triggered a notification — used to pick an icon and (later) deep-link.
enum NotificationType {
  applicationUpdate,
  interview,
  general;

  String get asString => name;

  static NotificationType fromString(String? value) =>
      NotificationType.values.firstWhere(
        (t) => t.name == value,
        orElse: () => NotificationType.general,
      );
}

/// A per-user notification. Mirrors `users/{uid}/notifications/{id}`.
///
/// Stored in a subcollection under each user so a student's notifications are
/// naturally scoped and queried without a where-clause.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final bool read;

  /// Id of the thing this refers to (an application or opportunity).
  final String? relatedId;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.type = NotificationType.general,
    this.read = false,
    this.relatedId,
    required this.createdAt,
  });

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppNotification(
      id: doc.id,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: NotificationType.fromString(data['type'] as String?),
      read: data['read'] as bool? ?? false,
      relatedId: data['relatedId'] as String?,
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'body': body,
        'type': type.asString,
        'read': read,
        'relatedId': relatedId,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
