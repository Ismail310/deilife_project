# ⚡ إصلاح سريع - أخطاء Firestore

## ❌ الأخطاء:

1. **طلبات النقل:** `permission-denied`
2. **طلبات التوصيل:** `requires an index`

---

## ✅ الحل السريع (3 خطوات):

### **الخطوة 1: تحديث القواعد**

```
1. Firebase Console
2. Firestore Database → Rules
3. انسخ من ملف: firestore.rules
4. Publish
```

**أو انسخ هذا:**
```javascript
// أضف هذه القاعدة للقواعد الموجودة:
match /ride_requests/{rideId} {
  allow read, write: if request.auth != null;
}
```

---

### **الخطوة 2: إنشاء Index من رسالة الخطأ**

**في Console عند تشغيل التطبيق:**

```
[ERROR] The query requires an index. You can create it here:
https://console.firebase.google.com/v1/r/project/...
                                    ↑
                                انسخ هذا الرابط
```

**الخطوات:**
```
1. انسخ الرابط من رسالة الخطأ
2. افتحه في المتصفح
3. Create Index
4. انتظر حتى يصبح "Enabled" (1-5 دقائق)
```

---

### **الخطوة 3: إنشاء Index يدوياً (إذا لم يظهر رابط)**

```
Firebase Console → Firestore → Indexes → Create Index

Collection:     orders
Fields:
  - status      (Ascending)
  - driverId    (Ascending)
  - createdAt   (Descending)

Query scope:   Collection

→ Create
```

**كرر نفس الشيء لـ:**
```
Collection:     ride_requests
Fields:
  - status      (Ascending)
  - driverId    (Ascending)
  - createdAt   (Descending)
```

---

## ✅ اختبر الآن:

```bash
flutter run
```

**في التطبيق:**
- سجل دخول
- Online
- ✅ يجب أن تظهر الطلبات!

---

## 🐛 إذا لم يعمل:

**تحقق من:**

1. **القواعد منشورة؟**
   ```
   Firestore → Rules → "Last published: ..."
   ```

2. **الـ Indexes بحالة Enabled؟**
   ```
   Firestore → Indexes → Status: Enabled ✅
   ```

3. **البيانات صحيحة؟**
   ```
   orders → status: "pending"
   orders → driverId: null
   ```

4. **أنت Online؟**
   ```
   في التطبيق → Switch → متصل الآن
   ```

---

**📖 للتفاصيل:** راجع [FIRESTORE_INDEX_SETUP.md](file:///e:/13_projects/feleife_app_project/FIRESTORE_INDEX_SETUP.md)
