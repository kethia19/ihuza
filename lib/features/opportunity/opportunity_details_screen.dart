import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/app_notification.dart';
import '../../models/application.dart';
import '../../models/opportunity.dart';
import '../../providers/application_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/opportunity_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/opportunity_card.dart';

/// Full detail of one opportunity + the apply action. Streamed live so if the
/// startup edits or closes the role, this screen updates while it's open.
class OpportunityDetailsScreen extends ConsumerWidget {
  const OpportunityDetailsScreen({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppAsync = ref.watch(opportunityByIdProvider(opportunityId));
    final user = ref.watch(currentUserProvider).asData?.value;
    final isSaved = user?.isSaved(opportunityId) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Opportunity Details'),
        actions: [
          // Students can bookmark; the icon reflects live saved state.
          if (user != null && user.isStudent)
            IconButton(
              tooltip: isSaved ? 'Remove bookmark' : 'Save',
              icon: Icon(isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded),
              onPressed: () => ref.read(userRepositoryProvider).toggleSaved(
                    uid: user.uid,
                    opportunityId: opportunityId,
                    currentlySaved: isSaved,
                  ),
            ),
        ],
      ),
      body: AsyncValueView<Opportunity?>(
        value: oppAsync,
        data: (opp) {
          if (opp == null) {
            return const EmptyState(
              icon: Icons.link_off_rounded,
              title: 'Opportunity not found',
              subtitle: 'It may have been removed by the startup.',
            );
          }
          return _Details(opportunity: opp);
        },
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.opportunity});
  final Opportunity opportunity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = opportunity;
    final hasApplied =
        ref.watch(hasAppliedProvider(o.id)).asData?.value ?? false;
    final user = ref.watch(currentUserProvider).asData?.value;
    final isStudent = user?.isStudent ?? false;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Row(
                children: [
                  StartupAvatar(name: o.startupName, size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.title,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(o.startupName,
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                            if (o.startupVerified) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.verified_rounded,
                                  size: 15, color: AppColors.primary),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final s in o.skillsRequired) _Tag(s)],
              ),
              const SizedBox(height: 20),
              _InfoRow(Icons.schedule_rounded, o.commitment),
              _InfoRow(Icons.location_on_outlined, o.location),
              _InfoRow(Icons.calendar_today_outlined,
                  'Posted ${timeAgo(o.postedAt)}'),
              const SizedBox(height: 20),
              const _Heading('About'),
              const SizedBox(height: 8),
              Text(o.description,
                  style: const TextStyle(
                      color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 20),
              const _Heading('Skills required'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final s in o.skillsRequired) _Tag(s)],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        // Apply bar pinned to the bottom.
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: _buildApplyButton(context, ref, o, isStudent, hasApplied),
          ),
        ),
      ],
    );
  }

  Widget _buildApplyButton(BuildContext context, WidgetRef ref, Opportunity o,
      bool isStudent, bool hasApplied) {
    if (!isStudent) {
      // Startups don't apply — nothing to show.
      return const SizedBox.shrink();
    }
    if (!o.isOpen) {
      return const ElevatedButton(
        onPressed: null,
        child: Text('This role is closed'),
      );
    }
    if (hasApplied) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Applied'),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.statusShortlistBg,
          disabledForegroundColor: AppColors.statusShortlistFg,
        ),
      );
    }
    return ElevatedButton(
      onPressed: () => _openApplySheet(context, ref, o),
      child: const Text('Apply Now'),
    );
  }

  Future<void> _openApplySheet(
      BuildContext context, WidgetRef ref, Opportunity o) async {
    final messageController = TextEditingController();
    // Capture the messenger from the stable screen context up-front, so we
    // never look up an inherited widget through `ref.context` across an async
    // gap (that is what triggers the '_dependents.isEmpty' assertion).
    final messenger = ScaffoldMessenger.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Apply to ${o.title}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('at ${o.startupName}',
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add a short note (optional)…',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final text = messageController.text.trim();
                  // Close the sheet immediately, then submit in the background
                  // using the pre-captured messenger for feedback.
                  Navigator.of(sheetContext).pop();
                  _submitApplication(ref, o, text, messenger);
                },
                child: const Text('Submit application'),
              ),
            ],
          ),
        );
      },
    );
    messageController.dispose();
  }

  Future<void> _submitApplication(
    WidgetRef ref,
    Opportunity o,
    String message,
    ScaffoldMessengerState messenger,
  ) async {
    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null) return;

    final application = Application(
      id: '', // repository builds a deterministic id
      opportunityId: o.id,
      opportunityTitle: o.title,
      startupId: o.startupId,
      startupName: o.startupName,
      studentId: user.uid,
      studentName: user.fullName,
      studentPhotoUrl: user.photoUrl,
      message: message.isEmpty ? null : message,
      appliedAt: DateTime.now(),
    );

    try {
      await ref.read(applicationRepositoryProvider).apply(application);

      // Notify the startup's founder that a new application came in.
      final startup =
          await ref.read(startupRepositoryProvider).getStartup(o.startupId);
      if (startup != null) {
        await ref.read(notificationRepositoryProvider).send(
              startup.createdBy,
              AppNotification(
                id: '',
                title: 'New applicant',
                body: '${user.fullName} applied to "${o.title}".',
                type: NotificationType.applicationUpdate,
                relatedId: o.id,
                createdAt: DateTime.now(),
              ),
            );
      }

      messenger.showSnackBar(
        const SnackBar(content: Text('Application submitted 🎉')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not apply: $e')),
      );
    }
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary));
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary)),
    );
  }
}
