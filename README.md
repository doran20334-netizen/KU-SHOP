# KU SHOP — منظومة سوق إلكتروني متعدد البائعين

منظومة تجارية متكاملة مبنية بـ **Flutter + Firebase** تتكون من 3 تطبيقات مستقلة:
1. **KU SHOP CUSTOMER** (`apps/customer`) — تطبيق العميل
2. **KU SHOP MERCHANT** (`apps/merchant`) — تطبيق التاجر
3. **KU SHOP ADMIN** (`apps/admin`) — تطبيق الإدارة

## المتطلبات
- Flutter 3.50+ / Dart 3.14+
- Node.js 22+
- Firebase Project (`coral-precinct-mvc14` — قاعدة بيانات `ku-shop-db`)

## تشغيل معاينة الويب
```bash
./scripts/web_preview.sh customer 8081
./scripts/web_preview.sh merchant 8082
./scripts/web_preview.sh admin 8083
```

## التوثيق
راجع مجلد `docs/` للاطلاع على البنية المعمارية وقاعدة البيانات والأمان وخارطة الطريق.
