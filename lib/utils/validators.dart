String? validatePhone(String? value) {
  final v = (value ?? '').replaceAll(' ', '');
  if (v.isEmpty) return 'Please enter your phone number';
  if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v)) {
    return 'Please enter a valid phone number';
  }
  return null;
}

String? validateRequired(String? value, String message) =>
    (value == null || value.trim().isEmpty) ? message : null;
