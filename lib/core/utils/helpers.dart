class Helpers {
  /// Returns true if the provided string is non-null and not empty.
  static bool isNotEmpty(String? value) => value != null && value.isNotEmpty;

  /// Simple phone normalization (keeps digits only).
  static String normalizePhone(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');
}
