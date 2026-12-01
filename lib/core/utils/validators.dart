String? requiredField(String? v) =>
    (v == null || v.trim().isEmpty) ? 'এই ঘরটি পূরণ করুন' : null;

String? emailField(String? v) {
  if (v == null || v.trim().isEmpty) return 'Email দিন';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
  return ok ? null : 'সঠিক email দিন';
}

String? passwordField(String? v) =>
    (v == null || v.length < 6) ? 'কমপক্ষে ৬ অক্ষরের password দিন' : null;
