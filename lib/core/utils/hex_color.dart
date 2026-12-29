import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// "#62D99B" menjadi Color. Abu-abu kalau kosong atau salah tulis.
Color hexColor(String? hex) {
  final value = int.tryParse(hex?.replaceFirst('#', '') ?? '', radix: 16);
  return value == null ? AppColors.textSecondary : Color(0xFF000000 | value);
}
