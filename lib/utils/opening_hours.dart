import 'package:flutter/material.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:intl/intl.dart';

/// 🕗 Restaurant opening hours: 08:00 → 22:00, every day.
///
/// Every delivery order and table reservation goes through these rules,
/// so a time outside opening hours can never be chosen.
class OpeningHours {
  OpeningHours._();

  static const int openHour = 8; // 08:00
  static const int closeHour = 22; // 22:00
  static const int slotMinutes = 30; // one slot every 30 min

  static String get openTime => '${_two(openHour)}:00'; // "08:00"
  static String get closeTime => '${_two(closeHour)}:00'; // "22:00"
  static String get label => '$openTime – $closeTime';

  /// All time slots of a day: 08:00, 08:30 … 21:30.
  /// (22:00 is closing time, so the last slot starts at 21:30.)
  static List<TimeOfDay> allSlots() {
    final slots = <TimeOfDay>[];
    for (int m = openHour * 60; m < closeHour * 60; m += slotMinutes) {
      slots.add(TimeOfDay(hour: m ~/ 60, minute: m % 60));
    }
    return slots;
  }

  /// true if the time is between opening and closing.
  static bool isWithinHours(TimeOfDay time) {
    final int m = time.hour * 60 + time.minute;
    return m >= openHour * 60 && m < closeHour * 60;
  }

  static DateTime combine(DateTime day, TimeOfDay time) =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);

  /// A slot can be picked only if it is inside opening hours AND
  /// not in the past (plus [leadTime] for preparation).
  static bool isAvailable(
    DateTime day,
    TimeOfDay slot, {
    Duration leadTime = Duration.zero,
  }) {
    if (!isWithinHours(slot)) return false;
    final earliest = DateTime.now().add(leadTime);
    return !combine(day, slot).isBefore(earliest);
  }

  /// The next [count] days that still have at least one free slot.
  /// (After the last slot of today, "today" disappears automatically.)
  static List<DateTime> bookableDays({
    int count = 14,
    Duration leadTime = Duration.zero,
  }) {
    final now = DateTime.now();
    final days = <DateTime>[];
    for (int i = 0; days.length < count; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      final hasSlot = allSlots().any(
        (slot) => isAvailable(day, slot, leadTime: leadTime),
      );
      if (hasSlot) days.add(day);
    }
    return days;
  }

  // ───── formatting (in the app's language, with intl) ─────

  static String get _lang => LanguageController.locale.value.languageCode;

  static bool isToday(DateTime day) => DateUtils.isSameDay(day, DateTime.now());

  /// "Mon" / "lun." / "الاثنين"
  static String weekday(DateTime d) => DateFormat.E(_lang).format(d);

  /// "Dec" / "déc." / "ديسمبر"
  static String month(DateTime d) => DateFormat.MMM(_lang).format(d);

  /// Full day name: 0 => Monday … 6 => Sunday
  static String weekdayLong(int index) =>
      DateFormat.EEEE(_lang).format(DateTime(2024, 1, 1 + index)); // a Monday

  /// "Today, 5 Dec" or "Fri 5 Dec" (translated)
  static String formatDate(DateTime d) => isToday(d)
      ? t.todayDate(DateFormat('d MMM', _lang).format(d))
      : DateFormat('EEE d MMM', _lang).format(d);

  static String formatTime(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
