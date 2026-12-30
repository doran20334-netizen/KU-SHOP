# واجهات الخادم والوظائف الموثوقة — KU SHOP API

## نقاط النهاية / الوظائف السحابية المخططة (المرحلة 8)
- `createOrder`: التحقق من توفر المخزون وحساب الأسعار والكوبون والعمولة على السيرفر وإنشاء الطلب ذرياً (Atomic Transaction).
- `updateOrderStatus`: تطبيق آلة حالة الطلب والتحقق من صلاحية الدور وتحديث `inventory_movements` وإرسال إشعار FCM.
- `approveMerchant` / `rejectMerchant`: ترقية حساب التاجر وتفعيل متجره وتسجيل العملية في `admin_logs`.
- `moderateProduct`: اعتماد أو رفض المنتجات من قبل الإدارة.
- `requestPayout` / `processPayout`: إدارة طلبات سحب أرباح التجار وتسجيل `transactions` و `commission_records`.
- `setUserRole`: تعيين الأدوار الإدارية بشكل موثق من السيرفر فقط.
