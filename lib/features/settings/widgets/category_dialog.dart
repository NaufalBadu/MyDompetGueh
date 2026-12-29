import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/hex_color.dart';
import '../../../core/widgets/custom_input.dart';

/// Isian kategori. Hasilnya null kalau dibatalkan.
class CategoryDialog extends StatefulWidget {
  const CategoryDialog({
    super.key,
    required this.title,
    required this.takenNames,
    this.initialName = '',
    this.initialColor,
  });

  static const colors = [
    '#62D99B',
    '#5BC0EB',
    '#E5B95C',
    '#9B8CFF',
    '#4ECDC4',
    '#F28FB0',
    '#E56B6F',
    '#A6B5AA',
  ];

  static const maxNameLength = 24;

  final String title;

  /// Nama kategori lain yang sejenis, huruf kecil semua.
  final Set<String> takenNames;
  final String initialName;
  final String? initialColor;

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  late String _color = widget.initialColor ?? CategoryDialog.colors.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama wajib diisi';
    if (name.length > CategoryDialog.maxNameLength) {
      return 'Nama maksimal ${CategoryDialog.maxNameLength} huruf';
    }
    if (widget.takenNames.contains(name.toLowerCase())) {
      return 'Nama sudah dipakai';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((name: _name.text.trim(), color: _color));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomInput(
              label: 'Nama kategori',
              controller: _name,
              validator: _validate,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final color in CategoryDialog.colors)
                  InkWell(
                    onTap: () => setState(() => _color = color),
                    customBorder: const CircleBorder(),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: hexColor(color),
                      child: color == _color
                          ? const Icon(
                              Icons.check,
                              color: AppColors.background,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ],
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
