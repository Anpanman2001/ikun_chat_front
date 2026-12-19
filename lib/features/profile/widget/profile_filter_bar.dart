import 'package:flutter/material.dart';

import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_spacing.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_search_bar.dart';

class ProfileFilterBar extends StatelessWidget {
  const ProfileFilterBar({
    super.key,
    required this.hintText,
    required this.controller,
    required this.filters,
    required this.selectedValue,
    required this.onQueryChanged,
    required this.onFilterChanged,
  });

  final String hintText;
  final TextEditingController controller;
  final List<({String label, String value})> filters;
  final String selectedValue;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final selectedColor = context.appColor(AppColorSet.fillPrimary);
    final selectedText = context.appColor(AppColorSet.textOnPrimary);
    final unselectedColor = context.appColor(AppColorSet.fillNeutral);
    final unselectedText = context.appColor(AppColorSet.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          hintText: hintText,
          controller: controller,
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final selected = filter.value == selectedValue;
              return ChoiceChip(
                label: Text(filter.label),
                selected: selected,
                onSelected: (_) => onFilterChanged(filter.value),
                backgroundColor: unselectedColor,
                selectedColor: selectedColor,
                side: BorderSide.none,
                labelStyle: TextStyle(color: selected ? selectedText : unselectedText),
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            },
          ),
        ),
      ],
    );
  }
}
