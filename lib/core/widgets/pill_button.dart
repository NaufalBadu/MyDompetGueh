import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Tombol kecil berbentuk pil. [filled] ungu penuh, selain itu ungu muda.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        // Tema membuat tombol selebar layar, di sini tidak perlu.
        minimumSize: const Size(72, 40),
        shape: const StadiumBorder(),
        backgroundColor: filled ? null : AppColors.soft,
        foregroundColor: filled ? null : AppColors.primary,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
