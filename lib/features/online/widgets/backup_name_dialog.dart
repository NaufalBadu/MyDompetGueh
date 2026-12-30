import 'package:flutter/material.dart';

import '../../../core/widgets/custom_input.dart';

/// Nama cadangan. Hasilnya null kalau dibatalkan.
class BackupNameDialog extends StatefulWidget {
  const BackupNameDialog({
    super.key,
    required this.title,
    required this.initial,
  });

  final String title;
  final String initial;

  @override
  State<BackupNameDialog> createState() => _BackupNameDialogState();
}

class _BackupNameDialogState extends State<BackupNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  static String? _validate(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama cadangan wajib diisi';
    if (name.length > 100) return 'Nama cadangan maksimal 100 huruf';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: CustomInput(
          label: 'Nama cadangan',
          controller: _name,
          validator: _validate,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
