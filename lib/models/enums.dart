/// Domain enums shared across the app, each with helpers to (de)serialize
/// to the plain strings we store in Firestore.
///
/// Storing enums as strings (not indexes) keeps the database self-documenting
/// and stable even if we reorder the enum later — a small but real
/// maintainability decision.
library;

/// Who a user is on the platform. Drives which screens and actions they see.
enum UserRole {
  student,
  startupAdmin;

  String get asString => name;

  static UserRole fromString(String? value) => UserRole.values.firstWhere(
        (r) => r.name == value,
        orElse: () => UserRole.student,
      );

  String get label => this == UserRole.student ? 'Student' : 'Startup';
}

/// Whether a startup is allowed to post opportunities. Only [verified]
/// startups (recognised by ALU's Ventures Lab / Student Ventures Programme)
/// can publish, which is how we keep the platform trustworthy.
enum VerificationStatus {
  pending,
  verified,
  rejected;

  String get asString => name;

  static VerificationStatus fromString(String? value) =>
      VerificationStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => VerificationStatus.pending,
      );

  String get label => switch (this) {
        VerificationStatus.pending => 'Pending verification',
        VerificationStatus.verified => 'Verified',
        VerificationStatus.rejected => 'Not recognised',
      };
}

/// Lifecycle of a posted opportunity.
enum OpportunityStatus {
  open,
  closed;

  String get asString => name;

  static OpportunityStatus fromString(String? value) =>
      OpportunityStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => OpportunityStatus.open,
      );
}

/// Lifecycle of a student's application, mirrored in the mockup's status
/// badges (Under Review, Shortlisted, etc.).
enum ApplicationStatus {
  applied,
  shortlisted,
  interview,
  accepted,
  rejected;

  String get asString => name;

  static ApplicationStatus fromString(String? value) =>
      ApplicationStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => ApplicationStatus.applied,
      );

  String get label => switch (this) {
        ApplicationStatus.applied => 'Under review',
        ApplicationStatus.shortlisted => 'Shortlisted',
        ApplicationStatus.interview => 'Interview',
        ApplicationStatus.accepted => 'Accepted',
        ApplicationStatus.rejected => 'Closed',
      };
}
