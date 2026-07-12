import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/startup.dart';

/// Reads/writes `startups/{startupId}` documents.
class StartupRepository {
  StartupRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _startups =>
      _db.collection('startups');

  /// Creates a startup and returns its generated id.
  Future<String> createStartup(Startup startup) async {
    final ref = _startups.doc(); // auto-id
    await ref.set(startup.toMap());
    return ref.id;
  }

  Stream<Startup?> watchStartup(String id) {
    return _startups.doc(id).snapshots().map(
          (doc) => doc.exists ? Startup.fromDoc(doc) : null,
        );
  }

  Future<Startup?> getStartup(String id) async {
    final doc = await _startups.doc(id).get();
    return doc.exists ? Startup.fromDoc(doc) : null;
  }

  Future<void> updateStartup(String id, Map<String, dynamic> data) {
    return _startups.doc(id).set(data, SetOptions(merge: true));
  }

  /// Deletes a startup AND all of its opportunities in one atomic batch, so no
  /// orphaned opportunities are left pointing at a startup that no longer
  /// exists. Applications to those roles are left as historical records.
  Future<void> deleteStartupCascade(String startupId) async {
    final opps = await _db
        .collection('opportunities')
        .where('startupId', isEqualTo: startupId)
        .get();

    final batch = _db.batch();
    for (final doc in opps.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_startups.doc(startupId));
    await batch.commit();
  }
}
