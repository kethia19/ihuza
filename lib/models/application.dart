import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

/// A student's application to an opportunity. Mirrors `applications/{id}`.
///
/// Kept as a TOP-LEVEL collection (not nested under an opportunity) so both
/// sides get a cheap single-field query:
///   • student  → where studentId == me   (the "My Applications" screen)
///   • startup  → where startupId == mine (the applicant pipeline)
/// Denormalised titles/names let both lists render without extra reads.
class Application {
  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String startupId;
  final String startupName;
  final String studentId;
  final String studentName;
  final String? studentPhotoUrl;
  final ApplicationStatus status;

  /// Optional short pitch the student includes when applying.
  final String? message;
  final DateTime appliedAt;

  /// Set when the startup moves the applicant to the "interview" stage and
  /// proposes a slot. Null until then. Surfaced on the student's application.
  final DateTime? interviewAt;

  const Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupId,
    required this.startupName,
    required this.studentId,
    required this.studentName,
    this.studentPhotoUrl,
    this.status = ApplicationStatus.applied,
    this.message,
    required this.appliedAt,
    this.interviewAt,
  });

  factory Application.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Application(
      id: doc.id,
      opportunityId: data['opportunityId'] as String? ?? '',
      opportunityTitle: data['opportunityTitle'] as String? ?? '',
      startupId: data['startupId'] as String? ?? '',
      startupName: data['startupName'] as String? ?? '',
      studentId: data['studentId'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      studentPhotoUrl: data['studentPhotoUrl'] as String?,
      status: ApplicationStatus.fromString(data['status'] as String?),
      message: data['message'] as String?,
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      interviewAt: (data['interviewAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'opportunityId': opportunityId,
        'opportunityTitle': opportunityTitle,
        'startupId': startupId,
        'startupName': startupName,
        'studentId': studentId,
        'studentName': studentName,
        'studentPhotoUrl': studentPhotoUrl,
        'status': status.asString,
        'message': message,
        'appliedAt': Timestamp.fromDate(appliedAt),
        'interviewAt':
            interviewAt == null ? null : Timestamp.fromDate(interviewAt!),
      };
}
