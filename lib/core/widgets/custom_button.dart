import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Tombol utama selebar layar, dengan status memuat dan varian bahaya.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDanger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      // Dinonaktifkan saat memuat supaya data tidak tersimpan dua kali.
      onPressed: isLoading ? null : onPressed,
      style: isDanger
          ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
          : null,
      child: isLoading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );
  }
}
