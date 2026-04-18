# ⚡ دليل سريع - اختبار Driver Module

## 📝 الخطوات السريعة (5 دقائق):

### 1️⃣ **تحديث قواعد Firestore**

```
Firebase Console → Firestore → Rules
انسخ من: firestore_updated.rules
اضغط: Publish
```

---

### 2️⃣ **إنشاء Wallet للسائق**

```
Firestore → wallets → [إضافة مستند]

Document ID: [نفس uid السائق]
{
  "uid": "abc123",
  "balance": 0,
  "currency": "SAR",
  "createdAt": [timestamp]
}

Subcollection: transactions (اتركها فارغة)
```

---

### 3️⃣ **إنشاء طلب توصيل**

```
Firestore → orders → [إضافة مستند]

الحقول المهمة:
✅ status: "pending"
✅ driverId: null
✅ deliveryFee: 15.00
✅ pickupAddress: "مطعم ABC"
✅ deliveryAddress: "شارع XYZ"

GeoPoint (اختياري للآن):
pickupLocation:
  - Type: geopoint
  - latitude: 24.7136
  - longitude: 46.6753

deliveryLocation:
  - Type: geopoint  
  - latitude: 24.7200
  - longitude: 46.6800

items (Array):
[
  {
    "name": "برجر",
    "quantity": 2,
    "price": 25
  }
]

Timestamps:
createdAt: [اختر timestamp → Now]
```

**💡 نسخ سريع:** راجع `sample_data_for_firestore.json`

---

### 4️⃣ **الاختبار في التطبيق**

```bash
flutter run
```

**في التطبيق:**
1. سجل دخول كسائق
2. اضغط على Switch → Online
3. سترى الطلب في القائمة
4. اضغط "قبول"
5. اتبع المراحل:
   - ✅ استلمت الطلب
   - ✅ في الطريق
   - ✅ تم التسليم
6. افتح المحفظة → سترى +15 ر.س

---

### 5️⃣ **إضافة Google Maps (اختياري)**

**الحصول على API Key:**
```
https://console.cloud.google.com/
→ APIs & Services → Library
→ Enable: Maps SDK for Android
→ Credentials → Create API Key
```

**إضافة للـ Android:**
```xml
android/app/src/main/AndroidManifest.xml

<application>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_KEY_HERE"/>
</application>
```

**إضافة لـ Constants:**
```dart
lib/core/constants/api_constants.dart

static const String googleMapsApiKey = 'YOUR_KEY_HERE';
```

```bash
flutter clean
flutter run
```

---

## 🎯 النتيجة المتوقعة:

✅ الطلبات تظهر في القائمة  
✅ يمكنك قبول الطلبات  
✅ تتبع حالة التوصيل  
✅ الأرباح تضاف للمحفظة  
✅ (مع Maps) الخريطة تظهر

---

## 🐛 المشاكل الشائعة:

**"لا توجد طلبات":**
- تأكد: `status: "pending"` و `driverId: null`
- تأكد أنك Online

**"خطأ في القراءة":**
- تحقق من قواعد Firestore
- انتظر دقيقة بعد النشر

**"الخريطة فارغة":**
- طبيعي بدون Maps API Key

---

**📖 للتفاصيل الكاملة:** راجع `TESTING_DRIVER_MODULE.md`
