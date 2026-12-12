// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:glow_up/core/theme/app_theme.dart';

class Pill extends StatelessWidget {
  final String text;
  const Pill({super.key, required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.raised,
      borderRadius: BorderRadius.circular(AppSpace.pill),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
