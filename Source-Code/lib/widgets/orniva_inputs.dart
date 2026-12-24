import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_icons.dart';
import '../core/theme/orniva_shadows.dart';
import '../core/theme/orniva_spacing.dart';
import 'orniva_animations.dart';

/// Refined luxury text input with cream surface, gold focus ring, and optional
/// uppercase label above the field.
class OrnivaTextField extends StatelessWidget {
  const OrnivaTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.validator,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null && label!.isNotEmpty) ...<Widget>[
          Text(
            label!.toUpperCase(),
            style: context.textTheme.labelSmall?.copyWith(
              color: ext.goldText,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          validator: validator,
          maxLines: maxLines,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colorScheme.onSurface,
          ),
          cursorColor: ext.goldAccent,
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: OrnivaIconSize.sm + 1)
                : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Soft pill-shaped search field tailored for browsing collections.
class OrnivaSearchBar extends StatelessWidget {
  const OrnivaSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search bridal sets, kundan, bangles…',
    this.onChanged,
    this.onFilterTap,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Container(
      decoration: BoxDecoration(
        color: ext.cardSurface,
        borderRadius: OrnivaRadius.button,
        border: Border.all(
          color: ext.hairlineBorder,
          width: OrnivaBorder.hairline,
        ),
        boxShadow: OrnivaShadows.subtle(context),
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: OrnivaSpacing.lg),
          Icon(OrnivaIcons.search, size: 20, color: ext.goldText),
          const SizedBox(width: OrnivaSpacing.sm + 2),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurface,
              ),
              cursorColor: ext.goldAccent,
              decoration: InputDecoration(
                filled: false,
                hintText: hintText,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (onFilterTap != null)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.sm),
              child: OrnivaScaleTap(
                onTap: onFilterTap,
                pressedScale: 0.92,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ext.goldTint,
                  ),
                  child: Icon(
                    OrnivaIcons.filter,
                    size: 18,
                    color: ext.goldText,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: OrnivaSpacing.md),
        ],
      ),
    );
  }
}

/// Horizontally scrollable luxury filter chips with smooth gold selection.
class OrnivaChipGroup extends StatelessWidget {
  const OrnivaChipGroup({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List<Widget>.generate(items.length, (index) {
          final isSelected = index == selectedIndex;
          return Padding(
            padding: EdgeInsets.only(
              right: index == items.length - 1 ? 0 : OrnivaSpacing.sm,
            ),
            child: OrnivaScaleTap(
              onTap: () => onSelected(index),
              pressedScale: 0.95,
              child: AnimatedContainer(
                duration: OrnivaMotion.quick,
                curve: OrnivaMotion.smooth,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (context.isDarkMode
                          ? OrnivaColors.darkChampagne
                          : OrnivaColors.richBrown)
                      : ext.cardSurface,
                  borderRadius: OrnivaRadius.chip,
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : ext.hairlineBorder,
                    width: OrnivaBorder.hairline,
                  ),
                ),
                child: Text(
                  items[index],
                  style: context.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? (context.isDarkMode
                            ? OrnivaColors.espresso
                            : OrnivaColors.pureIvory)
                        : ext.secondaryText,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
