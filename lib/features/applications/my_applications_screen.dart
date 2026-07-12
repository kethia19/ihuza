import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/application.dart';
import '../../models/enums.dart';
import '../../providers/application_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/status_badge.dart';
import '../messages/chat_launcher.dart';

/// Shows the student's applications with a status filter. The list is a live
/// Firestore stream, so when a startup shortlists or accepts them, the badge
/// here changes in real time — a headline demo moment.
class MyApplicationsScreen extends ConsumerStatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  ConsumerState<MyApplicationsScreen> createState() =>
      _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends ConsumerState<MyApplicationsScreen> {
  // null = "All"; otherwise filter to a single status.
  ApplicationStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final appsAsync = ref.watch(myApplicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Applications')),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final s in ApplicationStatus.values)
                    _FilterChip(
                      label: s.label,
                      selected: _filter == s,
                      onTap: () => setState(() => _filter = s),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AsyncValueView<List<Application>>(
                value: appsAsync,
                data: (apps) {
                  final filtered = _filter == null
                      ? apps
                      : apps.where((a) => a.status == _filter).toList();

                  if (filtered.isEmpty) {
                    return const EmptyState(
                      icon: Icons.description_outlined,
                      title: 'No applications yet',
                      subtitle:
                          'Opportunities you apply to will appear here.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ApplicationTile(
                      application: filtered[i],
                      onWithdraw: () => _withdraw(filtered[i]),
                      onMessage: () =>
                          openChatForApplication(context, ref, filtered[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _withdraw(Application a) async {
    await ref.read(applicationRepositoryProvider).withdraw(a.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application withdrawn.')),
      );
    }
  }
}

class _ApplicationTile extends StatelessWidget {
  const _ApplicationTile({
    required this.application,
    required this.onWithdraw,
    required this.onMessage,
  });
  final Application application;
  final VoidCallback onWithdraw;
  final VoidCallback onMessage;

  /// Once a startup shows interest, the student can chat with them.
  bool get _canMessage =>
      application.status == ApplicationStatus.shortlisted ||
      application.status == ApplicationStatus.interview ||
      application.status == ApplicationStatus.accepted;

  @override
  Widget build(BuildContext context) {
    final a = application;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          StartupAvatar(name: a.startupName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.opportunityTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(a.startupName,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Applied ${timeAgo(a.appliedAt)}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    const Spacer(),
                    ApplicationStatusBadge(a.status),
                  ],
                ),
                // Show the scheduled interview slot to the student.
                if (a.status == ApplicationStatus.interview &&
                    a.interviewAt != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.statusAcceptedBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.event_available_rounded,
                            size: 14, color: AppColors.statusAcceptedFg),
                        const SizedBox(width: 6),
                        Text(
                          DateFormat('EEE, MMM d • h:mm a')
                              .format(a.interviewAt!),
                          style: const TextStyle(
                            color: AppColors.statusAcceptedFg,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_canMessage) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: onMessage,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded,
                                size: 15, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text('Message startup',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (a.status == ApplicationStatus.applied)
            IconButton(
              tooltip: 'Withdraw',
              icon: const Icon(Icons.close_rounded,
                  size: 18, color: AppColors.textSecondary),
              onPressed: onWithdraw,
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              )),
        ),
      ),
    );
  }
}
