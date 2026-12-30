import 'package:flutter/widgets.dart';

/// Clean bilingual dictionary (Arabic RTL / English LTR) shared across all 3 apps.
class KuStrings {
  final bool isArabic;

  const KuStrings(this.isArabic);

  factory KuStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return KuStrings(code == 'ar');
  }

  String t(String ar, String en) => isArabic ? ar : en;

  // Brand
  String get brandName => 'KU SHOP';
  String get customerAppTitle => t('كيو شوب', 'KU SHOP');
  String get merchantAppTitle => t('كيو شوب للتجار', 'KU SHOP Merchant');
  String get adminAppTitle => t('كيو شوب للإدارة', 'KU SHOP Admin');

  // Common
  String get search => t('ابحث عن منتجات، ماركات، أو متاجر...', 'Search products, brands, or stores...');
  String get retry => t('إعادة المحاولة', 'Retry');
  String get cancel => t('إلغاء', 'Cancel');
  String get save => t('حفظ', 'Save');
  String get confirm => t('تأكيد', 'Confirm');
  String get viewAll => t('عرض الكل', 'View All');
  String get loading => t('جاري التحميل...', 'Loading...');
  String get languageLabel => t('English', 'العربية');

  // Auth
  String get login => t('تسجيل الدخول', 'Sign In');
  String get register => t('إنشاء حساب جديد', 'Create Account');
  String get email => t('البريد الإلكتروني', 'Email Address');
  String get phone => t('رقم الهاتف العراقي', 'Iraqi Phone Number');
  String get password => t('كلمة المرور', 'Password');
  String get fullName => t('الاسم الكامل', 'Full Name');
  String get forgotPassword => t('نسيت كلمة المرور؟', 'Forgot password?');
  String get logout => t('تسجيل الخروج', 'Sign Out');
  String get deleteAccount => t('حذف الحساب نهائياً', 'Delete Account');

  // Customer Navigation
  String get home => t('الرئيسية', 'Home');
  String get categories => t('الأقسام', 'Categories');
  String get cart => t('السلة', 'Cart');
  String get orders => t('طلباتي', 'Orders');
  String get profile => t('حسابي', 'Profile');
  String get wishlist => t('المفضلة', 'Wishlist');

  // Commerce
  String get addToCart => t('أضف إلى السلة', 'Add to Cart');
  String get buyNow => t('اشترِ الآن', 'Buy Now');
  String get outOfStock => t('نفدت الكمية', 'Out of Stock');
  String get inStock => t('متوفر في المخزون', 'In Stock');
  String get cashOnDelivery => t('الدفع عند الاستلام', 'Cash on Delivery');
  String get subtotal => t('المجموع الفرعي', 'Subtotal');
  String get shipping => t('التوصيل', 'Shipping');
  String get discount => t('الخصم', 'Discount');
  String get total => t('الإجمالي', 'Total');
}
