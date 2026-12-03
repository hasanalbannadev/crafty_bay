String? requiredField(String? v) =>
    (v == null || v.trim().isEmpty) ? 'This field is required' : null;

String? emailField(String? v) {
  if (v == null || v.trim().isEmpty) return 'Enter your email';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
  return ok ? null : 'Enter a valid email';
}
