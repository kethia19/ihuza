import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_data.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/auth_providers.dart';
import '../../providers/repository_providers.dart';

/// Collects a student's profile so skill-matching and recommendations work.
/// Completing it flips `onboarded` to true, which the auth gate uses to send
/// the student into the main app.
class StudentOnboardingScreen extends ConsumerStatefulWidget {
  const StudentOnboardingScreen({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<StudentOnboardingScreen> createState() =>
      _StudentOnboardingScreenState();
}

class _StudentOnboardingScreenState
    extends ConsumerState<StudentOnboardingScreen> {
  final _location = TextEditingController();
  final _bio = TextEditingController();
  final Set<String> _skills = {};
  bool _saving = false;

  @override
  void dispose() {
    _location.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick at least one skill to continue.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(userRepositoryProvider).updateUser(widget.user.uid, {
        'skills': _skills.toList(),
        'location': _location.text.trim(),
        'bio': _bio.text.trim(),
        'onboarded': true,
      });
      // No manual navigation: the currentUser stream emits the updated doc and
      // the auth gate swaps to the home shell automatically.
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set up your profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to start',
          onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hi ${widget.user.fullName.split(' ').first} 👋',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                'Tell startups what you bring. This powers your recommendations.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              const Text('Your skills',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final skill in kSkillSuggestions)
                    _SkillChip(
                      label: skill,
                      selected: _skills.contains(skill),
                      onTap: () => setState(() {
                        _skills.contains(skill)
                            ? _skills.remove(skill)
                            : _skills.add(skill);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Location',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              TextField(
                controller: _location,
                decoration: const InputDecoration(hintText: 'e.g. Kigali, Rwanda'),
              ),
              const SizedBox(height: 20),
              const Text('Short bio',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              TextField(
                controller: _bio,
                maxLines: 3,
                decoration: const InputDecoration(
                    hintText: 'A sentence about what you want to work on.'),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _saving ? null : _finish,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Finish setup'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
