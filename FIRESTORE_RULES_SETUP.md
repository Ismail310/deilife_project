# 🔥 دليل إعداد قواعد Firestore

## ⚠️ المشكلة

إذا ظهر الخطأ التالي:

```
[cloud_firestore/permission-denied] The caller does not have permission to execute the specified operation
```

**السبب:** قواعد Firestore تمنع الكتابة والقراءة!

---

## ✅ الحل السريع

### الخطوة 1: افتح Firebase Console

1. اذهب إلى: https://console.firebase.google.com/
2. اختر مشروعك
3. من القائمة الجانبية → **Firestore Database**
4. اضغط على تبويب **Rules** (القواعد)

---

### الخطوة 2: انسخ القواعد الجديدة

احذف القواعد القديمة والصق القواعد التالية:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // USERS COLLECTION
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update, delete: if request.auth != null && request.auth.uid == userId;
    }
    
    // DRIVERS COLLECTION
    match /drivers/{driverId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }
    
    // MARKETS COLLECTION
    match /markets/{marketId} {
      allow read: if true; // الجميع يمكنهم القراءة
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }
    
    // PRODUCTS COLLECTION
    match /products/{productId} {
      allow read: if true; // الجميع يمكنهم القراءة
      allow create, update, delete: if request.auth != null;
    }
    
    // ORDERS COLLECTION
    match /orders/{orderId} {
      allow read, write: if request.auth != null;
    }
    
    // WALLETS COLLECTION
    match /wallets/{walletId} {
      allow read, write: if request.auth != null && request.auth.uid == walletId;
      
      match /transactions/{transactionId} {
        allow read, write: if request.auth != null && request.auth.uid == walletId;
      }
    }
    
    // NOTIFICATIONS COLLECTION
    match /notifications/{notificationId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

### الخطوة 3: احفظ ونشر

1. اضغط على زر **Publish** (نشر)
2. انتظر ثواني حتى يتم النشر
3. ستظهر رسالة نجاح ✓

---

## 📦 قواعد Firebase Storage

### ⚠️ مهم أيضاً!

لرفع الصور (شعارات المتاجر، وثائق السائقين)، يجب إعداد قواعد Storage:

### الخطوة 1: افتح Storage Rules

1. من Firebase Console → **Storage**
2. اضغط على تبويب **Rules**

### الخطوة 2: انسخ قواعد Storage

```javascript
rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    
    // USERS PROFILE PICTURES
    match /users/{userId}/profile/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // MARKETS (LOGO & COVER)
    match /markets/{marketId}/logo/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /markets/{marketId}/cover/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /markets/{marketId}/products/{productId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // DRIVERS (DOCUMENTS)
    match /drivers/{driverId}/license/{side}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /drivers/{driverId}/car/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### الخطوة 3: احفظ ونشر

1. اضغط على **Publish**
2. جاهز! ✓

---

## 📊 شرح القواعد

### 🔐 **Users Collection**

- ✅ أي مستخدم مسجل يمكنه قراءة بيانات المستخدمين
- ✅ يمكن للمستخدم إنشاء حسابه الخاص فقط
- ✅ يمكن للمستخدم تعديل/حذف بياناته فقط

### 🚗 **Drivers Collection**

- ✅ أي مستخدم مسجل يمكنه القراءة
- ✅ يمكن إنشاء سائق جديد
- ✅ يمكن التعديل والحذف للمستخدمين المسجلين

### 🏪 **Markets Collection**

- ✅ الجميع يمكنهم القراءة (حتى غير المسجلين)
- ✅ المستخدمون المسجلون يمكنهم الإنشاء/التعديل/الحذف

### 📦 **Products Collection**

- ✅ الجميع يمكنهم القراءة
- ✅ المستخدمون المسجلون يمكنهم الإضافة/التعديل/الحذف

### 📋 **Orders Collection**

- ✅ المستخدمون المسجلون فقط يمكنهم القراءة والكتابة

### 💰 **Wallets Collection**

- ✅ كل مستخدم يمكنه الوصول لمحفظته فقط
- ✅ المعاملات (transactions) محمية أيضاً

### 🔔 **Notifications Collection**

- ✅ المستخدمون المسجلون يمكنهم القراءة والكتابة

---

## 🧪 اختبار القواعد

بعد النشر، جرب التسجيل مرة أخرى:

```bash
flutter run
```

1. اختر "Market Partner"
2. املأ البيانات
3. ارفع الصور (اختياري)
4. اضغط "إنشاء الحساب"
5. يجب أن يعمل بنجاح ✓

---

## 🚨 ملاحظات مهمة

### **للإنتاج (Production):**

⚠️ القواعد الحالية للتطوير فقط!

للإنتاج، يجب تشديد الأمان:

```javascript
// مثال: السماح للتاجر بتعديل متجره فقط
match /markets/{marketId} {
  allow read: if true;
  allow create: if request.auth != null;
  allow update, delete: if request.auth != null 
    && get(/databases/$(database)/documents/markets/$(marketId)).data.userId == request.auth.uid;
}
```

---

## 🔄 قواعد بديلة (للتطوير السريع فقط)

إذا كنت تريد فتح كل شيء مؤقتاً للاختبار:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

⚠️ **تحذير:** لا تستخدم هذا في الإنتاج!

---

## ✅ الخلاصة

1. افتح Firebase Console
2. Firestore Database → Rules
3. الصق القواعد الجديدة من الأعلى
4. اضغط Publish
5. جرب التطبيق مرة أخرى ✓

---

## 📁 ملف القواعد

يمكنك أيضاً نسخ القواعد من ملف: `firestore.rules`

---

**🎉 الآن يجب أن يعمل التسجيل بنجاح!**

**Date:** November 7, 2025  
**Status:** ✅ Ready

