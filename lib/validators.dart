// Validation rules and error messages (handy as a reference for your tests).

String? validateFullName(String? v) {
  if (v == null || v.isEmpty) return null; // optional
  if (v.length < 2 || v.length > 100) return 'Full name must be between 2 and 100 characters';
  return null;
}

String? validateUsername(String? v) {
  if (v == null || v.isEmpty) return 'Username is required';
  if (v.length < 4 || v.length > 10) return 'Username must be between 4 and 10 characters';
  return null;
}

String? validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Password is required';
  if (v.length < 8 || v.length > 30) return 'Password must be between 8 and 30 characters';
  return null;
}

String? validateConfirm(String? v, String password) {
  if (v == null || v.isEmpty) return 'Confirm password is required';
  if (v != password) return 'Passwords do not match';
  return null;
}

String? validateItemName(String? v) {
  if (v == null || v.trim().isEmpty) return 'Item name is required';
  if (v.length > 500) return 'Item name must be at most 500 characters';
  return null;
}
