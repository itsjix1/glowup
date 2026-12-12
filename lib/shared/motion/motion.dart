import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shared timings. Every animation stays short and never blocks input.
abstract final class Motion {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 320);
  static const curve = Curves.easeOutCubic;

  /// Used instead of zero when motion is reduced: flutter_animate needs a
  /// non-zero length, and one millisecond is not visible.
  static const _instant = Duration(milliseconds: 1);

  /// True when the system asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or no visible duration when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  static Duration _effect(BuildContext context, Duration duration) =>
      reduced(context) ? _instant : duration;
}

extension MotionWidget on Widget {
  /// Fades and lifts this widget in once, when it is first built. Later
  /// rebuilds do not replay it. [index] staggers items that appear together.
  Widget entrance(BuildContext context, {int index = 0}) {
    final reduced = Motion.reduced(context);
    final duration = Motion._effect(context, const Duration(milliseconds: 280));
    return animate(
          key: key,
          // Only the first items, which appear together, are staggered;
          // later ones are built while scrolling and should not wait.
          delay: reduced || index >= 6
              ? Duration.zero
              : Duration(milliseconds: 40 * index),
        )
        .fadeIn(duration: duration, curve: Motion.curve)
        .moveY(
          begin: reduced ? 0 : 14,
          end: 0,
          duration: duration,
          curve: Motion.curve,
        );
  }
}

/// Gives each meaningful child of a page a staggered [MotionWidget.entrance].
/// Plain spacing boxes are left as they are.
List<Widget> staggered(BuildContext context, List<Widget> children) {
  var index = 0;
  return [
    for (final child in children)
      if (child is SizedBox && child.child == null)
        child
      else
        child.entrance(context, index: index++),
  ];
}
