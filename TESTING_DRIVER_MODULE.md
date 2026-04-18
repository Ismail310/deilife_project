# 🧪 دليل تجربة Driver Module - خطوة بخطوة

**التاريخ:** نوفمبر 11، 2025

---

## 📋 المتطلبات الأساسية

### ✅ قبل البدء:

1. ✅ حساب سائق جديد (بعد الإصلاحات)
2. ✅ `isVerified = true` في Firestore
3. ✅ قواعد Firestore محدثة
4. ⏳ Google Maps API Key (اختياري للآن)

---

## 1️⃣ **تحديث قواعد Firestore**

### الخطوات:

```
1. اذهب إلى Firebase Console
2. Firestore Database → Rules
3. انسخ القواعد من الملف: firestore_updated.rules
4. اضغط "Publish"
```

**القواعد الجديدة تتضمن:**
```javascript
// طلبات التوصيل
match /orders/{orderId} {
  allow read, write: if request.auth != null;
}

// طلبات نقل الأشخاص
match /ride_requests/{rideId} {
  allow read, write: if request.auth != null;
}
```

---

## 2️⃣ **إنشاء Wallet للسائق**

### في Firestore Console:

```
Collection: wallets
Document ID: [نفس uid السائق]

Data:
{
  "uid": "abc123",              // نفس السائق uid
  "balance": 0,
  "currency": "SAR",
  "createdAt": [Timestamp - Now]
}

ثم أنشئ Subcollection:
Collection: transactions
(اتركها فارغة حالياً)
```

---

## 3️⃣ **إنشاء طلب توصيل تجريبي (Order)**

### في Firestore Console:

```
Collection: orders
Document ID: [Auto-ID أو order_test_001]

Data:
{
  "orderId": "order_test_001",
  "customerId": "customer_123",
  "driverId": null,                    // ← مهم! null = متاح
  "marketId": "market_001",
  "status": "pending",                 // ← مهم! pending
  
  "items": [
    {
      "productId": "prod1",
      "name": "برجر دجاج",
      "quantity": 2,
      "price": 25.00
    },
    {
      "productId": "prod2",
      "name": "بطاطس مقلية",
      "quantity": 1,
      "price": 10.00
    }
  ],
  
  "subtotal": 60.00,
  "deliveryFee": 15.00,
  "total": 75.00,
  
  "pickupLocation": {
    "_latitude": 24.7136,
    "_longitude": 46.6753
  },
  "deliveryLocation": {
    "_latitude": 24.7200,
    "_longitude": 46.6800
  },
  
  "pickupAddress": "مطعم البيك - شارع العليا، الرياض",
  "deliveryAddress": "برج الفيصلية - شارع الملك فهد، الرياض",
  
  "customerNotes": "من فضلك اتصل عند الوصول",
  "paymentMethod": "cash",
  "paymentStatus": "pending",
  
  "createdAt": [Timestamp - Now],
  "acceptedAt": null,
  "deliveredAt": null
}
```

**💡 نصيحة:** انسخ والصق في Firestore Console، وغيّر الـ GeoPoint:
- `_latitude` و `_longitude` → اختر نوع "geopoint" من القائمة

---

## 4️⃣ **إنشاء طلب نقل شخص تجريبي (Ride Request)**

### في Firestore Console:

```
Collection: ride_requests
Document ID: [Auto-ID أو ride_test_001]

Data:
{
  "rideId": "ride_test_001",
  "customerId": "customer_456",
  "driverId": null,                    // ← مهم! null = متاح
  "status": "pending",                 // ← مهم! pending
  
  "pickupLocation": {
    "_latitude": 24.7136,
    "_longitude": 46.6753
  },
  "destinationLocation": {
    "_latitude": 24.7400,
    "_longitude": 46.7200
  },
  
  "pickupAddress": "مطار الملك خالد الدولي، الرياض",
  "destinationAddress": "برج المملكة، الرياض",
  
  "estimatedPrice": 45.00,
  "finalPrice": null,
  "distance": 15.5,              // كم
  "estimatedDuration": 25,       // دقيقة
  
  "paymentMethod": "cash",
  "paymentStatus": "pending",
  "customerNotes": "أمتعة كبيرة",
  
  "createdAt": [Timestamp - Now],
  "acceptedAt": null,
  "startedAt": null,
  "completedAt": null
}
```

---

## 5️⃣ **كيفية اختبار التطبيق الآن**

### **الخطوة 1: افتح التطبيق كسائق**

