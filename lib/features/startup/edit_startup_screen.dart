import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_data.dart';
import '../../core/theme/app_colors.dart';
import '../../models/startup.dart';
import '../../providers/repository_providers.dart';

/// Edit an existing startup's profile. Verification status is intentionally NOT
/// editable here — only an admin can change it (enforced by security rules).
class EditStartupScreen extends ConsumerStatefulWidget {
  const EditStartupScreen({super.key, required this.startup});

  final Startup startup;

  @override
  ConsumerState<EditStartupScreen> createState() => _EditStartupScreenState();
}

class _EditStartupScreenState extends ConsumerState<EditStartupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late String _sector;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.startup.name);
    _description = TextEditingController(text: widget.startup.description);
    _sector = widget.startup.sector;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(startupRepositoryProvider).updateStartup(
        widget.startup.id,
        {
          'name': _name.text.trim(),
          'description': _description.text.trim(),
          'sector': _sector,
        },
      );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Startup updated.')),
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
      appBar: AppBar(title: const Text('Edit startup')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Label('Startup name'),
                TextFormField(
                  controller: _name,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your startup name'
                      : null,
                ),
                const SizedBox(height: 16),
                const _Label('Description'),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Add a short description'
                      : null,
                ),
                const SizedBox(height: 16),
                const _Label('Sector'),
                DropdownButtonFormField<String>(
                  initialValue: _sector,
                  items: [
                    for (final s in kSectors)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => setState(() => _sector = v ?? _sector),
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
                      : const Text('Save changes'),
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
