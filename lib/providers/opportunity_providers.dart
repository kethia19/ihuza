import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/opportunity.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

/// Live feed of all open opportunities (real-time from Firestore).
final openOpportunitiesProvider = StreamProvider<List<Opportunity>>((ref) {
  return ref.watch(opportunityRepositoryProvider).watchOpenOpportunities();
});

/// Current text typed in the discovery search box.
/// (Riverpod 3 replaces the old StateProvider with a small Notifier.)
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String query) => state = query;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

/// Selected browse category, or null for "All".
class CategoryFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? category) => state = category;
}

final categoryFilterProvider =
    NotifierProvider<CategoryFilterNotifier, String?>(
        CategoryFilterNotifier.new);

/// The list actually rendered on the discovery screen: the live feed passed
/// through the search + category filters. Because it *watches* the query and
/// filter providers, the UI re-filters instantly on every keystroke or tap —
/// with zero extra Firestore reads (filtering happens client-side over the
/// already-streamed list).
final filteredOpportunitiesProvider = Provider<List<Opportunity>>((ref) {
  final all = ref.watch(openOpportunitiesProvider).asData?.value ?? const [];
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final category = ref.watch(categoryFilterProvider);

  return all.where((o) {
    final matchesCategory = category == null || o.category == category;
    final matchesQuery = query.isEmpty ||
        o.title.toLowerCase().contains(query) ||
        o.startupName.toLowerCase().contains(query) ||
        o.skillsRequired.any((s) => s.toLowerCase().contains(query));
    return matchesCategory && matchesQuery;
  }).toList();
});

/// Skill-matched recommendations for the signed-in student: open opportunities
/// ranked by how many required skills overlap with the student's profile.
/// Falls back to newest-first when the student has no skills yet.
final recommendedOpportunitiesProvider = Provider<List<Opportunity>>((ref) {
  final all = ref.watch(openOpportunitiesProvider).asData?.value ?? const [];
  final user = ref.watch(currentUserProvider).asData?.value;
  final skills = (user?.skills ?? const [])
      .map((s) => s.toLowerCase())
      .toSet();

  if (skills.isEmpty) return all;

  int overlap(Opportunity o) => o.skillsRequired
      .where((s) => skills.contains(s.toLowerCase()))
      .length;

  final ranked = [...all]..sort((a, b) => overlap(b).compareTo(overlap(a)));
  // Only surface ones with at least one matching skill as "recommended".
  final matched = ranked.where((o) => overlap(o) > 0).toList();
  return matched.isNotEmpty ? matched : all;
});

/// A single opportunity, streamed live (details screen).
final opportunityByIdProvider =
    StreamProvider.family<Opportunity?, String>((ref, id) {
  return ref.watch(opportunityRepositoryProvider).watchOpportunity(id);
});

/// All opportunities owned by a startup (admin manage screen), including closed.
final startupOpportunitiesProvider =
    StreamProvider.family<List<Opportunity>, String>((ref, startupId) {
  return ref.watch(opportunityRepositoryProvider).watchByStartup(startupId);
});
