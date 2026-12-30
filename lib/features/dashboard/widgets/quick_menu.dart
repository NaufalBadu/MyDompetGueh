import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Satu tombol menu cepat: kotak berwarna dengan emoji dan nama di bawahnya.
class QuickMenuButton extends StatefulWidget {
  const QuickMenuButton({
    super.key,
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  State<QuickMenuButton> createState() => _QuickMenuButtonState();
}

class _QuickMenuButtonState extends State<QuickMenuButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: widget.onTap,
      onHighlightChanged: (value) => setState(() => _pressed = value),
      // Mengecil selama ditekan.
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 100),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.emoji,
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontSize: 26, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
