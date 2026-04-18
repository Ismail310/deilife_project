# 🧪 دليل الاختبار السريع - Module 1

**التاريخ:** 7 نوفمبر 2025

---

## ⚠️ قبل البدء

### 1. إعداد Firebase Console

#### أ) قواعد Firestore:

```
Firebase Console → Firestore Database → Rules
```

انسخ المحتوى من ملف `firestore.rules` والصقه، ثم اضغط **Publish**

#### ب) قواعد Storage:

```
Firebase Console → Storage → Rules
```

انسخ المحتوى من ملف `storage.rules` والصقه، ثم اضغط **Publish**

⚠️ **بدون هذه الخطوة، سيفشل التسجيل!**

---

## 🚀 تشغيل التطبيق

```bash
flutter run
```

---

## 📋 سيناريوهات الاختبار

### ✅ **السيناريو 1: تسجيل عميل عادي**

1. افتح التطبيق
2. اجتاز Onboarding (3 صفحات)
3. اضغط على **"أنا عميل"**
4. اضغط **"إنشاء حساب"**
5. املأ:
    - الاسم: محمد أحمد
    - الإيميل: customer@test.com
    - الهاتف: +964xxxxxxxxx
    - كلمة المرور: 123456
    - تأكيد كلمة المرور: 123456
6. اضغط **"إنشاء الحساب"**

**النتيجة المتوقعة:**

- ✓ يتم إنشاء الحساب
- ✓ يتم حفظ البيانات في Firestore (`users` collection)
- ✓ التوجه لشاشة تسجيل الدخول

---

### ✅ **السيناريو 2: تسجيل تاجر (مع رفع صور)**

1. افتح التطبيق
2. اجتاز Onboarding
3. اضغط على **"أنا تاجر"** → **"إنشاء حساب"**
4. املأ البيانات الشخصية:
    - الاسم الكامل
    - البريد الإلكتروني
    - رقم الهاتف
    - كلمة المرور وتأكيدها
5. املأ معلومات العمل:
    - اسم المتجر/المطعم
    - اختر نوع العمل (مطعم/طباخ/متجر)
    - وصف مختصر
    - العنوان
6. **(اختياري)** ارفع:
    - شعار المتجر
    - صورة الغلاف
7. اضغط **"إنشاء الحساب"**

**النتيجة المتوقعة:**

- ✓ يتم إنشاء الحساب
- ✓ يتم رفع الصور إلى Firebase Storage
- ✓ يتم حفظ البيانات + URLs في Firestore
- ✓ التحقق في Firebase Console:
    - `users` collection: بيانات المستخدم
    - `markets` collection: بيانات المتجر + URLs
    - Storage: شاهد الصور المرفوعة

---

### ✅ **السيناريو 3: تسجيل سائق (مع رفع وثائق)**

#### المرحلة 1: البيانات الشخصية

1. افتح التطبيق
2. اجتاز Onboarding
3. اضغط على **"أنا سائق"** → **"إنشاء حساب"**
4. املأ:
    - الاسم الكامل
    - البريد الإلكتروني
    - رقم الهاتف
    - كلمة المرور وتأكيدها
5. اضغط **"التالي"**

#### المرحلة 2: معلومات السيارة والوثائق

6. املأ:
    - نوع السيارة: تويوتا كورولا 2020
    - لون السيارة: أبيض
    - رقم اللوحة: بغداد - 12345
    - رقم رخصة القيادة: LIC123456
7. **(إلزامي)** ارفع:
    - رخصة القيادة (الوجه الأمامي) ✅
    - رخصة القيادة (الوجه الخلفي) ✅
    - صورة السيارة ✅
8. اضغط **"إرسال الطلب"**

**النتيجة المتوقعة:**

