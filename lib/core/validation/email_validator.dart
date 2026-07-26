bool isValidEmail(String value) {
  if (value.isEmpty || value.length > 254) return false;
  return _emailPattern.hasMatch(value);
}

final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
