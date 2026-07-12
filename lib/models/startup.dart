import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

/// A student-led venture. Mirrors a document in `startups/{startupId}`.
///
/// Only startups whose [verificationStatus] is [VerificationStatus.verified]
/// may post opportunities. Verification models ALU's real gatekeeping: a
/// startup is legitimate only if recognised by the Ventures Lab / Student
/// Ventures Programme, captured here by [venturesLabAffiliated] + admin review.
class Startup {
  final String id;
  final String name;
  final String description;
  final String sector; // e.g. HealthTech, CircularEconomy, EdTech
  final String? logoUrl;
  final VerificationStatus verificationStatus;

  /// Claimed affiliation with ALU's Ventures Lab / Student Ventures Programme.
  /// Reviewed by an admin before the startup is marked verified.
  final bool venturesLabAffiliated;

  final String createdBy; // uid of the founding startup admin
  final DateTime createdAt;

  const Startup({
    required this.id,
    required this.name,
    required this.description,
    required this.sector,
    this.logoUrl,
    this.verificationStatus = VerificationStatus.pending,
    this.venturesLabAffiliated = false,
    required this.createdBy,
    required this.createdAt,
  });

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  factory Startup.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Startup(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      sector: data['sector'] as String? ?? 'Other',
      logoUrl: data['logoUrl'] as String?,
      verificationStatus:
          VerificationStatus.fromString(data['verificationStatus'] as String?),
      venturesLabAffiliated: data['venturesLabAffiliated'] as bool? ?? false,
      createdBy: data['createdBy'] as String? ?? '',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'sector': sector,
        'logoUrl': logoUrl,
        'verificationStatus': verificationStatus.asString,
        'venturesLabAffiliated': venturesLabAffiliated,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  Startup copyWith({
    String? name,
    String? description,
    String? sector,
    String? logoUrl,
    VerificationStatus? verificationStatus,
    bool? venturesLabAffiliated,
  }) {
    return Startup(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      sector: sector ?? this.sector,
      logoUrl: logoUrl ?? this.logoUrl,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      venturesLabAffiliated:
          venturesLabAffiliated ?? this.venturesLabAffiliated,
      createdBy: createdBy,
      createdAt: createdAt,
    );
  }
}
