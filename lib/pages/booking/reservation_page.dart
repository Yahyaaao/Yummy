import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first/theme/app_colors.dart';
import 'package:my_first/utils/opening_hours.dart';
import 'package:my_first/utils/validators.dart';
import 'package:my_first/widgets/animations.dart';
import 'package:my_first/widgets/gold_widgets.dart';
import 'package:my_first/widgets/schedule_picker.dart';

/// 🪑 Book a table: date, time (08:00–22:00 only), guests, seating, details.
class ReservationPage extends StatefulWidget {
  const ReservationPage({super.key});

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  // a table can be booked at least 30 min ahead
  static const Duration leadTime = Duration(minutes: 30);
  static const int maxGuests = 12;
  static const List<(String, IconData)> seatingOptions = [
    ('Indoor', Icons.chair_rounded),
    ('Terrace', Icons.deck_rounded),
    ('VIP Lounge', Icons.diamond_rounded),
  ];

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final requestsController = TextEditingController();

  late DateTime selectedDay = OpeningHours.bookableDays(
    count: 1,
    leadTime: leadTime,
  ).first;
  TimeOfDay? selectedTime;
  int guests = 2;
  String seating = 'Indoor';
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    requestsController.dispose();
    super.dispose();
  }

  void onDayChanged(DateTime day) {
    setState(() {
      selectedDay = day;
      // keep the time only if it is still possible on the new day
      if (selectedTime != null &&
          !OpeningHours.isAvailable(day, selectedTime!, leadTime: leadTime)) {
        selectedTime = null;
      }
    });
  }

  Future<void> confirm() async {
    FocusScope.of(context).unfocus();
    final bool formOk = formKey.currentState!.validate();

    if (selectedTime == null) {
      showErrorSnack(context, 'Please choose a time for your reservation');
      return;
    }
    // re-check: the page may have stayed open while time passed
    if (!OpeningHours.isAvailable(
      selectedDay,
      selectedTime!,
      leadTime: leadTime,
    )) {
      setState(() => selectedTime = null);
      showErrorSnack(
        context,
        'That time is no longer available. We are open ${OpeningHours.label}.',
      );
      return;
    }
    if (!formOk) return;

    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => isLoading = false);

    final reservation = {
      'type': 'reservation',
      'dateTime': OpeningHours.combine(selectedDay, selectedTime!),
      'guests': guests,
      'seating': seating,
      'name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'requests': requestsController.text.trim(),
    };

    await showSuccessDialog(
      context,
      title: 'Table Reserved!',
      icon: Icons.event_available_rounded,
      lines: [
        '${OpeningHours.formatDate(selectedDay)} at ${OpeningHours.formatTime(selectedTime!)}',
        '$guests ${guests == 1 ? 'guest' : 'guests'} • $seating',
        'Under the name ${nameController.text.trim()}',
      ],
    );
    if (!mounted) return;
    Navigator.pop(context, reservation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.midnight,
      bottomNavigationBar: _buildBottomBar(),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          // SingleChildScrollView (not ListView) so every field is built
          // and validated, even the ones off screen.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  const FadeSlideIn(
                    child: GoldPageHeader(
                      title: 'Book a Table',
                      subtitle: 'Reserve your spot at Gourmet Elite',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 📅 WHEN
                  FadeSlideIn(
                    delayMs: 80,
                    child: SectionCard(
                      title: 'When',
                      icon: Icons.calendar_month_rounded,
                      child: SchedulePicker(
                        selectedDay: selectedDay,
                        selectedTime: selectedTime,
                        leadTime: leadTime,
                        note: 'Tables can be booked at least 30 min ahead.',
                        onDayChanged: onDayChanged,
                        onTimeChanged: (t) => setState(() => selectedTime = t),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 👥 GUESTS
                  FadeSlideIn(
                    delayMs: 160,
                    child: SectionCard(
                      title: 'Guests',
                      icon: Icons.people_alt_rounded,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Number of guests',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.cream,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              QuantityStepper(
                                value: guests,
                                min: 1,
                                max: maxGuests,
                                onChanged: (v) => setState(() => guests = v),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'For more than $maxGuests guests, please call the restaurant.',
                            style: GoogleFonts.poppins(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 🪑 SEATING
                  FadeSlideIn(
                    delayMs: 240,
                    child: SectionCard(
                      title: 'Seating',
                      icon: Icons.table_restaurant_rounded,
                      child: Row(
                        children: [
                          for (final (name, icon) in seatingOptions) ...[
                            Expanded(child: _seatingOption(name, icon)),
                            if (name != seatingOptions.last.$1)
                              const SizedBox(width: 10),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 📝 DETAILS
                  FadeSlideIn(
                    delayMs: 320,
                    child: SectionCard(
                      title: 'Your Details',
                      icon: Icons.person_rounded,
                      child: Column(
                        children: [
                          GoldTextField(
                            controller: nameController,
                            hint: 'Full name',
                            icon: Icons.badge_outlined,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Please enter your name'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          GoldTextField(
                            controller: phoneController,
                            hint: 'Phone number',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: validatePhone,
                          ),
                          const SizedBox(height: 12),
                          GoldTextField(
                            controller: requestsController,
                            hint:
                                'Special requests (birthday, allergies, high chair...)',
                            icon: Icons.edit_note_rounded,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _seatingOption(String name, IconData icon) {
    final bool selected = seating == name;
    return GestureDetector(
      onTap: () => setState(() => seating = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withValues(alpha: 0.15)
              : AppColors.fieldFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.lightGold : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? AppColors.lightGold : AppColors.muted),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: selected ? AppColors.lightGold : AppColors.cream,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final String summary = selectedTime == null
        ? 'Choose a date and time'
        : '${OpeningHours.formatDate(selectedDay)} • ${OpeningHours.formatTime(selectedTime!)} • $guests ${guests == 1 ? 'guest' : 'guests'}';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        border: Border(
          top: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  selectedTime == null
                      ? Icons.info_outline_rounded
                      : Icons.event_rounded,
                  color: AppColors.lightGold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColors.cream,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GoldButton(
              label: 'Confirm Reservation',
              icon: Icons.check_rounded,
              loading: isLoading,
              onPressed: confirm,
            ),
          ],
        ),
      ),
    );
  }
}
