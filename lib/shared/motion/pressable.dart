import 'package:flutter/widgets.dart';

import 'package:glow_up/shared/motion/motion.dart';

/// Scales its child down slightly while a pointer is pressed on it. It only
/// listens to pointers, so taps and scrolling reach the child as usual.
class Pressable extends StatefulWidget {
  final bool enabled;
  final Widget child;
  const Pressable({super.key, this.enabled = true, required this.child});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool pressed = false;

  void _set(bool value) {
    if (pressed != value && mounted) setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !Motion.reduced(context);
    return Listener(
      onPointerDown: active ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: active && pressed ? .97 : 1,
        duration: Motion.fast,
        curve: Motion.curve,
        child: widget.child,
      ),
    );
  }
}
