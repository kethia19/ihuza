import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';

/// Reads/writes `users/{uid}/notifications/{id}`.
///
/// NOTE (design decision worth explaining): notifications are written from the
/// client here for simplicity. In production this belongs in a Cloud Function
/// triggered by the application status change, so students can't forge their
/// own notifications and startups can't spam. The app code wouldn't change —
/// only *who* writes the document.
class NotificationRepository {
  NotificationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _items(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  /// Live list of a user's notifications, newest first (client-side sort → no
  /// composite index needed).
  Stream<List<AppNotification>> watch(String uid) {
    return _items(uid).snapshots().map((snap) {
      final list = snap.docs.map(AppNotification.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Sends a notification to [uid]. Called when a startup updates an
  /// application's status.
  Future<void> send(String uid, AppNotification notification) {
    return _items(uid).add(notification.toMap());
  }

  Future<void> markRead(String uid, String notificationId) {
    return _items(uid).doc(notificationId).update({'read': true});
  }

  /// Marks every unread notification as read in one batch.
  Future<void> markAllRead(String uid) async {
    final unread =
        await _items(uid).where('read', isEqualTo: false).get();
    final batch = _db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }
}
