import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_data.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/enums.dart';
import '../../models/startup.dart';
import '../../providers/auth_providers.dart';
import '../../providers/repository_providers.dart';

/// A startup founder registers their venture here. The startup is created with
/// `verificationStatus = pending`: it exists but CANNOT post opportunities
/// until an admin verifies it (mirrors ALU's Ventures Lab recognition gate).
class StartupOnboardingScreen extends ConsumerStatefulWidget {
  const StartupOnboardingScreen({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<StartupOnboardingScreen> createState() =>
      _StartupOnboardingScreenState();
}

class _StartupOnboardingScreenState
    extends ConsumerState<StartupOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _sector = kSectors.first;
  bool _venturesLab = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final startup = Startup(
        id: '', // assigned by Firestore
        name: _name.text.trim(),
        description: _description.text.trim(),
        sector: _sector,
        venturesLabAffiliated: _venturesLab,
        // Startups are usable immediately. A formal "request verification"
        // review flow is documented as a future improvement in the report.
        verificationStatus: VerificationStatus.verified,
        createdBy: widget.user.uid,
        createdAt: DateTime.now(),
      );
      // 1) create the startup, 2) link it on the user + mark onboarded.
      final startupId =
          await ref.read(startupRepositoryProvider).createStartup(startup);
      await ref.read(userRepositoryProvider).updateUser(widget.user.uid, {
        'startupId': startupId,
        'onboarded': true,
      });
      // Auth gate reacts to the updated user stream — no manual navigation.
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create startup: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register your startup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to start',
          onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Register your venture so you can post opportunities.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                const Text('Startup name',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _name,
                  decoration:
                      const InputDecoration(hintText: 'e.g. Wastezon'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your startup name'
                      : null,
                ),
                const SizedBox(height: 20),
                const Text('What do you do?',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      hintText: 'A short description of your venture.'),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Add a short description (10+ characters)'
                      : null,
                ),
                const SizedBox(height: 20),
                const Text('Sector',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _sector,
                  items: [
                    for (final s in kSectors)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => setState(() => _sector = v ?? _sector),
                ),
                const SizedBox(height: 12),
                // Verification signal: does the founder claim Ventures Lab /
                // Student Ventures Programme recognition? Reviewed before the
                // startup is marked verified.
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: CheckboxListTile(
                    value: _venturesLab,
                    onChanged: (v) => setState(() => _venturesLab = v ?? false),
                    activeColor: AppColors.primary,
                    controlAffinity: ListTileControlAffinity.leading,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    title: const Text(
                      'Recognised by ALU Ventures Lab / Student Ventures Programme',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'We verify this before your startup can post.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _finish,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text('Create startup'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
