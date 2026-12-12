// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// The reminder is stored (and synced as `user_plans.reminder_time`) as the
/// English Material time string, e.g. "8:00 AM" or "08:00", exactly as earlier
/// versions saved it. It is only localized for display.

/// The value to store for [time].
String reminderStorageValue(TimeOfDay time, {required bool use24Hour}) =>
    const DefaultMaterialLocalizations().formatTimeOfDay(
      time,
      alwaysUse24HourFormat: use24Hour,
    );

/// Parses a stored reminder such as "8:00 AM", "8:00 PM" or "20:30".
/// Returns null for text it does not recognise.
TimeOfDay? parseReminder(String? stored) {
  if (stored == null) return null;
  final match = RegExp(
    r'^\s*(\d{1,2}):(\d{2})\s*([AaPp])?\.?\s*[Mm]?\.?\s*$',
  ).firstMatch(stored.replaceAll(RegExp(r'[  ]'), ' '));
  if (match == null) return null;
  var hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final period = match.group(3)?.toLowerCase();
  if (minute > 59) return null;
  if (period != null) {
    if (hour < 1 || hour > 12) return null;
    hour = hour % 12 + (period == 'p' ? 12 : 0);
  } else if (hour > 23) {
    return null;
  }
  return TimeOfDay(hour: hour, minute: minute);
}
