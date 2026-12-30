class KuValidators {
  KuValidators._();

  static String? email(String? value, {bool isArabic = true}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) {
      return isArabic ? 'يرجى إدخال البريد الإلكتروني' : 'Email is required';
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) {
      return isArabic ? 'صيغة البريد الإلكتروني غير صحيحة' : 'Invalid email format';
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

  static String? iraqPhone(String? value, {bool isArabic = true}) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return isArabic ? 'يرجى إدخال رقم الهاتف العراقي' : 'Phone number is required';
    }
    if (!digits.startsWith('7') || digits.length != 10) {
      return isArabic
          ? 'أدخل رقماً عراقياً صحيحاً (10 أرقام تبدأ بـ 7)'
          : 'Enter a valid Iraqi number (10 digits starting with 7)';
    }
    return null;
  }

  static String? requiredField(String? value, String fieldLabel, {bool isArabic = true}) {
    if ((value ?? '').trim().isEmpty) {
      return isArabic ? 'حقل $fieldLabel مطلوب' : '$fieldLabel is required';
    }
    return null;
  }
}
