import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_data.dart';
import '../../core/theme/app_colors.dart';
import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../models/startup.dart';
import '../../providers/repository_providers.dart';

/// Create or edit an opportunity. When [existing] is provided we edit it;
/// otherwise we create a new post. The startup's name + verified flag are
/// denormalised onto the opportunity so discovery cards render cheaply.
class PostOpportunityScreen extends ConsumerStatefulWidget {
  const PostOpportunityScreen({
    super.key,
    required this.startup,
    this.existing,
  });

  final Startup startup;
  final Opportunity? existing;

  @override
  ConsumerState<PostOpportunityScreen> createState() =>
      _PostOpportunityScreenState();
}

class _PostOpportunityScreenState
    extends ConsumerState<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late String _category;
  late String _commitment;
  late String _location;
  late Set<String> _skills;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _category = e?.category ?? kCategories.first.label;
    _commitment = e?.commitment ?? kCommitments.first;
    _location = e?.location ?? kLocations.first;
    _skills = {...?e?.skillsRequired};
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one required skill.')),
      );
      return;
    }
    setState(() => _saving = true);

    final repo = ref.read(opportunityRepositoryProvider);
    try {
      if (_isEdit) {
        final updated = widget.existing!.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category,
          skillsRequired: _skills.toList(),
          commitment: _commitment,
          location: _location,
        );
        await repo.updateOpportunity(updated.id, updated.toMap());
      } else {
        final opp = Opportunity(
          id: '',
          startupId: widget.startup.id,
          startupName: widget.startup.name,
          startupVerified: widget.startup.isVerified,
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category,
          skillsRequired: _skills.toList(),
          commitment: _commitment,
          location: _location,
          status: OpportunityStatus.open,
          postedAt: DateTime.now(),
        );
        await repo.createOpportunity(opp);
      }
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_isEdit ? 'Opportunity updated.' : 'Opportunity posted 🎉')),
        );
      }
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
          title: Text(_isEdit ? 'Edit opportunity' : 'Post opportunity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Label('Role title'),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                      hintText: 'e.g. Flutter Developer'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a title'
                      : null,
                ),
                const SizedBox(height: 16),
                const _Label('Description'),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      hintText: 'What will they work on?'),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Add a longer description'
                      : null,
                ),
                const SizedBox(height: 16),
                const _Label('Category'),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  items: [
                    for (final c in kCategories)
                      DropdownMenuItem(value: c.label, child: Text(c.label)),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
                const SizedBox(height: 16),
                const _Label('Commitment'),
                DropdownButtonFormField<String>(
                  initialValue: _commitment,
                  items: [
                    for (final c in kCommitments)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) =>
                      setState(() => _commitment = v ?? _commitment),
                ),
                const SizedBox(height: 16),
                const _Label('Location'),
                DropdownButtonFormField<String>(
                  initialValue: _location,
                  items: [
                    for (final l in kLocations)
                      DropdownMenuItem(value: l, child: Text(l)),
                  ],
                  onChanged: (v) => setState(() => _location = v ?? _location),
                ),
                const SizedBox(height: 16),
                const _Label('Required skills'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final skill in kSkillSuggestions)
                      GestureDetector(
                        onTap: () => setState(() {
                          _skills.contains(skill)
                              ? _skills.remove(skill)
                              : _skills.add(skill);
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: _skills.contains(skill)
                                ? AppColors.primary
                                : AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(skill,
                              style: TextStyle(
                                color: _skills.contains(skill)
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              )),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(_isEdit ? 'Save changes' : 'Post opportunity'),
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

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      );
}
