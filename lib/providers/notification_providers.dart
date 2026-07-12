import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

/// Live notifications for the signed-in user.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watch(user.uid);
});

/// Derived unread count — powers the badge on the bell icon. Because it watches
/// [notificationsProvider], the badge updates the instant a notification
/// arrives or is marked read.
final unreadCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsProvider).asData?.value ?? const [];
  return items.where((n) => !n.read).length;
});
