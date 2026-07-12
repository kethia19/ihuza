import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/opportunity.dart';

/// Reads/writes `opportunities/{id}` documents.
class OpportunityRepository {
  OpportunityRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _opps =>
      _db.collection('opportunities');

  /// Live feed of all OPEN opportunities, newest first. This stream is what
  /// makes the discovery screen update in real time — a new post by any
  /// startup appears without a manual refresh.
  ///
  /// We use a single-field `where` and sort in Dart (rather than a Firestore
  /// `orderBy`) so no composite index is required — simpler to run, at the
  /// small cost of client-side sorting. At larger scale this would move to a
  /// server-side `orderBy` backed by a composite index.
  Stream<List<Opportunity>> watchOpenOpportunities() {
    return _opps
        .where('status', isEqualTo: 'open')
        .snapshots()
        .map((snap) => _sortedByPosted(snap.docs));
  }

  /// Opportunities belonging to one startup (the admin's "manage" screen),
  /// including closed ones.
  Stream<List<Opportunity>> watchByStartup(String startupId) {
    return _opps
        .where('startupId', isEqualTo: startupId)
        .snapshots()
        .map((snap) => _sortedByPosted(snap.docs));
  }

  List<Opportunity> _sortedByPosted(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final list = docs.map(Opportunity.fromDoc).toList();
    list.sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return list;
  }

  Stream<Opportunity?> watchOpportunity(String id) {
    return _opps.doc(id).snapshots().map(
          (doc) => doc.exists ? Opportunity.fromDoc(doc) : null,
        );
  }

  Future<String> createOpportunity(Opportunity opp) async {
    final ref = _opps.doc();
    await ref.set(opp.toMap());
    return ref.id;
  }

  Future<void> updateOpportunity(String id, Map<String, dynamic> data) {
    return _opps.doc(id).set(data, SetOptions(merge: true));
  }

  Future<void> deleteOpportunity(String id) => _opps.doc(id).delete();
}
