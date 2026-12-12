import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/widgets/app_card.dart';

/// Small upper label above a group of content.
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: ToneScope.of(context).foregroundMuted,
    ),
  );
}
