import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first/data/dish_options.dart';
import 'package:my_first/theme/app_colors.dart';
import 'package:my_first/utils/opening_hours.dart';
import 'package:my_first/utils/validators.dart';
import 'package:my_first/widgets/animations.dart';
import 'package:my_first/widgets/gold_widgets.dart';
import 'package:my_first/widgets/schedule_picker.dart';

/// 🛵 Home delivery checkout: items + quantities, delivery date & time
/// (08:00–22:00 only), address, phone and notes.
///
/// [cart] is the Home page's cart list: changes here (quantities,
/// removed items, emptied after ordering) are seen by the Home page.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.cart});

  final List<Map<String, dynamic>> cart;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  // food needs at least 45 min to be cooked and delivered
  static const Duration leadTime = Duration(minutes: 45);
  static const double deliveryFee = 15;

  final formKey = GlobalKey<FormState>();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();
  final notesController = TextEditingController();

  late DateTime selectedDay = OpeningHours.bookableDays(
    count: 1,
    leadTime: leadTime,
  ).first;
  TimeOfDay? selectedTime;
  bool isLoading = false;

  List<Map<String, dynamic>> get cart => widget.cart;

  // price of ONE item, including the chosen size and extras
  static double priceOf(Map<String, dynamic> item) =>
      DishOptions.unitPrice(item);

  double get subtotal => cart.fold(
    0.0,
    (sum, item) => sum + priceOf(item) * (item['quantity'] as int),
  );
  int get itemCount =>
      cart.fold(0, (sum, item) => sum + (item['quantity'] as int));
  double get total => subtotal + deliveryFee;

  @override
  void dispose() {
    addressController.dispose();
    phoneController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void changeQuantity(int index, int quantity) {
    if (quantity > 0) {
      setState(() => cart[index]['quantity'] = quantity);
      return;
    }
    // quantity 0 => remove, with UNDO
    final removed = cart[index];
    setState(() => cart.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed['name']} removed'),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'UNDO',
            textColor: AppColors.lightGold,
            onPressed: () {
              if (!mounted) return;
              setState(() {
                removed['quantity'] = 1;
                cart.insert(index.clamp(0, cart.length), removed);
              });
            },
          ),
        ),
      );
  }

  void onDayChanged(DateTime day) {
    setState(() {
      selectedDay = day;
      if (selectedTime != null &&
          !OpeningHours.isAvailable(day, selectedTime!, leadTime: leadTime)) {
        selectedTime = null;
      }
    });
  }

  Future<void> placeOrder() async {
    FocusScope.of(context).unfocus();
    final bool formOk = formKey.currentState!.validate();

    if (selectedTime == null) {
      showErrorSnack(context, 'Please choose a delivery time');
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
        'That delivery time is no longer available. We deliver ${OpeningHours.label}.',
      );
      return;
    }
    if (!formOk) return;

    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => isLoading = false);

    final order = {
      'type': 'delivery',
      'dateTime': OpeningHours.combine(selectedDay, selectedTime!),
      'items': cart.map((item) => Map<String, dynamic>.from(item)).toList(),
      'total': total,
      'address': addressController.text.trim(),
      'phone': phoneController.text.trim(),
      'notes': notesController.text.trim(),
    };
    final String summaryItems =
        '$itemCount ${itemCount == 1 ? 'item' : 'items'} • ${total.toStringAsFixed(2)} DH';

    await showSuccessDialog(
      context,
      title: 'Order Confirmed!',
      icon: Icons.delivery_dining_rounded,
      lines: [
        'Delivery on ${OpeningHours.formatDate(selectedDay)} at ${OpeningHours.formatTime(selectedTime!)}',
        summaryItems,
        addressController.text.trim(),
      ],
    );
    if (!mounted) return;
    cart.clear();
    Navigator.pop(context, order);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.midnight,
      bottomNavigationBar: cart.isEmpty ? null : _buildBottomBar(),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: cart.isEmpty ? _buildEmptyCart() : _buildCheckout(),
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      child: Column(
        children: [
          const GoldPageHeader(title: 'Your Cart'),
          const Spacer(),
          FadeSlideIn(
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.lightGold,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Your cart is empty',
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.cream,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add some dishes from the menu to order a delivery.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          GoldButton(
            label: 'Browse Menu',
            icon: Icons.restaurant_menu_rounded,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      child: Form(
        key: formKey,
        child: Column(
          children: [
            FadeSlideIn(
              child: GoldPageHeader(
                title: 'Checkout',
                subtitle:
                    'Home delivery • $itemCount ${itemCount == 1 ? 'item' : 'items'}',
              ),
            ),
            const SizedBox(height: 20),

            // 🧾 ITEMS
            FadeSlideIn(
              delayMs: 80,
              child: SectionCard(
                title: 'Your Order',
                icon: Icons.receipt_long_rounded,
                child: Column(
                  children: [
                    for (int i = 0; i < cart.length; i++) ...[
                      _itemRow(i),
                      if (i != cart.length - 1)
                        Divider(color: AppColors.border, height: 20),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 📅 WHEN
            FadeSlideIn(
              delayMs: 160,
              child: SectionCard(
                title: 'Delivery Time',
                icon: Icons.delivery_dining_rounded,
                child: SchedulePicker(
                  selectedDay: selectedDay,
                  selectedTime: selectedTime,
                  leadTime: leadTime,
                  note: 'Delivery needs at least 45 min to prepare.',
                  onDayChanged: onDayChanged,
                  onTimeChanged: (t) => setState(() => selectedTime = t),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 📍 DETAILS
            FadeSlideIn(
              delayMs: 240,
              child: SectionCard(
                title: 'Delivery Details',
                icon: Icons.location_on_rounded,
                child: Column(
                  children: [
                    GoldTextField(
                      controller: addressController,
                      hint: 'Address (street, building, apartment)',
                      icon: Icons.home_outlined,
                      maxLines: 2,
                      validator: (v) => validateRequired(
                        v,
                        'Please enter your delivery address',
                      ),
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
                      controller: notesController,
                      hint: 'Notes (no onions, ring the bell twice...)',
                      icon: Icons.edit_note_rounded,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 💰 SUMMARY
            FadeSlideIn(
              delayMs: 320,
              child: SectionCard(
                title: 'Summary',
                icon: Icons.payments_rounded,
                child: Column(
                  children: [
                    _summaryRow('Subtotal', subtotal),
                    const SizedBox(height: 8),
                    _summaryRow('Delivery fee', deliveryFee),
                    Divider(color: AppColors.border, height: 24),
                    _summaryRow('Total', total, bold: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(int index) {
    final item = cart[index];
    final int quantity = item['quantity'] as int;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            item['image'] as String,
            width: 58,
            height: 58,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['name'] as String,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColors.cream,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // chosen size / extras, e.g. "Large • Extra cheese, Bacon"
              if (DishOptions.describe(item).isNotEmpty)
                Text(
                  DishOptions.describe(item),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                '${(priceOf(item) * quantity).toStringAsFixed(2)} DH',
                style: GoogleFonts.poppins(
                  color: AppColors.lightGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        // going below 1 removes the item (with UNDO)
        QuantityStepper(
          value: quantity,
          min: 0,
          onChanged: (q) => changeQuantity(index, q),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, double amount, {bool bold = false}) {
    final style = GoogleFonts.poppins(
      color: bold ? AppColors.lightGold : AppColors.muted,
      fontSize: bold ? 17 : 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.w500,
    );
    return Row(
      children: [
        Text(
          label,
          style: style.copyWith(color: bold ? AppColors.cream : null),
        ),
        const Spacer(),
        Text('${amount.toStringAsFixed(2)} DH', style: style),
      ],
    );
  }

  Widget _buildBottomBar() {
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
                      : Icons.schedule_rounded,
                  color: AppColors.lightGold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedTime == null
                        ? 'Choose a delivery date and time'
                        : 'Delivery ${OpeningHours.formatDate(selectedDay)} at ${OpeningHours.formatTime(selectedTime!)}',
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
              label: 'Place Order • ${total.toStringAsFixed(2)} DH',
              loading: isLoading,
              onPressed: placeOrder,
            ),
          ],
        ),
      ),
    );
  }
}
