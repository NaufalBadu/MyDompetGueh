import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Kartu ungu bergradasi untuk angka atau pesan utama. Teks di dalamnya putih.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient,
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: child,
      ),
    );
  }
}

/// Label kecil dan angka besar, dipakai di dalam [HeroCard].
class HeroAmount extends StatelessWidget {
  const HeroAmount({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 4),
        // Nominal panjang diperkecil, tidak dipotong.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
