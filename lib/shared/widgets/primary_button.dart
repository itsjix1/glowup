import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/feedback/sound_service.dart';
import 'package:glow_up/shared/motion/pressable.dart';

/// Main action of a screen: a caramel pill that scales down slightly on press
/// and gives a tap sound with a light haptic.
class PrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;

  /// False when the action plays its own sound right away (for example a
  /// success sound), so two sounds do not overlap.
  final bool feedback;
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.feedback = true,
  });

  @override
  Widget build(BuildContext context) {
    final action = onPressed;
    final pressed = action == null
        ? null
        : () {
            if (feedback) AppFeedback.primary();
            action();
          };
    return Pressable(
      enabled: action != null,
      child: icon == null
          ? FilledButton(onPressed: pressed, child: Text(label))
          : FilledButton.icon(
              onPressed: pressed,
              icon: Icon(icon),
              label: Text(label),
            ),
    );
  }
}
