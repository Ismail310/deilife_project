# Deileife - Delivery & Marketplace App

**Deileife** هو تطبيق متكامل يربط بين العملاء، السائقين، والتجّار لتوفير خدمات التوصيل والبيع.

![Flutter](https://img.shields.io/badge/Flutter-3.8.1-blue?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Enabled-orange?logo=firebase)
![License](https://img.shields.io/badge/License-Private-red)

---

## نظرة عامة

تطبيق **Deileife** يوفر منصة شاملة تجمع:

- العملاء (Customers): لطلب المنتجات والطعام
- السائقين (Drivers): لتوصيل الطلبات وكسب المال
- التجار/الطباخين (Market Partners): لبيع منتجاتهم

---

## الميزات الرئيسية

### للعملاء (Customers)

- تصفح الأسواق والمطاعم القريبة
- إضافة المنتجات إلى السلة
- الدفع الإلكتروني أو عند الاستلام
- تتبع الطلب في الوقت الفعلي
- تقييم الخدمة

### للسائقين (Drivers)

- عرض الطلبات القريبة
- قبول/رفض الطلبات
- تتبع المسار على الخريطة
- إدارة الأرباح والمحفظة

### للتجار (Market Partners)

- إضافة وإدارة المنتجات
- استلام الطلبات الجديدة
- تحديث حالة الطلبات
- مشاهدة الإحصائيات والتقارير

---

## التقنيات المستخدمة

| المكون           | التقنية                                        |
|------------------|------------------------------------------------|
| Framework        | Flutter 3.8.1                                  |
| Language         | Dart                                           |
| Backend          | Firebase (Auth, Firestore, Storage, Functions) |
| Maps             | Google Maps API                                |
| Payments         | PayPal SDK, Google Play Billing                |
| Notifications    | Firebase Cloud Messaging (FCM)                 |
| State Management | Provider                                       |

---

## هيكل المشروع

```
feleife_app_project/
├── lib/
│   ├── main.dart                    # نقطة البداية
│   ├── core/                        # الملفات الأساسية
│   │   ├── constants/               # الثوابت (Colors, Strings, Firebase)
│   │   ├── theme/                   # تصميم التطبيق (Material 3)
│   │   └── utils/                   # Validators & Helpers
│   ├── models/                      # نماذج البيانات
│   │   ├── user_model.dart
│   │   ├── driver_model.dart
│   │   ├── market_model.dart
│   │   ├── product_model.dart
│   │   ├── order_model.dart
│   │   ├── wallet_model.dart
│   │   └── notification_model.dart
│   ├── services/                    # الخدمات
│   │   ├── auth_service.dart        # المصادقة
│   │   ├── firestore_service.dart   # قاعدة البيانات
│   │   ├── storage_service.dart     # التخزين
│   │   ├── maps_service.dart        # الخرائط
│   │   ├── payment_service.dart     # الدفع
│   │   └── notification_service.dart # الإشعارات
│   ├── screens/                     # الشاشات
│   │   ├── splash/                  # شاشة البداية
│   │   ├── auth/                    # التسجيل والدخول
│   │   ├── customer/                # واجهة العميل
│   │   ├── driver/                  # واجهة السائق
│   └── market/                      # واجهة التاجر
│   └── widgets/                     # المكونات القابلة لإعادة الاستخدام
└── assets/
    ├── images/                      # الصور
    └── icons/                       # الأيقونات
```

---

## تصميم التطبيق

### الألوان الأساسية

```dart
Primary Color:   #4CAF50 (أخضر فاتح)
Secondary Color: #FF9800 (برتقالي)
Background:      #FFFFFF (أبيض)
Text Primary:    #212121 (رمادي داكن)
```

### المبادئ

- Material Design 3
- دعم RTL/LTR
- Responsive Design
- تصميم مستوحى من Uber Eats + Talabat

---

## التثبيت والتشغيل

### المتطلبات الأساسية

- Flutter SDK 3.8.1 أو أحدث
- Dart SDK
- Android Studio / VS Code
- Firebase Project

### خطوات التثبيت

1. استنساخ المشروع

```bash
git clone <repository-url>
cd feleife_app_project
```

2. تثبيت المتطلبات

```bash
flutter pub get
```

3. إعداد Firebase
    - قم بإنشاء مشروع Firebase جديد
    - أضف Android/iOS apps
    - قم بتحميل ملفات التكوين:
        - `google-services.json` للـ Android
        - `GoogleService-Info.plist` للـ iOS

4. إعداد API Keys
    - افتح ملف `lib/core/constants/api_constants.dart`
    - أضف مفاتيح Google Maps API
    - أضف مفاتيح PayPal API
    - راجع قسم [تكوين API Keys](#تكوين-api-keys) أدناه

5. تشغيل التطبيق

```bash
flutter run
```

---

## تكوين API Keys

### API Keys مطلوبة

يحتوي المشروع على placeholder values للـ API Keys التالية:

### 1. Google Maps API Key

**الخطوات:**

1. اذهب إلى [Google Cloud Console](https://console.cloud.google.com/)
2. قم بإنشاء مشروع جديد أو اختر مشروعاً موجوداً
3. فعّل الـ APIs التالية:
    - Maps SDK for Android
    - Maps SDK for iOS
    - Places API
    - Directions API
    - Geocoding API

4. احصل على API Key

5. أضف المفتاح في:

```dart
// lib/core/constants/api_constants.dart
static const String googleMapsApiKey = 'YOUR_ACTUAL_KEY_HERE';
```

---

### 2. PayPal API Configuration

**الخطوات:**

1. اذهب إلى [PayPal Developer](https://developer.paypal.com/)
2. قم بإنشاء تطبيق جديد
3. احصل على:
    - Client ID
    - Secret Key

4. أضف المفاتيح في:

```dart
// lib/core/constants/api_constants.dart
static const String paypalClientId = 'YOUR_PAYPAL_CLIENT_ID';
static const String paypalSecret = 'YOUR_PAYPAL_SECRET';
static const String paypalMode = 'sandbox'; // أو 'live' للإنتاج
```

---

### 3. Firebase Cloud Messaging (FCM)

**الخطوات:**

1. اذهب إلى Firebase Console
2. Project Settings > Cloud Messaging
3. احصل على Server Key

4. أضف المفتاح في:

```dart
// lib/core/constants/api_constants.dart
static const String fcmServerKey = 'YOUR_FCM_SERVER_KEY';
```

---

## حالة التطوير

### مكتمل

#### Module 1: Auth Module (100%)

- تسجيل المستخدمين (Email/Password)
- تسجيل الدخول
- اختيار الدور (Customer/Driver/Market)
- إدارة الجلسة

#### Core Infrastructure (100%)

- هيكل المشروع
- Models (جميع النماذج)
- Services (Auth, Firestore)
- Theme & Colors
- Constants & Strings

---

### قيد التطوير

#### Module 2: Customer Module (0%)

- الصفحة الرئيسية
- عرض الأسواق
- سلة التسوق
- الدفع

#### Module 3: Market Module (0%)

- لوحة التحكم
- إدارة المنتجات
- إدارة الطلبات

#### Module 4: Driver Module (0%)

- عرض الطلبات
- قبول الطلبات
- تتبع المسار

---

### لم يبدأ

#### Module 5: Maps & Tracking (0%)

- تكامل Google Maps
- تحديد الموقع
- تتبع السائق

#### Module 6: Payment Integration (0%)

- PayPal
- Google Play Billing

#### Module 7: Wallet System (0%)

- المحفظة
- سجل المعاملات

#### Module 8: Notifications (0%)

- FCM Integration
- إشعارات الطلبات

#### Module 9: Analytics (0%)

- الإحصائيات
- التقارير

---

## قاعدة البيانات (Firestore)

### Collections

#### users

- uid, name, email, phone, role, photoURL, createdAt, isActive

#### drivers

- uid, userId, carModel, carColor, plateNumber, licenseNumber, isVerified, isAvailable, rating,
  totalDeliveries, currentLocation

#### markets

- uid, userId, name, category, description, location, address, phone, logoURL, coverURL, rating,
  isVerified, isOpen, openingHours

#### products

- productId, marketId, name, description, price, discount, finalPrice, imageURL, category, stock,
  isAvailable

#### orders

- orderId, customerId, driverId, marketId, items[], subtotal, deliveryFee, total, status,
  pickupLocation, deliveryLocation, paymentMethod, paymentStatus

#### wallets

- uid, balance, currency, transactions[] (subcollection)

#### notifications

- notificationId, userId, title, body, type, data, isRead, createdAt

---

## ملاحظات مهمة

### API Keys

- لا تشارك API Keys في Git
- استخدم `.gitignore` لحماية المفاتيح
- للإنتاج: استخدم Environment Variables

### خطة التطوير

البناء يتم وفق منهجية **MDE (Model Driven Engineering)**:

1. تخطيط الوحدة
2. تنفيذ الوحدة
3. مراجعة الوحدة
4. دمج الوحدة
5. اختبار الوحدة

---

## الدعم والتواصل

للأسئلة والاستفسارات:

- Email: [project-owner-email]
- Support: [support-channel]

---

## الترخيص

هذا المشروع خاص ولا يسمح باستخدامه دون إذن من صاحب المشروع.

---

## شكر وتقدير

تم بناء هذا المشروع باستخدام:

- Flutter Framework
- Firebase Services
- Google Maps Platform
- PayPal API

---

Built with ❤️ by Deileife-Builder-1 (AI Agent)

Last Updated: November 7, 2025