```bash
flutter run
```

### **الخطوة 2: تسجيل الدخول**
- سجل دخول بحساب السائق
- سيتم توجيهك لـ DriverHomeScreen

### **الخطوة 3: تفعيل Online**
- اضغط على Switch "متصل الآن"
- ستتحول الحالة إلى Online (أخضر)

### **الخطوة 4: مشاهدة الطلبات**

**في تبويب "طلبات التوصيل":**
- ✅ سيظهر الطلب التجريبي
- ✅ ستشاهد:
  - رقم الطلب: `#order_te`
  - عدد المنتجات: `2 منتج`
  - موقع الاستلام: `مطعم البيك...`
  - موقع التسليم: `برج الفيصلية...`
  - أجرة التوصيل: `15.00 ر.س`
  - زر "قبول" وزر "رفض"

**في تبويب "طلبات النقل":**
- ✅ سيظهر طلب النقل التجريبي
- ✅ ستشاهد:
  - من: `مطار الملك خالد...`
  - إلى: `برج المملكة...`
  - المسافة: `15.5 كم`
  - السعر: `45.00 ر.س`

---

## 6️⃣ **تجربة قبول طلب توصيل**

### **الخطوة 1: اضغط "قبول" على الطلب**

**ماذا سيحدث:**
```
1. رسالة: "تم قبول الطلب بنجاح!"
2. الانتقال إلى DriverActiveTripScreen
3. في Firestore:
   orders/order_test_001:
   ├─ driverId: [your uid]
   ├─ status: "accepted"
   └─ acceptedAt: [timestamp]
```

### **الخطوة 2: في شاشة التوصيل النشط**

**ستشاهد:**

1. **منطقة الخريطة** (Placeholder حالياً):
   ```
   📍 الخريطة ستظهر هنا
   (تحتاج Google Maps API Key)
   ```

2. **مراحل التوصيل** (Progress Indicator):
   ```
   ✓ تم القبول → 📦 تم الاستلام → 🚚 جاري التوصيل → ✓✓ تم التسليم
   ```

3. **تفاصيل الموقع**:
   ```
   🏪 موقع الاستلام: مطعم البيك...
   📍 موقع التسليم: برج الفيصلية...
   ```

4. **محتويات الطلب**:
   ```
   2x برجر دجاج       50.00 ر.س
   1x بطاطس مقلية     10.00 ر.س
   ─────────────────────────────
   أجرة التوصيل        15.00 ر.س
   ```

5. **معلومات العميل**:
   ```
   👤 عميل Deileife
   📞 +966 XXX XXX XXX
   💬 ملاحظة: من فضلك اتصل عند الوصول
   ```

### **الخطوة 3: إتمام التوصيل**

**اضغط الأزرار بالترتيب:**

1. **"وصلت للمتجر - استلمت الطلب"**
   ```
   ✅ status → "picked_up"
   ✅ المؤشر ينتقل للمرحلة 2
   ```

2. **"في الطريق للعميل"**
   ```
   ✅ status → "delivering"
   ✅ المؤشر ينتقل للمرحلة 3
   ```

3. **"تم التسليم للعميل"**
   ```
   ✅ status → "delivered"
   ✅ deliveredAt → timestamp
   ✅ المحفظة: +15.00 ر.س
   ✅ totalDeliveries: +1
   ✅ رسالة نجاح
   ✅ العودة للـ Home بعد ثانيتين
   ```

---

## 7️⃣ **مشاهدة المحفظة**

### افتح DriverWalletScreen:

```
Drawer → المحفظة
```

**ستشاهد:**

1. **الرصيد الحالي**:
   ```
   💰 15.00 ر.س
   ```

2. **أرباح اليوم**:
   ```
   📅 اليوم: 15.00 ر.س
   📊 1 توصيلة
   ```

3. **سجل المعاملات**:
   ```
   ➕ أرباح توصيل     +15.00 ر.س
      اليوم 14:30
   ```

---

## 8️⃣ **إضافة Google Maps API Key**

### الخطوات:

#### أ) الحصول على API Key:

```
1. اذهب إلى: https://console.cloud.google.com/
2. أنشئ مشروع جديد (أو اختر موجود)
3. APIs & Services → Library
4. فعّل:
   ✅ Maps SDK for Android
   ✅ Maps SDK for iOS
   ✅ Places API
   ✅ Directions API
   ✅ Geocoding API
5. Credentials → Create Credentials → API Key
6. انسخ الـ Key
```

