import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/models/cart_item.dart';
import 'package:gourmet_elite/services/auth_service.dart';
import 'package:gourmet_elite/services/order_service.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/format.dart';
import 'package:gourmet_elite/utils/opening_hours.dart';
import 'package:gourmet_elite/utils/validators.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/schedule_picker.dart';

/// 🛵 Home delivery checkout: items + quantities, delivery date & time
/// (08:00–22:00 only), address, phone and notes.
///
/// [cart] is the Home page's cart list: changes here (quantities,
/// removed items, emptied after ordering) are seen by the Home page.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.cart});

  final List<CartItem> cart;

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

  List<CartItem> get cart => widget.cart;

  double get subtotal => cart.fold(0.0, (sum, item) => sum + item.totalPrice);
  int get itemCount => cart.fold(0, (sum, item) => sum + item.quantity);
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
      setState(() => cart[index].quantity = quantity);
      return;
    }
    // quantity 0 => remove, with UNDO
    final removed = cart[index];
    setState(() => cart.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.itemRemoved(trMenu(removed.dish.name))),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: t.undo,
            textColor: AppColors.lightGold,
            onPressed: () {
              if (!mounted) return;
              setState(() {
                removed.quantity = 1;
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
      showErrorSnack(context, t.chooseDeliveryTime);
      return;
    }
    // re-check: the page may have stayed open while time passed
    if (!OpeningHours.isAvailable(
      selectedDay,
      selectedTime!,
      leadTime: leadTime,
    )) {
      setState(() => selectedTime = null);
      showErrorSnack(context, t.deliveryTimeUnavailable(OpeningHours.label));
      return;
    }
    if (!formOk) return;

    setState(() => isLoading = true);
    try {
      // 🔥 save the order in Firestore (users/{uid}/orders)
      await OrderService.saveOrder(
        items: cart,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        deliveryAt: OpeningHours.combine(selectedDay, selectedTime!),
        address: addressController.text.trim(),
        phone: phoneController.text.trim(),
        notes: notesController.text.trim(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showErrorSnack(context, AuthService.messageFor(e));
      return;
    }
    if (!mounted) return;
    setState(() => isLoading = false);

    final order = {
      'type': 'delivery',
      'dateTime': OpeningHours.combine(selectedDay, selectedTime!),
      'items': List<CartItem>.of(cart),
      'total': total,
      'address': addressController.text.trim(),
      'phone': phoneController.text.trim(),
      'notes': notesController.text.trim(),
    };
    final String summaryItems =
        '${t.itemsCount(itemCount)} • ${formatPrice(total)}';

    await showSuccessDialog(
      context,
      title: t.orderConfirmed,
      icon: Icons.delivery_dining_rounded,
      lines: [
        t.deliveryOn(
          OpeningHours.formatDate(selectedDay),
          OpeningHours.formatTime(selectedTime!),
        ),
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
          GoldPageHeader(title: t.yourCart),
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
                  t.cartEmpty,
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.cream,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.cartEmptyHint,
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
            label: t.browseMenu,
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
                title: t.checkout,
                subtitle: t.homeDelivery(t.itemsCount(itemCount)),
              ),
            ),
            const SizedBox(height: 20),

            // 🧾 ITEMS
            FadeSlideIn(
              delayMs: 80,
              child: SectionCard(
                title: t.yourOrder,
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
                title: t.deliveryTime,
                icon: Icons.delivery_dining_rounded,
                child: SchedulePicker(
                  selectedDay: selectedDay,
                  selectedTime: selectedTime,
                  leadTime: leadTime,
                  note: t.deliveryLeadNote,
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
                title: t.deliveryDetails,
                icon: Icons.location_on_rounded,
                child: Column(
                  children: [
                    GoldTextField(
                      controller: addressController,
                      hint: t.addressHint,
                      icon: Icons.home_outlined,
                      maxLines: 2,
                      validator: (v) => validateRequired(v, t.enterAddress),
                    ),
                    const SizedBox(height: 12),
                    GoldTextField(
                      controller: phoneController,
                      hint: t.phoneNumber,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: validatePhone,
                    ),
                    const SizedBox(height: 12),
                    GoldTextField(
                      controller: notesController,
                      hint: t.notesHint,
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
                title: t.summary,
                icon: Icons.payments_rounded,
                child: Column(
                  children: [
                    _summaryRow(t.subtotal, subtotal),
                    const SizedBox(height: 8),
                    _summaryRow(t.deliveryFee, deliveryFee),
                    Divider(color: AppColors.border, height: 24),
                    _summaryRow(t.total, total, bold: true),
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
    final int quantity = item.quantity;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            item.dish.image,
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
                trMenu(item.dish.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColors.cream,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // chosen size / extras, e.g. "Large • Extra cheese, Bacon"
              if (item.optionsLabel.isNotEmpty)
                Text(
                  item.optionsLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                formatPrice(item.totalPrice),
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
                        ? t.chooseDeliveryDateTime
                        : t.deliveryOn(
                            OpeningHours.formatDate(selectedDay),
                            OpeningHours.formatTime(selectedTime!),
                          ),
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
              label: t.placeOrder(formatPrice(total)),
              loading: isLoading,
              onPressed: placeOrder,
            ),
          ],
        ),
      ),
    );
  }
}
