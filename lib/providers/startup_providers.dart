import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/startup.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

/// The startup managed by the signed-in admin, streamed live so verification
/// status changes (pending → verified) reflect immediately in the UI.
final myStartupProvider = StreamProvider<Startup?>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null || user.startupId == null) return Stream.value(null);
  return ref.watch(startupRepositoryProvider).watchStartup(user.startupId!);
});

/// Any startup by id (e.g. shown on an opportunity's details screen).
final startupByIdProvider =
    StreamProvider.family<Startup?, String>((ref, id) {
  return ref.watch(startupRepositoryProvider).watchStartup(id);
});
