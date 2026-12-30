# تصميم قاعدة البيانات — Cloud Firestore (`ku-shop-db`)

## المبادئ الأساسية
- جميع الطوابع الزمنية تستخدم `FieldValue.serverTimestamp()`.
- الأسعار والكميات والعمولات والإجماليات تُحسب وتُوثّق على السيرفر الموثوق فقط.
- جميع الاستعلامات تستخدم التصفح المتدرج (Pagination) والفهارس المركبة الموثقة في `backend/firestore.indexes.json`.

## المجموعات (Collections)
- `users/{uid}`: الهوية، الدور الموثق (`customer | merchant | admin | super_admin`)، الحالة (`active | suspended`).
- `customers/{uid}`: تفضيلات العميل، العنوان الافتراضي، اللغة.
- `addresses/{addressId}`: عناوين الشحن (المحافظة، المنطقة، أقرب نقطة دالة، الهاتف).
- `merchants/{merchantId}`: بيانات العمل، حالة الموافقة (`pending | approved | rejected | suspended`)، نسبة العمولة، وثائق التوثيق.
- `stores/{storeId}`: الواجهة العامة للمتجر (الاسم، الشعار، المحافظة، التقييم، ساعات العمل).
- `categories/{id}` و `brands/{id}`: التصنيفات والفئات الفرعية والماركات.
- `products/{productId}`: بيانات المنتج، السعر بالدينار العراقي، الخصم، المتغيرات (`variants`: المقاسات/الألوان/المخزون)، وحالة المراجعة (`draft | pending_review | published | rejected`).
- `carts/{uid}` و `wishlists/{uid}`: السلة والمفضلة الخاصة بكل عميل.
- `orders/{orderId}` و `order_items/{itemId}`: الطلبات مع آلة الحالة (`pending → confirmed → preparing → shipped → delivered | cancelled | refunded`).
- `reviews/{reviewId}`: تقييمات ومراجعات المشترين الموثقين.
- `coupons/{code}` و `promotions/{id}` و `banners/{id}`: الكوبونات والعروض والبانرات.
- `notifications/{id}`: إشعارات FCM وحالة القراءة.
- `support_tickets/{ticketId}`: تذاكر الدعم الفني.
- `transactions/{id}` و `commission_records/{id}` و `payout_requests/{id}`: السجلات المالية القابلة للتدقيق (قراءة فقط من التطبيقات).
- `inventory_movements/{id}`: سجل حركة المخزون.
- `admin_logs/{id}`: سجل تدقيق عمليات الإدارة.
- `platform_settings/{id}`: إعدادات المنصة والعمولة الافتراضية وأسعار الشحن.
