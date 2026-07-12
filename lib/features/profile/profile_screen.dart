import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../models/enums.dart';
import '../../providers/application_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/repository_providers.dart';
import '../../providers/startup_providers.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/status_badge.dart';
import '../startup/edit_startup_screen.dart';

/// Profile + account screen. Adapts to role: students see application stats and
/// skills; startup admins see their venture's verification status.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).asData?.value;
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: Column(
                children: [
                  StartupAvatar(name: user.fullName, size: 88),
                  const SizedBox(height: 12),
                  Text(user.fullName,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(user.location ?? user.email,
                      style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(user.role.label,
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (user.isStudent)
              _StudentBody(ref: ref)
            else
              _StartupBody(ref: ref),
            const SizedBox(height: 20),

            // Startup owners can edit or delete their venture.
            if (user.isStartupAdmin) ...[
              _MenuRow(
                icon: Icons.edit_outlined,
                label: 'Edit startup',
                onTap: () {
                  final startup = ref.read(myStartupProvider).asData?.value;
                  if (startup != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => EditStartupScreen(startup: startup)),
                    );
                  }
                },
              ),
              _MenuRow(
                icon: Icons.delete_outline_rounded,
                label: 'Delete startup',
                danger: true,
                onTap: () => _confirmDeleteStartup(context, ref),
              ),
            ],

            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
              label: const Text('Log out',
                  style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteStartup(
      BuildContext context, WidgetRef ref) async {
    final startup = ref.read(myStartupProvider).asData?.value;
    final user = ref.read(currentUserProvider).asData?.value;
    if (startup == null || user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete startup?'),
        content: Text(
            '“${startup.name}” and all of its opportunities will be permanently '
            'removed. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;

    // Remove the startup + its opportunities, then detach it from the user and
    // send them back to onboarding to register a new one if they wish.
    await ref
        .read(startupRepositoryProvider)
        .deleteStartupCascade(startup.id);
    await ref.read(userRepositoryProvider).updateUser(user.uid, {
      'startupId': null,
      'onboarded': false,
    });
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? Colors.red : AppColors.textPrimary;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 15)),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _StudentBody extends StatelessWidget {
  const _StudentBody({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final apps = ref.watch(myApplicationsProvider).asData?.value ?? const [];
    final user = ref.watch(currentUserProvider).asData?.value;
    final shortlisted = apps
        .where((a) =>
            a.status == ApplicationStatus.shortlisted ||
            a.status == ApplicationStatus.interview)
        .length;
    final accepted =
        apps.where((a) => a.status == ApplicationStatus.accepted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _StatCard(value: '${apps.length}', label: 'Applications'),
            const SizedBox(width: 12),
            _StatCard(value: '$shortlisted', label: 'Shortlisted'),
            const SizedBox(width: 12),
            _StatCard(value: '$accepted', label: 'Accepted'),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Skills & interests',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final skill in (user?.skills ?? const []))
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(skill,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            if ((user?.skills ?? const []).isEmpty)
              const Text('No skills added yet.',
                  style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}

class _StartupBody extends StatelessWidget {
  const _StartupBody({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final startup = ref.watch(myStartupProvider).asData?.value;
    if (startup == null) {
      return const Text('No startup linked to this account.',
          style: TextStyle(color: AppColors.textSecondary));
    }
    return Container(
      padding: const EdgeInsets.all(16),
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
              StartupAvatar(name: startup.name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(startup.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(startup.sector,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          VerificationBadge(startup.verificationStatus),
          const SizedBox(height: 12),
          Text(startup.description,
              style: const TextStyle(
                  color: AppColors.textSecondary, height: 1.4)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
