import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gourmet_elite/models/cart_item.dart';

/// 🧾 Saves orders and reservations in Firestore:
///   users/{uid}/orders/{id}
///   users/{uid}/reservations/{id}
class OrderService {
  OrderService._();

  static CollectionReference<Map<String, dynamic>> _collection(String name) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection(name);

  static Future<void> saveOrder({
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required DateTime deliveryAt,
    required String address,
    required String phone,
    required String notes,
  }) {
    return _save('orders', {
      'items': [
        for (final item in items)
          {
            'name': item.dish.name,
            'image': item.dish.image,
            'options': item.optionsLabel,
            'quantity': item.quantity,
            'unitPrice': item.unitPrice,
            'totalPrice': item.totalPrice,
          },
      ],
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'deliveryAt': Timestamp.fromDate(deliveryAt),
      'address': address,
      'phone': phone,
      'notes': notes,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> saveReservation({
    required DateTime dateTime,
    required int guests,
    required String seating,
    required String name,
    required String phone,
    required String requests,
  }) {
    return _save('reservations', {
      'dateTime': Timestamp.fromDate(dateTime),
      'guests': guests,
      'seating': seating,
      'name': name,
      'phone': phone,
      'requests': requests,
      'status': 'confirmed',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Newest first, updates live.
  static Stream<List<Map<String, dynamic>>> watch(String name) =>
      _collection(name)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs.map((d) => d.data()).toList());

  static Stream<List<Map<String, dynamic>>> watchOrders() => watch('orders');
  static Stream<List<Map<String, dynamic>>> watchReservations() =>
      watch('reservations');

  /// Offline, Firestore keeps the write and sends it later: we don't wait
  /// forever for the server, but real errors (like "permission denied")
  /// still reach the page.
  static Future<void> _save(String name, Map<String, dynamic> data) async {
    try {
      await _collection(name).add(data).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      // saved on the phone, will sync when the internet is back
    }
  }
}
