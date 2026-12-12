import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/widgets/app_card.dart';

class Pill extends StatelessWidget {
  final String text;
  const Pill({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    final pastel = ToneScope.of(context).isPastel;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: pastel ? AppColors.white : AppColors.raised,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: pastel ? AppColors.onPastel : AppColors.text,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
