import 'package:gourmet_elite/l10n/language_controller.dart';

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return t.enterEmail;
  }
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
    return t.enterValidEmail;
  }
  return null;
}

String? validatePhone(String? value) {
  final v = (value ?? '').replaceAll(' ', '');
  if (v.isEmpty) return t.enterPhone;
  if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v)) {
    return t.enterValidPhone;
  }
  return null;
}

String? validateRequired(String? value, String message) =>
    (value == null || value.trim().isEmpty) ? message : null;
