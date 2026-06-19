class Validators {
  static String? requiredField(String? value) {
    if (value == null || value.isEmpty) return 'This field is required';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Enter phone number';
    final digits = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.length < 7) return 'Enter a valid phone number';
    return null;
  }
}
