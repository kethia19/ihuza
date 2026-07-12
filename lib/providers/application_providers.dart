import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/application.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

/// The signed-in student's applications, live. Drives "My Applications" and
/// updates the instant a startup changes an application's status.
final myApplicationsProvider = StreamProvider<List<Application>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(const []);
  return ref.watch(applicationRepositoryProvider).watchByStudent(user.uid);
});

/// Every application to a startup — the admin's full applicant pipeline.
final startupApplicationsProvider =
    StreamProvider.family<List<Application>, String>((ref, startupId) {
  return ref.watch(applicationRepositoryProvider).watchByStartup(startupId);
});

/// Applications to one specific opportunity.
final opportunityApplicationsProvider =
    StreamProvider.family<List<Application>, String>((ref, opportunityId) {
  return ref
      .watch(applicationRepositoryProvider)
      .watchByOpportunity(opportunityId);
});

/// Whether the signed-in student has already applied to [opportunityId].
/// Used to swap the Apply button for an "Applied" state in real time.
final hasAppliedProvider =
    StreamProvider.family<bool, String>((ref, opportunityId) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(false);
  return ref.watch(applicationRepositoryProvider).watchHasApplied(
        studentId: user.uid,
        opportunityId: opportunityId,
      );
});
