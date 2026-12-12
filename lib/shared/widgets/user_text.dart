import 'package:material_ui/material_ui.dart';

import 'package:glow_up/shared/utils/locale_text.dart';

/// Text the user wrote (notes, journal entries). Its direction and alignment
/// follow its own content rather than the interface language.
class UserText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  const UserText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final direction = contentDirection(text) ?? Directionality.of(context);
    return Align(
      alignment: direction == TextDirection.rtl
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Text(
        text,
        textDirection: direction,
        textAlign: TextAlign.start,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}
