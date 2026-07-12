import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../providers/opportunity_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/opportunity_card.dart';
import '../opportunity/opportunity_details_screen.dart';

/// Shows the student's bookmarked opportunities. Derived entirely from state we
/// already stream — the saved ids on the user doc, intersected with the live
/// open-opportunities feed — so it stays in sync with no extra queries.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).asData?.value;
    final all = ref.watch(openOpportunitiesProvider).asData?.value ?? const [];
    final savedIds = user?.savedOpportunities ?? const [];
    final saved = all.where((o) => savedIds.contains(o.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved opportunities')),
      body: SafeArea(
        child: saved.isEmpty
            ? const EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: 'Nothing saved yet',
                subtitle: 'Tap the bookmark on an opportunity to save it here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: saved.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) => OpportunityListCard(
                  opportunity: saved[i],
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          OpportunityDetailsScreen(opportunityId: saved[i].id),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
