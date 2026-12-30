import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Tampilan saat belum ada data.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.emoji,
    this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// Kalau diisi, tampil menggantikan [icon].
  final String? emoji;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color ?? AppColors.soft,
                borderRadius: BorderRadius.circular(40),
              ),
              child: emoji == null
                  ? Icon(icon, size: 56, color: AppColors.primary)
                  : Text(
                      emoji!,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 56),
                    ),
            ),
            const SizedBox(height: 16),
            Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
