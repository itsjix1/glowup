import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/motion/motion.dart';
import 'package:glow_up/shared/motion/pressable.dart';

/// Tells widgets inside a card which background they sit on, so text and
/// icons pick a color with enough contrast.
class ToneScope extends InheritedWidget {
  final CardTone tone;
  const ToneScope({super.key, required this.tone, required super.child});

  static CardTone of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ToneScope>()?.tone ??
      CardTone.surface;

  @override
  bool updateShouldNotify(ToneScope oldWidget) => tone != oldWidget.tone;
}

/// Rounded card. Pastel tones are for highlight content; [CardTone.surface]
/// is for lists and settings.
class AppCard extends StatelessWidget {
  final CardTone tone;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Widget child;
  const AppCard({
    super.key,
    this.tone = CardTone.surface,
    this.padding = const EdgeInsets.all(AppSpace.page),
    this.radius = AppRadius.card,
    this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final content = ToneScope(
      tone: tone,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: tone.foreground),
        child: IconTheme.merge(
          data: IconThemeData(color: tone.foreground),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    final card = Material(
      color: tone.background,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              customBorder: shape,
              splashColor: tone.foreground.withValues(alpha: .08),
              highlightColor: tone.foreground.withValues(alpha: .04),
              child: content,
            ),
    );
    return onTap == null ? card : Pressable(child: card);
  }
}

/// Small rounded square holding an icon. On pastel cards it is white; on dark
/// cards it is raised.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool highlighted;
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 44,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final pastel = ToneScope.of(context).isPastel;
    final Color background;
    final Color foreground;
    if (pastel) {
      background = AppColors.white;
      foreground = AppColors.onPastel;
    } else if (highlighted) {
      background = AppColors.accent;
      foreground = AppColors.onPastel;
    } else {
      background = AppColors.raised;
      foreground = AppColors.accent;
    }
    return AnimatedContainer(
      duration: Motion.of(context, Motion.medium),
      curve: Motion.curve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: foreground),
        duration: Motion.of(context, Motion.medium),
        builder: (context, color, _) =>
            Icon(icon, color: color, size: size * .46),
      ),
    );
  }
}
