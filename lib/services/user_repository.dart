import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Reads/writes `users/{uid}` documents.
class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Live stream of a single user document. Returns null while the doc does
  /// not yet exist (e.g. right after signup, before the profile is written).
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map(
          (doc) => doc.exists ? AppUser.fromDoc(doc) : null,
        );
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    return doc.exists ? AppUser.fromDoc(doc) : null;
  }

  /// Creates the user profile document. Called once, straight after signup.
  Future<void> createUser(AppUser user) {
    return _users.doc(user.uid).set(user.toMap());
  }

  /// Patches selected fields on the user document (merge = don't overwrite the
  /// whole doc). Used by profile editing and onboarding completion.
  Future<void> updateUser(String uid, Map<String, dynamic> data) {
    return _users.doc(uid).set(data, SetOptions(merge: true));
  }

  /// Adds/removes an opportunity id from the student's saved list. Uses
  /// atomic array operations so concurrent taps can't corrupt the array.
  Future<void> toggleSaved({
    required String uid,
    required String opportunityId,
    required bool currentlySaved,
  }) {
    return _users.doc(uid).update({
      'savedOpportunities': currentlySaved
          ? FieldValue.arrayRemove([opportunityId])
          : FieldValue.arrayUnion([opportunityId]),
    });
  }
}
