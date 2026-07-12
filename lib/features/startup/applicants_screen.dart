import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_notification.dart';
import '../../models/application.dart';
import '../../models/enums.dart';
import '../../providers/application_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/status_badge.dart';
import '../messages/chat_launcher.dart';

/// The startup's applicant pipeline. Changing an applicant's status here writes
/// to Firestore and the student's "My Applications" screen updates instantly —
/// the two-sided real-time sync that's central to the demo.
class ApplicantsScreen extends ConsumerWidget {
  const ApplicantsScreen({super.key, required this.startupId});

  final String startupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appsAsync = ref.watch(startupApplicationsProvider(startupId));

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: SafeArea(
        child: AsyncValueView<List<Application>>(
          value: appsAsync,
          data: (apps) {
            if (apps.isEmpty) {
              return const EmptyState(
                icon: Icons.people_outline_rounded,
                title: 'No applicants yet',
                subtitle: 'When students apply to your roles, they show here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount: apps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _ApplicantTile(
                application: apps[i],
                onChangeStatus: (s) =>
                    _handleStatusChange(context, ref, apps[i], s),
                onMessage: () =>
                    openChatForApplication(context, ref, apps[i]),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Applies a status change. For the "interview" stage we first ask the
  /// startup to pick a date/time, then record it. Either way we send the
  /// student a notification so the two sides stay in sync.
  Future<void> _handleStatusChange(
    BuildContext context,
    WidgetRef ref,
    Application a,
    ApplicationStatus status,
  ) async {
    final appRepo = ref.read(applicationRepositoryProvider);
    final notifRepo = ref.read(notificationRepositoryProvider);

    if (status == ApplicationStatus.interview) {
      final now = DateTime.now();
      final date = await showDatePicker(
        context: context,
        firstDate: now,
        lastDate: now.add(const Duration(days: 90)),
        initialDate: now.add(const Duration(days: 2)),
      );
      if (date == null || !context.mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 0),
      );
      if (time == null) return;

      final slot = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
      await appRepo.scheduleInterview(a.id, slot);
      await notifRepo.send(
        a.studentId,
        AppNotification(
          id: '',
          title: 'Interview scheduled 🎉',
          body:
              '${a.startupName} scheduled an interview for "${a.opportunityTitle}" '
              'on ${DateFormat('EEE, MMM d • h:mm a').format(slot)}.',
          type: NotificationType.interview,
          relatedId: a.id,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      await appRepo.updateStatus(a.id, status);
      await notifRepo.send(
        a.studentId,
        AppNotification(
          id: '',
          title: 'Application update',
          body:
              'Your application for "${a.opportunityTitle}" at ${a.startupName} '
              'is now "${status.label}".',
          type: NotificationType.applicationUpdate,
          relatedId: a.id,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applicant updated · student notified')),
      );
    }
  }
}

class _ApplicantTile extends StatelessWidget {
  const _ApplicantTile({
    required this.application,
    required this.onChangeStatus,
    required this.onMessage,
  });

  final Application application;
  final ValueChanged<ApplicationStatus> onChangeStatus;
  final VoidCallback onMessage;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StartupAvatar(name: a.studentName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.studentName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('for ${a.opportunityTitle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              ApplicationStatusBadge(a.status),
            ],
          ),
          if (a.message != null && a.message!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('“${a.message}”',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                      fontSize: 13)),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              // Reach out to the applicant directly.
              _MessageButton(onTap: onMessage),
              const Spacer(),
              // Move the applicant to any pipeline stage.
              PopupMenuButton<ApplicationStatus>(
                onSelected: onChangeStatus,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                itemBuilder: (_) => [
                  for (final s in ApplicationStatus.values)
                    PopupMenuItem(value: s, child: Text('Mark ${s.label}')),
                ],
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
                      Text('Update status',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                      Icon(Icons.arrow_drop_down_rounded,
                          color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small "Message" pill reused on applicant tiles.
class _MessageButton extends StatelessWidget {
  const _MessageButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 15, color: AppColors.textPrimary),
            SizedBox(width: 6),
            Text('Message',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
