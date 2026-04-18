# 🔑 دليل إعداد API Keys - Deileife App

هذا الملف يحتوي على تعليمات مفصلة لإعداد جميع مفاتيح API المطلوبة لتشغيل تطبيق Deileife.

---

## 📋 جدول المحتويات

1. [Google Maps API](#1-google-maps-api)
2. [PayPal API](#2-paypal-api)
3. [Firebase Cloud Messaging](#3-firebase-cloud-messaging-fcm)
4. [ملف التحقق من الإعداد](#-ملف-التحقق-من-الإعداد)

---

## 1. Google Maps API

### ⚙️ الخطوات التفصيلية

#### الخطوة 1: إنشاء مشروع Google Cloud

1. اذهب إلى [Google Cloud Console](https://console.cloud.google.com/)
2. اضغط على **Select a project** في الأعلى
3. اضغط على **NEW PROJECT**
4. أدخل اسم المشروع: `Deileife`
5. اضغط على **Create**

#### الخطوة 2: تفعيل APIs المطلوبة

1. في القائمة الجانبية، اذهب إلى **APIs & Services** > **Library**
2. ابحث وفعّل الـ APIs التالية:
    - **Maps SDK for Android**
    - **Maps SDK for iOS**
    - **Places API**
    - **Directions API**
    - **Geocoding API**
    - **Distance Matrix API** (اختياري)

#### الخطوة 3: إنشاء API Key

1. اذهب إلى **APIs & Services** > **Credentials**
2. اضغط على **+ CREATE CREDENTIALS**
3. اختر **API key**
4. سيتم إنشاء المفتاح - انسخه

#### الخطوة 4: تقييد API Key (مهم للأمان)

1. اضغط على **Edit API key** بجانب المفتاح الذي أنشأته
2. في قسم **API restrictions**:
    - اختر **Restrict key**
    - حدد جميع الـ APIs التي فعلتها في الخطوة 2
3. في قسم **Application restrictions**:
    - للـ Android: اختر **Android apps** وأضف package name
    - للـ iOS: اختر **iOS apps** وأضف bundle ID
4. اضغط على **Save**

#### الخطوة 5: إضافة المفتاح للتطبيق

**أ) في ملف Dart:**

افتح `lib/core/constants/api_constants.dart` وغيّر السطر:

```dart
static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY_HERE';
```

إلى:

```dart
static const String googleMapsApiKey = 'AIzaSy...'; // مفتاحك الفعلي
```

**ب) في Android:**

افتح `android/app/src/main/AndroidManifest.xml` وأضف داخل `<application>`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSy..."/> <!-- مفتاحك الفعلي -->
```

**ج) في iOS:**

افتح `ios/Runner/AppDelegate.swift` وأضف في `application(_:didFinishLaunchingWithOptions:)`:

```swift
import GoogleMaps

// في داخل الـ function
GMSServices.provideAPIKey("AIzaSy...") // مفتاحك الفعلي
```

---

## 2. PayPal API

### ⚙️ الخطوات التفصيلية

#### الخطوة 1: إنشاء حساب PayPal Developer

1. اذهب إلى [PayPal Developer](https://developer.paypal.com/)
2. سجّل الدخول أو أنشئ حساباً جديداً

#### الخطوة 2: إنشاء تطبيق PayPal

1. اذهب إلى **Dashboard** > **My Apps & Credentials**
2. اضغط على **Create App**
3. أدخل اسم التطبيق: `Deileife App`
4. اختر **Merchant** كنوع التطبيق
5. اضغط على **Create App**

#### الخطوة 3: الحصول على Credentials

في صفحة التطبيق ستجد:

**Sandbox Credentials** (للتطوير):

- Client ID
- Secret

**Live Credentials** (للإنتاج):

- Client ID
- Secret

#### الخطوة 4: إضافة Credentials للتطبيق

افتح `lib/core/constants/api_constants.dart` وغيّر الأسطر:

```dart
// للتطوير (Sandbox)
static const String paypalClientId = 'YOUR_PAYPAL_CLIENT_ID_HERE';
static const String paypalSecret = 'YOUR_PAYPAL_SECRET_HERE';
static const String paypalMode = 'sandbox';

// للإنتاج (Live) - غيّر إلى:
// static const String paypalMode = 'live';
```

إلى:

```dart
static const String paypalClientId = 'AZv7X...'; // Client ID الفعلي
static const String paypalSecret = 'EPg2Q...'; // Secret الفعلي
static const String paypalMode = 'sandbox'; // أو 'live' عند النشر
```

### 💡 ملاحظات مهمة

- استخدم **Sandbox** للتطوير والاختبار
- استخدم **Live** فقط عند النشر النهائي
- **لا تشارك Secret Key** أبداً في الكود العام
- استخدم Environment Variables للإنتاج

---

## 3. Firebase Cloud Messaging (FCM)

### ⚙️ الخطوات التفصيلية

#### الخطوة 1: إنشاء مشروع Firebase

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. اضغط على **Add project**
3. أدخل اسم المشروع: `Deileife`
4. اتبع خطوات الإعداد

#### الخطوة 2: إضافة Android App

1. في Project Overview، اضغط على أيقونة **Android**
2. أدخل package name: `com.example.feleife_app_project` (أو اسمك)
3. اضغط على **Register app**
4. حمّل ملف `google-services.json`
5. ضع الملف في: `android/app/`

#### الخطوة 3: إضافة iOS App

1. في Project Overview، اضغط على أيقونة **iOS**
2. أدخل bundle ID
3. اضغط على **Register app**
4. حمّل ملف `GoogleService-Info.plist`
5. ضع الملف في: `ios/Runner/`

#### الخطوة 4: تفعيل Cloud Messaging

1. في Firebase Console، اذهب إلى **Project Settings** (⚙️)
2. اختر تبويب **Cloud Messaging**
3. انسخ **Server key**

#### الخطوة 5: إضافة FCM Server Key

افتح `lib/core/constants/api_constants.dart` وغيّر:

```dart
static const String fcmServerKey = 'YOUR_FCM_SERVER_KEY_HERE';
```

إلى:

```dart
static const String fcmServerKey = 'AAAA...'; // مفتاح FCM الفعلي
```

---

## ✅ ملف التحقق من الإعداد

بعد إضافة جميع المفاتيح، تأكد من أن ملف `api_constants.dart` يبدو كالتالي:

```dart
class ApiConstants {
  ApiConstants._();

  // Google Maps - يجب أن لا يكون القيمة الافتراضية
  static const String googleMapsApiKey = 'AIzaSy...'; // ✅ مُعدّل
  
  // PayPal - يجب أن لا يكون القيمة الافتراضية
  static const String paypalClientId = 'AZv7X...'; // ✅ مُعدّل
  static const String paypalSecret = 'EPg2Q...'; // ✅ مُعدّل
  static const String paypalMode = 'sandbox'; // ✅ صحيح
  
  // FCM - يجب أن لا يكون القيمة الافتراضية
  static const String fcmServerKey = 'AAAA...'; // ✅ مُعدّل
}
```

### 🧪 التحقق البرمجي

في التطبيق، يمكنك التحقق من إعداد المفاتيح:

```dart
import 'package:feleife_app_project/core/constants/api_constants.dart';

void checkApiKeysSetup() {
  print('Google Maps configured: ${ApiConstants.isGoogleMapsConfigured}');
  print('PayPal configured: ${ApiConstants.isPayPalConfigured}');
  print('FCM configured: ${ApiConstants.isFCMConfigured}');
}
```

---

## 🔒 أمان API Keys

### ⚠️ قواعد مهمة

1. **لا تشارك المفاتيح في Git:**
   ```gitignore
   # أضف في .gitignore
   lib/core/constants/api_constants.dart
   ```

2. **استخدم Environment Variables للإنتاج:**
   ```dart
   // بدلاً من hardcoding
   static String get googleMapsApiKey => 
       const String.fromEnvironment('GOOGLE_MAPS_KEY');
   ```

3. **قيّد استخدام المفاتيح:**
    - Google Maps: قيّد بـ package name/bundle ID
    - PayPal: استخدم Webhook للتحقق
    - FCM: قيّد الوصول في Firebase Console

4. **راقب الاستخدام:**
    - تابع استخدام APIs في Google Cloud Console
    - تحقق من المعاملات في PayPal Dashboard
    - راقب الرسائل في Firebase Console

---

## 📞 الدعم

إذا واجهت مشاكل في الإعداد:

1. تحقق من [Google Maps Documentation](https://developers.google.com/maps/documentation)
2. راجع [PayPal Developer Docs](https://developer.paypal.com/docs/)
3. اطلع على [Firebase Documentation](https://firebase.google.com/docs)

---

## 📝 ملاحظات إضافية

### للتطوير المحلي:

- استخدم Sandbox/Test mode لجميع الخدمات
- لا تقلق من التكاليف في مرحلة التطوير

### قبل النشر:

- ✅ غيّر PayPal إلى Live mode
- ✅ قيّد جميع API Keys
- ✅ فعّل Billing في Google Cloud (إن لزم)
- ✅ راجع Firebase Quotas

---

**آخر تحديث:** 7 نوفمبر 2025
