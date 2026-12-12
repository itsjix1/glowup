import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/widgets/section_title.dart';

/// Small label at the top of a page with a decorative icon at the end.
class TopLine extends StatelessWidget {
  final String label;
  final IconData icon;
  const TopLine({super.key, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: SectionTitle(label)),
      const SizedBox(width: AppSpace.xs),
      ExcludeSemantics(child: Icon(icon, size: 20, color: AppColors.muted)),
    ],
  );
}
