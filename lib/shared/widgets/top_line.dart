// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/utils/locale_text.dart';

class TopLine extends StatelessWidget {
  final String label, trailing;
  const TopLine({super.key, required this.label, required this.trailing});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 10,
            letterSpacing: trackingFor(context, 1.2),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Text(trailing, style: const TextStyle(fontSize: 16)),
    ],
  );
}
