# 🗺️ دليل إضافة Google Maps API

**التاريخ:** نوفمبر 11، 2025

---

## ✅ الكود جاهز - تحتاج فقط API Key!

التطبيق الآن يحتوي على:
- ✅ Google Maps integration في DriverActiveTripScreen
- ✅ Google Maps integration في DriverActiveRideScreen
- ✅ عرض Markers (نقاط البداية والنهاية)
- ✅ Auto-zoom للمواقع
- ✅ My Location button
- ✅ Placeholder عند عدم وجود API Key

**فقط تحتاج إضافة API Key!**

---

## 📋 الخطوات (10 دقائق):

### **الخطوة 1: الحصول على Google Maps API Key**

#### أ) اذهب إلى Google Cloud Console:

```
https://console.cloud.google.com/
```

#### ب) أنشئ مشروع جديد أو اختر موجود:

```
1. في الأعلى → اختر/أنشئ Project
2. اسم المشروع: Deileife App
3. Create
```

#### ج) فعّل الـ APIs المطلوبة:

```
1. من القائمة اليسرى:
   APIs & Services → Library

2. ابحث وفعّل:
   ✅ Maps SDK for Android
   ✅ Maps SDK for iOS (إذا تريد iOS)
   ✅ Places API (للبحث)
   ✅ Directions API (للمسارات)
   ✅ Geocoding API (تحويل إحداثيات لعناوين)

3. لكل واحد:
   - اضغط عليه
   - Enable
```

#### د) احصل على API Key:

```
1. APIs & Services → Credentials

2. Create Credentials → API Key

3. سيظهر API Key مثل:
   AIzaSyBXXXXXXXXXXXXXXXXXXXXXXXXXXXX

4. انسخه!

5. (اختياري) اضغط "Restrict Key":
   - Application restrictions:
     └─ Android apps
         Add package: com.example.feleife_app_project
   
   - API restrictions:
     └─ Restrict key
         Select APIs:
         ✅ Maps SDK for Android
         ✅ Places API
         ✅ Directions API
```

---

### **الخطوة 2: إضافة API Key للـ Android**

#### أ) افتح ملف AndroidManifest.xml:

```
android/app/src/main/AndroidManifest.xml
```

#### ب) أضف API Key داخل `<application>`:

```xml
<manifest ...>
    <application
        android:name=".Application"
        android:label="feleife_app_project"
        android:icon="@mipmap/ic_launcher">
        
        <!-- أضف هذا السطر: -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="AIzaSyBXXXXXXXXXXXXXXXXXXXXXXXXXXXX"/>
        <!-- استبدل بالـ API Key الخاص بك -->
        
        <activity
            android:name=".MainActivity"
            ...>
        </activity>
    </application>
</manifest>
```

**⚠️ مهم:** استبدل `AIzaSyBXXXXX...` بالـ API Key الحقيقي!

---

### **الخطوة 3: إضافة Permissions**

في نفس ملف `AndroidManifest.xml`، أضف قبل `<application>`:

```xml
<manifest ...>
    
    <!-- أضف هذه الـ Permissions: -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    
    <application ...>
        ...
    </application>
</manifest>
```

---

### **الخطوة 4: تشغيل التطبيق**

```bash
# نظف المشروع
flutter clean

# احصل على الـ packages
flutter pub get

# شغل التطبيق
flutter run
```

---

## 🧪 اختبار الخريطة:

### **بدون GeoPoint في Firestore:**

```
سترى:
┌──────────────────────┐
│ 🗺️ الخريطة ستظهر   │
│    هنا               │
│ (تحتاج GeoPoint)    │
└──────────────────────┘
```

### **مع GeoPoint في Firestore:**

#### أ) أضف GeoPoint للطلب:

```
Firebase Console → orders → order_test_001

Add field:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
pickupLocation
Type: geopoint
Latitude:  24.7136
Longitude: 46.6753

Add field:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
deliveryLocation
Type: geopoint
Latitude:  24.7200
Longitude: 46.6800
```

#### ب) أعد تشغيل التطبيق:

```bash
flutter run
```

#### ج) اقبل الطلب:

```
✅ سترى خريطة حقيقية!
✅ علامة خضراء (المتجر)
✅ علامة حمراء (العميل)
✅ الخريطة تتحرك تلقائياً لتشمل الموقعين
✅ زر "My Location"
```

---

## 📸 كيف ستظهر الخريطة:

### **في DriverActiveTripScreen (طلبات التوصيل):**

