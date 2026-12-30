import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Kolom isian dengan validasi, dipakai di semua formulir.
class CustomInput extends StatelessWidget {
  const CustomInput({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.prefixText,
    this.maxLines = 1,
    this.readOnly = false,
    this.obscureText = false,
    this.onTap,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final int maxLines;
  final bool readOnly;
  final bool obscureText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      readOnly: readOnly,
      obscureText: obscureText,
      onTap: onTap,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(labelText: label, prefixText: prefixText),
    );
  }
}
