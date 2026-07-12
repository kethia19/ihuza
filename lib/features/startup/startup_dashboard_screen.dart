import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../models/startup.dart';
import '../../providers/opportunity_providers.dart';
import '../../providers/repository_providers.dart';
import '../../providers/startup_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/status_badge.dart';
import 'post_opportunity_screen.dart';

/// The startup admin's home: manage posted roles. Posting is gated on
/// verification — an unverified startup sees a banner and a disabled button,
/// enforcing the "only recognised ALU ventures can post" rule.
class StartupDashboardScreen extends ConsumerWidget {
  const StartupDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startup = ref.watch(myStartupProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: const Text('My Startup')),
      floatingActionButton: (startup != null && startup.isVerified)
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) =>
                        PostOpportunityScreen(startup: startup)),
              ),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Post', style: TextStyle(color: Colors.white)),
            )
          : null,
      body: SafeArea(
        child: startup == null
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : _Body(startup: startup),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.startup});
  final Startup startup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppsAsync = ref.watch(startupOpportunitiesProvider(startup.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(startup.name,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
            ),
            VerificationBadge(startup.verificationStatus),
          ],
        ),
        const SizedBox(height: 16),
        if (!startup.isVerified) _VerificationBanner(status: startup.verificationStatus),
        const SizedBox(height: 8),
        const Text('Your opportunities',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        AsyncValueView<List<Opportunity>>(
          value: oppsAsync,
          data: (opps) {
            if (opps.isEmpty) {
              return const EmptyState(
                icon: Icons.post_add_rounded,
                title: 'No posts yet',
                subtitle: 'Once verified, tap Post to publish your first role.',
              );
            }
            return Column(
              children: [
                for (final o in opps) ...[
                  _OppManageCard(
                    opportunity: o,
                    onToggle: () => _toggleStatus(ref, o),
                    onEdit: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostOpportunityScreen(
                            startup: startup, existing: o),
                      ),
                    ),
                    onDelete: () => _confirmDelete(context, ref, o),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  void _toggleStatus(WidgetRef ref, Opportunity o) {
    final next =
        o.isOpen ? OpportunityStatus.closed : OpportunityStatus.open;
    ref
        .read(opportunityRepositoryProvider)
        .updateOpportunity(o.id, {'status': next.asString});
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Opportunity o) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete opportunity?'),
        content: Text('“${o.title}” will be permanently removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(opportunityRepositoryProvider).deleteOpportunity(o.id);
    }
  }
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.status});
  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final pending = status == VerificationStatus.pending;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pending ? AppColors.statusReviewBg : AppColors.statusClosedBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(pending ? Icons.hourglass_top_rounded : Icons.block_rounded,
              color: pending
                  ? AppColors.statusReviewFg
                  : AppColors.statusClosedFg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              pending
                  ? 'Your startup is awaiting verification. You can post roles once an admin confirms your ALU Ventures Lab recognition.'
                  : 'This startup was not recognised. Contact the ALU Ventures Lab team.',
              style: TextStyle(
                fontSize: 12.5,
                color: pending
                    ? AppColors.statusReviewFg
                    : AppColors.statusClosedFg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OppManageCard extends StatelessWidget {
  const _OppManageCard({
    required this.opportunity,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Opportunity opportunity;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(o.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: o.isOpen
                      ? AppColors.statusShortlistBg
                      : AppColors.statusClosedBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(o.isOpen ? 'Open' : 'Closed',
                    style: TextStyle(
                      color: o.isOpen
                          ? AppColors.statusShortlistFg
                          : AppColors.statusClosedFg,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${o.category}  •  Posted ${timeAgo(o.postedAt)}',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: [
              _Action(
                icon: o.isOpen
                    ? Icons.pause_circle_outline_rounded
                    : Icons.play_circle_outline_rounded,
                label: o.isOpen ? 'Close' : 'Reopen',
                onTap: onToggle,
              ),
              _Action(icon: Icons.edit_outlined, label: 'Edit', onTap: onEdit),
              _Action(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                color: Colors.red,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: c),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: c, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
