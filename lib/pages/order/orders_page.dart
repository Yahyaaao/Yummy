import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/services/order_service.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/format.dart';
import 'package:gourmet_elite/utils/opening_hours.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';

/// 🧾 The user's past orders and reservations, read live from Firestore.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.midnight,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: GoldPageHeader(
                  title: t.myOrders,
                  subtitle: t.ordersSubtitle,
                ),
              ),
              _tabs(),
              Expanded(
                child: TabBarView(
                  children: [
                    _HistoryList(
                      stream: OrderService.watchOrders(),
                      emptyIcon: Icons.receipt_long_rounded,
                      emptyText: t.noOrdersYet,
                      itemBuilder: (data) => _OrderCard(data),
                    ),
                    _HistoryList(
                      stream: OrderService.watchReservations(),
                      emptyIcon: Icons.event_seat_outlined,
                      emptyText: t.noReservationsYet,
                      itemBuilder: (data) => _ReservationCard(data),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [AppColors.buttonLight, AppColors.buttonDark],
          ),
        ),
        labelColor: AppColors.onGold,
        unselectedLabelColor: AppColors.muted,
        labelStyle: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        tabs: [
          Tab(height: 40, text: t.deliveries),
          Tab(height: 40, text: t.reservations),
        ],
      ),
    );
  }
}

/// Loading / error / empty / list, for one Firestore collection.
class _HistoryList extends StatelessWidget {
  const _HistoryList({
    required this.stream,
    required this.emptyIcon,
    required this.emptyText,
    required this.itemBuilder,
  });

  final Stream<List<Map<String, dynamic>>> stream;
  final IconData emptyIcon;
  final String emptyText;
  final Widget Function(Map<String, dynamic> data) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message(Icons.cloud_off_rounded, t.couldNotLoadHistory);
        }
        if (!snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.gold),
          );
        }
        final items = snapshot.data!;
        if (items.isEmpty) return _message(emptyIcon, emptyText);

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, i) => FadeSlideIn(
            delayMs: (i * 60).clamp(0, 400),
            child: itemBuilder(items[i]),
          ),
        );
      },
    );
  }

  Widget _message(IconData icon, String text) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.gold.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text(
            text,
            style: GoogleFonts.playfairDisplay(
              color: AppColors.cream,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────── cards ─────────────

/// "Today • 19:30"  (Firestore Timestamp => text)
String _when(Object? value) {
  if (value is! Timestamp) return '—';
  final d = value.toDate();
  return '${OpeningHours.formatDate(d)} • '
      '${OpeningHours.formatTime(TimeOfDay.fromDateTime(d))}';
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.data);

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final items = List<Map<String, dynamic>>.from(data['items'] ?? const []);
    final double total = (data['total'] as num?)?.toDouble() ?? 0;

    return _CardShell(
      icon: Icons.delivery_dining_rounded,
      title: t.deliveryWhen(_when(data['deliveryAt'])),
      status: data['status'] as String? ?? 'pending',
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Text(
                  '${item['quantity']}×',
                  style: GoogleFonts.poppins(
                    color: AppColors.lightGold,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trMenu(item['name'] as String? ?? ''),
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColors.cream,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  formatPrice((item['totalPrice'] as num?)?.toDouble() ?? 0),
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        Divider(color: AppColors.border, height: 18),
        Row(
          children: [
            Icon(Icons.place_outlined, size: 16, color: AppColors.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                data['address'] as String? ?? '',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
            ),
            Text(
              formatPrice(total),
              style: GoogleFonts.poppins(
                color: AppColors.lightGold,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard(this.data);

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final int guests = (data['guests'] as num?)?.toInt() ?? 0;

    return _CardShell(
      icon: Icons.event_available_rounded,
      title: _when(data['dateTime']),
      status: data['status'] as String? ?? 'confirmed',
      children: [
        _line(
          Icons.people_outline_rounded,
          '${t.guestsCount(guests)} • ${t.seatingName(data['seating'] as String? ?? '')}',
        ),
        _line(Icons.person_outline_rounded, data['name'] as String? ?? ''),
        if ((data['requests'] as String? ?? '').isNotEmpty)
          _line(Icons.notes_rounded, data['requests'] as String),
      ],
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(color: AppColors.cream, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded card: icon + title + status chip, then the content.
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.icon,
    required this.title,
    required this.status,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String status;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.surface, AppColors.surfaceDark],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.lightGold, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: AppColors.cream,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t.status(status),
                  style: GoogleFonts.poppins(
                    color: AppColors.lightGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
