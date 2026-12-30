import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Centang yang muncul sebentar di tengah layar, lalu hilang sendiri.
void showSuccess(OverlayState overlay, String message) {
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Success(message: message, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Success extends StatefulWidget {
  const _Success({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_Success> createState() => _SuccessState();
}

class _SuccessState extends State<_Success>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1),
    );

    // Tidak menghalangi sentuhan ke halaman di belakangnya.
    return IgnorePointer(
      child: FadeTransition(
        opacity: ReverseAnimation(fade),
        child: Center(
          child: ScaleTransition(
            scale: pop,
            child: Material(
              elevation: 8,
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 72,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
