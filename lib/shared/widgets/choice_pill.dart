import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';

/// Pill-shaped choice: white with dark text when selected, transparent with
/// muted text otherwise.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(
      label,
      style: TextStyle(
        color: selected ? AppColors.onPastel : AppColors.muted,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    ),
    selected: selected,
    onSelected: (_) => onSelected(),
  );
}
