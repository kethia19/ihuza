import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_data.dart';
import '../../core/theme/app_colors.dart';
import '../../models/opportunity.dart';
import '../../providers/auth_providers.dart';
import '../../providers/notification_providers.dart';
import '../../providers/opportunity_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/opportunity_card.dart';
import '../notifications/notifications_screen.dart';
import '../opportunity/opportunity_details_screen.dart';
import '../saved/saved_screen.dart';

/// The student home: discover and search opportunities. Reads several providers
/// and rebuilds reactively — e.g. typing updates [searchQueryProvider], which
/// re-derives [filteredOpportunitiesProvider] with no Firestore round-trip.
class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).asData?.value;
    final query = ref.watch(searchQueryProvider);
    final category = ref.watch(categoryFilterProvider);
    final isFiltering = query.trim().isNotEmpty || category != null;

    final oppsAsync = ref.watch(openOpportunitiesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(openOpportunitiesProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              _Header(name: user?.fullName ?? 'there'),
              const SizedBox(height: 20),
              _SearchBar(
                query: query,
                onChanged: (v) =>
                    ref.read(searchQueryProvider.notifier).set(v),
              ),
              const SizedBox(height: 20),

              // While the very first load is happening, show a spinner.
              if (oppsAsync.isLoading && !oppsAsync.hasValue)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary)),
                )
              else if (isFiltering)
                _ResultsList(ref: ref)
              else
                _CuratedHome(ref: ref),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.name});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = name.split(' ').first;
    final unread = ref.watch(unreadCountProvider);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello, $first 👋',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              const Text('Find meaningful ways to contribute.',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Saved',
          icon: const Icon(Icons.bookmark_border_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SavedScreen()),
          ),
        ),
        // Bell with an unread badge that updates live via unreadCountProvider.
        Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_rounded,
                color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.query, required this.onChanged});
  final String query;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search opportunities…',
        prefixIcon: const Icon(Icons.search_rounded,
            color: AppColors.textSecondary),
      ),
    );
  }
}

/// The default home: recommended card, category chips and recent list.
class _CuratedHome extends StatelessWidget {
  const _CuratedHome({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final recommended = ref.watch(recommendedOpportunitiesProvider);
    final recent = ref.watch(openOpportunitiesProvider).asData?.value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recommended.isNotEmpty) ...[
          const _SectionHeader('Recommended for you'),
          const SizedBox(height: 12),
          RecommendedCard(
            opportunity: recommended.first,
            onTap: () => _openDetails(context, recommended.first),
          ),
          const SizedBox(height: 24),
        ],
        const _SectionHeader('Browse by category'),
        const SizedBox(height: 14),
        _CategoryRow(ref: ref),
        const SizedBox(height: 24),
        const _SectionHeader('Recent opportunities'),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.work_outline_rounded,
            title: 'No opportunities yet',
            subtitle: 'Check back soon — new roles are posted regularly.',
          )
        else
          for (final o in recent.take(10)) ...[
            OpportunityListCard(
              opportunity: o,
              onTap: () => _openDetails(context, o),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

/// Shown when a search or category filter is active.
class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(filteredOpportunitiesProvider);
    final category = ref.watch(categoryFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('${results.length} result${results.length == 1 ? '' : 's'}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            if (category != null)
              ActionChip(
                label: Text(category),
                avatar: const Icon(Icons.close_rounded, size: 16),
                onPressed: () =>
                    ref.read(categoryFilterProvider.notifier).set(null),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (results.isEmpty)
          const EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No matches',
            subtitle: 'Try a different keyword or category.',
          )
        else
          for (final o in results) ...[
            OpportunityListCard(
              opportunity: o,
              onTap: () => _openDetails(context, o),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final cat in kCategories)
          GestureDetector(
            onTap: () =>
                ref.read(categoryFilterProvider.notifier).set(cat.label),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(cat.icon, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Text(cat.label,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary));
  }
}

void _openDetails(BuildContext context, Opportunity o) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => OpportunityDetailsScreen(opportunityId: o.id),
    ),
  );
}
