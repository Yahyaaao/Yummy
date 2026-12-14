import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/utils/opening_hours.dart';

/// 📅 Date + time picker that only offers times inside opening hours.
/// Past times (and times closer than [leadTime]) are greyed out.
class SchedulePicker extends StatelessWidget {
  const SchedulePicker({
    super.key,
    required this.selectedDay,
    required this.selectedTime,
    required this.onDayChanged,
    required this.onTimeChanged,
    this.leadTime = Duration.zero,
    this.note,
  });

  final DateTime selectedDay;
  final TimeOfDay? selectedTime;
  final ValueChanged<DateTime> onDayChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final Duration leadTime;
  final String? note; // extra line in the info banner

  static const _periods = [
    ('Morning', 8, 12),
    ('Afternoon', 12, 17),
    ('Evening', 17, 22),
  ];

  @override
  Widget build(BuildContext context) {
    final days = OpeningHours.bookableDays(leadTime: leadTime);
    final slots = OpeningHours.allSlots();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ℹ️ Opening hours banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.schedule_rounded,
                color: AppColors.lightGold,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: GoogleFonts.poppins(
                      color: AppColors.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(text: t.openEveryDay),
                      TextSpan(
                        text: OpeningHours.label,
                        style: TextStyle(
                          color: AppColors.lightGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: '\n${t.timesOutsideDisabled}'),
                      if (note != null) TextSpan(text: '\n$note'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        _title(t.date),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) => _dayChip(days[i]),
          ),
        ),
        const SizedBox(height: 18),

        _title(t.time),
        for (final (name, from, to) in _periods) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Text(
              // translated period name
              switch (name) {
                'Morning' => t.morning,
                'Afternoon' => t.afternoon,
                _ => t.evening,
              },
              style: GoogleFonts.poppins(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slots
                .where((s) => s.hour >= from && s.hour < to)
                .map(_timeChip)
                .toList(),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: AppColors.cream,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _dayChip(DateTime day) {
    final bool selected = DateUtils.isSameDay(day, selectedDay);
    final Color textColor = selected ? AppColors.onGold : AppColors.cream;

    return GestureDetector(
      onTap: () => onDayChanged(day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 64,
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.buttonLight, AppColors.buttonMid],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected ? null : AppColors.fieldFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.lightGold : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: selected ? 0.3 : 0),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              OpeningHours.isToday(day) ? t.today : OpeningHours.weekday(day),
              style: GoogleFonts.poppins(
                color: selected ? AppColors.onGold : AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${day.day}',
              style: GoogleFonts.poppins(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            Text(
              OpeningHours.month(day),
              style: GoogleFonts.poppins(color: textColor, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeChip(TimeOfDay slot) {
    final bool available = OpeningHours.isAvailable(
      selectedDay,
      slot,
      leadTime: leadTime,
    );
    final bool selected = available && selectedTime == slot;

    return GestureDetector(
      onTap: available ? () => onTimeChanged(slot) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold
              : AppColors.fieldFill.withValues(alpha: available ? 1 : 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.lightGold
                : AppColors.border.withValues(alpha: available ? 1 : 0.4),
          ),
        ),
        child: Text(
          OpeningHours.formatTime(slot),
          style: GoogleFonts.poppins(
            color: selected
                ? AppColors.onGold
                : available
                ? AppColors.cream
                : AppColors.muted.withValues(alpha: 0.35),
            fontSize: 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            decoration: available ? null : TextDecoration.lineThrough,
            decorationColor: AppColors.muted.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