```
┌─────────────────────────────────┐
│   🗺️ خريطة Google Maps         │
│                                 │
│   🟢 المتجر                     │
│        (موقع الاستلام)          │
│                                 │
│   🚗 أنت                        │
│        (موقعك الحالي)           │
│                                 │
│   🔴 العميل                     │
│        (موقع التسليم)           │
│                                 │
│   [📍 My Location]              │
└─────────────────────────────────┘
```

### **في DriverActiveRideScreen (طلبات النقل):**

```
┌─────────────────────────────────┐
│   🗺️ خريطة Google Maps         │
│                                 │
│   🟢 نقطة الانطلاق              │
│        (مكان الراكب)            │
│                                 │
│   🚗 أنت                        │
│        (موقعك الحالي)           │
│                                 │
│   🔴 الوجهة                     │
│        (المكان المطلوب)         │
│                                 │
│   [📍 My Location]              │
└─────────────────────────────────┘
```

---

## 🔮 الميزات المستقبلية (بعد إضافة API Key):

### **يمكن إضافتها لاحقاً:**

1. **رسم المسار:**
   - استخدام Directions API
   - رسم خط بين الموقعين

2. **تتبع السائق Live:**
   - تحديث موقع السائق كل 5-10 ثواني
   - عرضه على الخريطة

3. **حساب المسافة والوقت:**
   - Distance Matrix API
   - ETA (Estimated Time of Arrival)

4. **Traffic (الزحام):**
   - عرض حالة الطرق
   - اقتراح مسار بديل

---

## ⚠️ ملاحظات مهمة:

### **1. API Key Security:**

```
❌ لا تشارك API Key في Git:

.gitignore:
**/android/app/src/main/AndroidManifest.xml
```

**البديل الآمن:** استخدم environment variables أو Firebase Remote Config

### **2. Billing:**

```
⚠️ Google Maps APIs ليست مجانية 100%!

مجاني:
- أول $200 شهرياً
- ~28,000 Map load مجاناً

بعد ذلك:
- $7 لكل 1000 map load
```

**للتطوير:**
- ضع Restrictions على الـ Key
- راقب Usage في Console

### **3. iOS (إذا تريد):**

**أضف في `ios/Runner/AppDelegate.swift`:**

```swift
import UIKit
import Flutter
import GoogleMaps  // ← أضف هذا

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // أضف هذا السطر:
    GMSServices.provideAPIKey("AIzaSyBXXXXXXXXXXXXXXXXXXXXXXXXXXXX")
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

**وفي `ios/Runner/Info.plist`:**

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>نحتاج موقعك لعرض الطلبات القريبة منك</string>

<key>NSLocationAlwaysUsageDescription</key>
<string>نحتاج موقعك لتتبع التوصيلات</string>
```

---

## 🎯 بعد إضافة API Key:

### **ما سيعمل:**

```
✅ الخريطة تظهر في شاشة التوصيل
✅ علامات المواقع تظهر
✅ Auto-zoom للمواقع
✅ My Location button
✅ Zoom in/out
✅ تحريك الخريطة
```

### **ما يحتاج تطوير إضافي:**

```
⏳ رسم المسار بين الموقعين
⏳ تتبع موقع السائق Live
⏳ حساب ETA
⏳ اقتراح أفضل مسار
```

---

## 🧪 اختبار سريع:

### **بعد إضافة API Key:**

```
1. flutter clean && flutter pub get
2. flutter run
3. سجل دخول كسائق
4. أضف GeoPoint للطلب في Firestore
5. اقبل الطلب
6. ✅ سترى الخريطة الحقيقية!
```

---

## 📞 استكشاف الأخطاء:

### **الخريطة لا تظهر:**

```
1. تحقق من AndroidManifest.xml:
   ✅ API Key موجود؟
   ✅ داخل <application>؟

2. تحقق من Google Cloud Console:
   ✅ APIs مفعلة؟
   ✅ Billing مفعل؟ (مطلوب حتى للـ free tier)

3. تحقق من Console logs:
   ابحث عن أخطاء Maps
```

### **"Authorization failure":**

```
الحل:
1. Cloud Console → Credentials
2. اختر API Key
3. Edit
4. Application restrictions:
   - Android apps
   - Add: com.example.feleife_app_project
   - SHA-1: (احصل عليه من keytool)
```

---

**Built with ❤️ for Google Maps Integration**

**Status:** ✅ Code Ready - Need API Key  
**Effort:** 10 minutes  
**Cost:** Free up to $200/month