- ✓ يتم إنشاء الحساب
- ✓ يتم رفع 3 صور إلى Firebase Storage
- ✓ يتم حفظ البيانات + URLs في Firestore
- ✓ يظهر شاشة "طلبك قيد المراجعة"
- ✓ التحقق في Firebase Console:
    - `users` collection: بيانات المستخدم
    - `drivers` collection: بيانات السائق + URLs للوثائق
    - Storage: شاهد 3 صور في المجلدات الصحيحة

---

## 🔍 التحقق في Firebase Console

### 1️⃣ **Firestore Database:**

افتح Firebase Console → Firestore Database:

#### **users collection:**

```json
{
  "uid": "xxx",
  "name": "محمد أحمد",
  "email": "xxx@test.com",
  "phone": "+964xxx",
  "role": "customer/market/driver",
  "createdAt": "timestamp"
}
```

#### **markets collection:**

```json
{
  "uid": "xxx",
  "userId": "xxx",
  "name": "مطعم الفردوس",
  "category": "restaurant",
  "logoURL": "https://firebasestorage.../xxx.jpg",
  "coverURL": "https://firebasestorage.../xxx.jpg",
  "isVerified": false,
  ...
}
```

#### **drivers collection:**

```json
{
  "uid": "xxx",
  "userId": "xxx",
  "carModel": "تويوتا كورولا 2020",
  "licenseFrontURL": "https://firebasestorage.../xxx.jpg",
  "licenseBackURL": "https://firebasestorage.../xxx.jpg",
  "carPhotoURL": "https://firebasestorage.../xxx.jpg",
  "isVerified": false,
  ...
}
```

### 2️⃣ **Firebase Storage:**

افتح Firebase Console → Storage:

يجب أن تشاهد:

```
/markets/{marketId}/
  ├── logo/xxx.jpg
  └── cover/xxx.jpg

/drivers/{driverId}/
  ├── license/
  │   ├── front/xxx.jpg
  │   └── back/xxx.jpg
  └── car/xxx.jpg
```

---

## ❌ الأخطاء الشائعة وحلولها

### 1. **خطأ: permission-denied**

**السبب:** قواعد Firestore أو Storage غير محدثة

**الحل:**

- راجع ملف `FIRESTORE_RULES_SETUP.md`
- تأكد من نشر القواعد في Firebase Console

---

### 2. **خطأ: فشل رفع الصور**

**الأسباب المحتملة:**

- قواعد Storage غير محدثة
- لم يتم اختيار صورة
- مشكلة في الاتصال بالإنترنت

**الحل:**

- تحقق من قواعد Storage
- تأكد من اختيار صورة صالحة
- تحقق من اتصال الإنترنت

---

### 3. **الصور لا تظهر في Storage**

**السبب:** Firebase Storage غير مفعّل

**الحل:**

```
Firebase Console → Storage → Get Started
```

---

## ✅ قائمة التحقق النهائية

قبل الإعلان عن نجاح الاختبار، تأكد من:

- [ ] تسجيل العميل يعمل بنجاح
- [ ] تسجيل التاجر يعمل مع رفع الصور
- [ ] تسجيل السائق يعمل مع رفع الوثائق
- [ ] البيانات تظهر في Firestore
- [ ] الصور تظهر في Storage
- [ ] URLs محفوظة في Firestore
- [ ] شاشة "قيد المراجعة" تظهر للسائق

---

## 📊 ما تم اختباره؟

```
✅ Module 1: Authentication
   ├── Onboarding Screen
   ├── Role Selection
   ├── Customer Registration
   ├── Market Registration + Image Upload
   ├── Driver Registration + Document Upload
   ├── Firebase Firestore Integration
   ├── Firebase Storage Integration
   └── Security Rules
```

---

## 🎯 بعد الاختبار

إذا كان كل شيء يعمل ✓:

1. **انتقل إلى Module 2: Customer Module**
2. أو أخبرني بأي مشاكل واجهتك

---

**Happy Testing! 🎉**

**Version:** 0.1.1  
**Status:** Ready for Testing
