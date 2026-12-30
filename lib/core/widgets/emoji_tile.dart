import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Kotak membulat berisi emoji atau huruf.
class EmojiTile extends StatelessWidget {
  const EmojiTile(this.emoji, {super.key, this.color, this.size = 44});

  final String emoji;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color ?? AppColors.soft,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      // Ukuran tetap supaya tidak keluar kotak saat huruf sistem besar.
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * 0.46),
      ),
    );
  }
}