#### ب) إضافة الـ Key للتطبيق:

**Android (`android/app/src/main/AndroidManifest.xml`):**

```xml
<application>
    ...
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_GOOGLE_MAPS_API_KEY_HERE"/>
</application>
```

**iOS (`ios/Runner/AppDelegate.swift`):**

```swift
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

**lib/core/constants/api_constants.dart:**

```dart
static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY_HERE';
```

#### ج) تشغيل التطبيق مرة أخرى:

```bash
flutter clean
flutter pub get
flutter run
```

---

## 9️⃣ **ماذا سيحدث بعد إضافة Maps API**

### في DriverActiveTripScreen:

**قبل (حالياً):**
```
┌─────────────────────────┐
│  🗺️ الخريطة ستظهر هنا   │
│  (تحتاج Google Maps)    │
└─────────────────────────┘
```

**بعد:**
```
┌─────────────────────────┐
│  🗺️ خريطة حقيقية        │
│  📍 موقع الاستلام       │
│  📍 موقع التسليم        │
│  🚗 موقع السائق (أنت)   │
│  ━━ المسار بينهم        │
└─────────────────────────┘
```

**الميزات:**
- ✅ عرض الموقعين على الخريطة
- ✅ رسم المسار
- ✅ تحديث موقع السائق لحظياً
- ✅ زر التنقل يفتح Google Maps

---

## 🔟 **سيناريو كامل للتجربة**

### **السيناريو 1: طلب توصيل**

```
1. سجل دخول كسائق
2. Online
3. سترى طلب "مطعم البيك → برج الفيصلية"
4. اضغط "قبول"
5. في شاشة التوصيل:
   - اضغط "استلمت الطلب"
   - اضغط "في الطريق"
   - اضغط "تم التسليم"
6. افتح المحفظة
7. ✅ سترى +15 ر.س
```

### **السيناريو 2: إنشاء عدة طلبات**

**في Firestore، أنشئ 5 طلبات:**

```javascript
// طلب 1: بيتزا
pickupAddress: "بيتزا هت - حي الملقا"
deliveryAddress: "شارع التخصصي"
deliveryFee: 12.00

// طلب 2: شاورما
pickupAddress: "مطعم الريم - حي العليا"
deliveryAddress: "حي النخيل"
deliveryFee: 18.00

// طلب 3: سوشي
pickupAddress: "مطعم كوبي - طريق الملك فهد"
deliveryAddress: "برج رافال"
deliveryFee: 25.00
```

**ثم في التطبيق:**
- سترى 3 طلبات في القائمة
- اقبل أياً منهم
- أكمله
- كرر العملية
- راقب أرباحك ترتفع!

---

## 1️⃣1️⃣ **استكشاف الأخطاء**

### **"لا توجد طلبات متاحة":**

**الحل:**
```
1. تحقق من Firestore:
   orders → status: "pending"
   orders → driverId: null

2. تحقق من أنك Online في التطبيق

3. تحقق من قواعد Firestore
```

### **"خطأ في قراءة الطلبات":**

**الحل:**
```
1. Firebase Console → Firestore → Rules
2. تأكد من نشر القواعد الجديدة
3. انتظر دقيقة ثم حاول مرة أخرى
```

### **"الخريطة لا تظهر":**

**طبيعي!**
- تحتاج Google Maps API Key
- راجع القسم 8️⃣ أعلاه

---

## 1️⃣2️⃣ **ملخص Collections المطلوبة**

```
Firebase Firestore Structure:

📦 users
   └─ [driver_uid]

📦 drivers
   └─ [driver_uid] ← isVerified: true

📦 wallets
   └─ [driver_uid]
       └─ transactions/

📦 orders
   ├─ order_test_001
   ├─ order_test_002
   └─ order_test_003

📦 ride_requests
   ├─ ride_test_001
   └─ ride_test_002
```

---

## 🎯 **نتيجة التجربة**

بعد اتباع هذا الدليل، ستكون قادراً على:

✅ رؤية طلبات التوصيل في التطبيق  
✅ قبول الطلبات  
✅ تتبع حالة التوصيل  
✅ إتمام التوصيل  
✅ رؤية الأرباح في المحفظة  
✅ رؤية سجل المعاملات  
✅ تجربة طلبات النقل (نفس الطريقة)  
✅ (اختياري) رؤية الطلبات على الخريطة

---

**Built with ❤️ for testing Driver Module**

**Status:** 🧪 Ready for Complete Testing  
**Next:** Add real Google Maps integration
