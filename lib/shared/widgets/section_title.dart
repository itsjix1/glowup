// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/utils/locale_text.dart';

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: AppColors.muted,
      fontSize: 10,
      letterSpacing: trackingFor(context, 1.2),
      fontWeight: FontWeight.w700,
    ),
  );
}
