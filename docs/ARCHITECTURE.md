# البنية المعمارية لمنظومة KU SHOP

## نظرة عامة
**KU SHOP** هو سوق إلكتروني متعدد البائعين (Multi-Vendor Marketplace) مخصص للسوق العراقي بالعملة الرسمية **الدينار العراقي (د.ع / IQD)** مع دعم كامل للغتين **العربية (RTL)** و**الإنجليزية (LTR)**.

## التطبيقات الثلاثة المستقلة
1. **KU SHOP CUSTOMER (`apps/customer`):** تطبيق التسوق للعملاء (`com.kushop.ku_shop_customer`).
2. **KU SHOP MERCHANT (`apps/merchant`):** تطبيق إدارة المتجر والمنتجات والمخزون والطلبات للتجار (`com.kushop.ku_shop_merchant`).
3. **KU SHOP ADMIN (`apps/admin`):** تطبيق إدارة المنصة والموافقات والمالية والتدقيق (`com.kushop.ku_shop_admin`).

## الحزم المشتركة (`packages/`)
- `core`: الثوابت، تنسيق الدينار العراقي، المحافظات العراقية، معالجة الأخطاء.
- `design_system`: الهوية البصرية (خلفية بيضاء، نص فحمي عميق، برتقالي أنيق)، خط Cairo، والسمات.
- `localization`: الترجمة العربية RTL والإنجليزية LTR والتبديل الفوري.
- `shared_models`: الكيانات ونماذج Firestore الموحدة.
- `shared_services`: مستودعات Firebase (Auth, Firestore, Storage, FCM) وواجهات الدفع والبحث.
- `shared_widgets`: المكونات المشتركة (البطاقات، حالات التحميل Skeleton، الفراغ، والأخطاء).

## نمط المعمارية
- Clean Architecture + Feature-first داخل كل تطبيق.
- إدارة الحالة: **Riverpod**.
- التوجيه: **GoRouter** مع حراسة المسارات حسب الدور (Role Guards).
- قاعدة البيانات المركزية: **Cloud Firestore Enterprise (`ku-shop-db`)** في مشروع `coral-precinct-mvc14` (`europe-west2`).
