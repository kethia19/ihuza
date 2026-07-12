import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

/// A platform user. Mirrors a document in `users/{uid}`.
///
/// Immutable (all fields `final`) so widgets can rely on identity comparisons
/// and we never mutate shared state — a core Riverpod-friendly pattern.
class AppUser {
  final String uid;
  final String email;
  final String fullName;
  final UserRole role;
  final String? photoUrl;
  final String? location;
  final String? bio;

  /// Skills a student offers (Design, Flutter, Research…). Powers skill-matching.
  final List<String> skills;

  /// For startup admins: the id of the startup they manage. Null for students.
  final String? startupId;

  /// Opportunity ids the student has bookmarked ("Saved"). Stored as an array
  /// on the user doc — cheap for the small number a student saves.
  final List<String> savedOpportunities;

  /// True once the user has completed onboarding (profile/startup setup).
  final bool onboarded;

  /// ALU Ventures Lab reviewer. Admins can verify/reject pending startups.
  /// Set on trusted staff accounts (in the demo, flipped in the console once).
  final bool isAdmin;

  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.role,
    this.photoUrl,
    this.location,
    this.bio,
    this.skills = const [],
    this.startupId,
    this.savedOpportunities = const [],
    this.onboarded = false,
    this.isAdmin = false,
    required this.createdAt,
  });

  bool isSaved(String opportunityId) =>
      savedOpportunities.contains(opportunityId);

  bool get isStartupAdmin => role == UserRole.startupAdmin;
  bool get isStudent => role == UserRole.student;

  /// Builds an [AppUser] from a Firestore document snapshot.
  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      role: UserRole.fromString(data['role'] as String?),
      photoUrl: data['photoUrl'] as String?,
      location: data['location'] as String?,
      bio: data['bio'] as String?,
      skills: List<String>.from(data['skills'] as List? ?? const []),
      startupId: data['startupId'] as String?,
      savedOpportunities:
          List<String>.from(data['savedOpportunities'] as List? ?? const []),
      onboarded: data['onboarded'] as bool? ?? false,
      isAdmin: data['isAdmin'] as bool? ?? false,
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Serializes to a Firestore-writable map.
  Map<String, dynamic> toMap() => {
        'email': email,
        'fullName': fullName,
        'role': role.asString,
        'photoUrl': photoUrl,
        'location': location,
        'bio': bio,
        'skills': skills,
        'startupId': startupId,
        'savedOpportunities': savedOpportunities,
        'onboarded': onboarded,
        'isAdmin': isAdmin,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  /// Returns a copy with selected fields replaced — used when editing a
  /// profile without rebuilding the whole object by hand.
  AppUser copyWith({
    String? fullName,
    String? photoUrl,
    String? location,
    String? bio,
    List<String>? skills,
    String? startupId,
    List<String>? savedOpportunities,
    bool? onboarded,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      fullName: fullName ?? this.fullName,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      startupId: startupId ?? this.startupId,
      savedOpportunities: savedOpportunities ?? this.savedOpportunities,
      onboarded: onboarded ?? this.onboarded,
      createdAt: createdAt,
    );
  }
}
