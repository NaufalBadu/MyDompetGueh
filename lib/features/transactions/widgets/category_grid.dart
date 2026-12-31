import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/category_emoji.dart';
import '../models/category_model.dart';

/// Pilihan kategori empat kolom, masing-masing dengan emoji.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<CategoryModel> categories;
  final int? selected;
  final ValueChanged<int?> onSelected;

  static const _columns = 4;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Dibulatkan ke bawah supaya kolom keempat tidak turun baris.
        final width =
            ((constraints.maxWidth - _gap * (_columns - 1)) / _columns)
                .floorToDouble();
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final category in categories)
              SizedBox(width: width, child: _item(category)),
          ],
        );
      },
    );
  }

  Widget _item(CategoryModel category) {
    final isSelected = category.id == selected;
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.soft : AppColors.surface,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => onSelected(category.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              children: [
                Text(
                  categoryEmoji(category.name),
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  categoryShortName(category.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
