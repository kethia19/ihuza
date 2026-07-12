import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/application.dart';
import '../models/enums.dart';

/// Reads/writes the top-level `applications/{id}` collection.
class ApplicationRepository {
  ApplicationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _apps =>
      _db.collection('applications');

  /// A student's own applications — powers the "My Applications" screen and
  /// updates live as a startup changes their status.
  ///
  /// Single-field `where` + client-side sort avoids a composite index (see the
  /// note in OpportunityRepository for the scalability trade-off).
  Stream<List<Application>> watchByStudent(String studentId) {
    return _apps
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map((snap) => _sortedByApplied(snap.docs));
  }

  /// Every application to a given startup — the admin's applicant pipeline.
  Stream<List<Application>> watchByStartup(String startupId) {
    return _apps
        .where('startupId', isEqualTo: startupId)
        .snapshots()
        .map((snap) => _sortedByApplied(snap.docs));
  }

  /// Applications to one specific opportunity (startup drilling into a role).
  Stream<List<Application>> watchByOpportunity(String opportunityId) {
    return _apps
        .where('opportunityId', isEqualTo: opportunityId)
        .snapshots()
        .map((snap) => _sortedByApplied(snap.docs));
  }

  List<Application> _sortedByApplied(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final list = docs.map(Application.fromDoc).toList();
    list.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    return list;
  }

  /// Whether this student has already applied to this opportunity — used to
  /// disable the Apply button and prevent duplicates.
  Stream<bool> watchHasApplied({
    required String studentId,
    required String opportunityId,
  }) {
    return _apps
        .where('studentId', isEqualTo: studentId)
        .where('opportunityId', isEqualTo: opportunityId)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isNotEmpty);
  }

  Future<void> apply(Application application) {
    // Deterministic id "studentId_opportunityId" makes a duplicate application
    // impossible at the database level, not just in the UI.
    final id = '${application.studentId}_${application.opportunityId}';
    return _apps.doc(id).set(application.toMap());
  }

  Future<void> updateStatus(String applicationId, ApplicationStatus status) {
    return _apps.doc(applicationId).update({'status': status.asString});
  }

  /// Moves an applicant to the interview stage AND records the proposed slot
  /// in a single write, so the student sees the status and the time together.
  Future<void> scheduleInterview(String applicationId, DateTime slot) {
    return _apps.doc(applicationId).update({
      'status': ApplicationStatus.interview.asString,
      'interviewAt': Timestamp.fromDate(slot),
    });
  }

  Future<void> withdraw(String applicationId) => _apps.doc(applicationId).delete();
}
