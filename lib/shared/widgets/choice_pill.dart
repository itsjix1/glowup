import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';

/// Pill-shaped choice: white with dark text when selected, transparent with
/// muted text otherwise.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  /// Fills the width it is given, with the label centered and scaled down
  /// only if it would not fit otherwise.
  final bool expand;
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      style: TextStyle(
        color: selected ? AppColors.onPastel : AppColors.muted,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
    return ChoiceChip(
      label: expand
          ? SizedBox(
              width: double.infinity,
              child: FittedBox(fit: BoxFit.scaleDown, child: text),
            )
          : text,
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
