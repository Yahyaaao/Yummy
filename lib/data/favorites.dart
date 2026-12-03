import 'package:flutter/foundation.dart';

/// ❤️ The dishes the user marked as favorite (by name).
/// Any widget can listen to [names] and update when it changes.
class Favorites {
  Favorites._();

  static final ValueNotifier<Set<String>> names = ValueNotifier<Set<String>>(
    {},
  );

  static bool contains(String dishName) => names.value.contains(dishName);

  static int get count => names.value.length;

  static void toggle(String dishName) {
    final updated = {...names.value};
    if (!updated.remove(dishName)) updated.add(dishName);
    names.value = updated; // new Set => listeners are notified
  }
}
