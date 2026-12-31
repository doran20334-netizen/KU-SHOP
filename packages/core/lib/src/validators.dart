class KuValidators {
  KuValidators._();

  static String? email(String? value, {bool isArabic = true}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) {
      return isArabic ? 'يرجى إدخال البريد الإلكتروني' : 'Email is required';
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) {
      return isArabic
          ? 'صيغة البريد الإلكتروني غير صحيحة'
          : 'Invalid email format';
    }
    return null;
  }

  static String? password(String? value, {bool isArabic = true}) {
    final v = value ?? '';
    if (v.length < 8) {
      return isArabic
          ? 'كلمة المرور يجب أن تكون 8 أحرف على الأقل'
          : 'Password must be at least 8 characters';
    }
    return null;
  }

  /// Extracts the 10-digit Iraqi mobile core (`7XXXXXXXXX`) from formats like
  /// `07701234567`, `7701234567`, `+9647701234567`, or `009647701234567`.
  static String? extractIraqMobileCore(String? value) {
    var digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00964')) {
      digits = digits.substring(5);
    } else if (digits.startsWith('964') && digits.length >= 13) {
      digits = digits.substring(3);
    }
    if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }
    if (digits.startsWith('7') && digits.length == 10) {
      return digits;
    }
    return null;
  }

  /// Returns canonical `+9647XXXXXXXXX` phone string, or fallback trimmed string.
  static String normalizeIraqPhone(String? value) {
    final core = extractIraqMobileCore(value);
    if (core != null) return '+964$core';
    final raw = (value ?? '').trim();
    return raw;
  }

  static String? iraqPhone(String? value, {bool isArabic = true}) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return isArabic
          ? 'يرجى إدخال رقم الهاتف العراقي'
          : 'Phone number is required';
    }
    if (extractIraqMobileCore(value) == null) {
      return isArabic
          ? 'أدخل رقماً عراقياً صحيحاً (مثال: 07701234567)'
          : 'Enter a valid Iraqi mobile number (e.g. 07701234567)';
    }
    return null;
  }

  static String? requiredField(String? value, String fieldLabel,
      {bool isArabic = true}) {
    if ((value ?? '').trim().isEmpty) {
      return isArabic ? 'حقل $fieldLabel مطلوب' : '$fieldLabel is required';
    }
    return null;
  }
}
