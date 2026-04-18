# 🧪 Test Order للماركت

## ✅ المشكلة:

الطلب الذي أضفته لديه `status: "delivered"` لذلك يظهر فقط في تبويب **"مكتملة"**.

---

## 🎯 الحل:

### **Option 1: اختبار الطلب الموجود**

الطلب `order_test_001` موجود ولديه `status: "delivered"`

**جرب:**

1. افتح التطبيق كتاجر
2. اذهب لتبويب **"الطلبات"**
3. اذهب لتبويب **"مكتملة"** (الثالث)
4. ✅ يجب أن يظهر الطلب هناك!

---

### **Option 2: إضافة طلب جديد بحالة "pending"**

في Firestore Console، أضف طلب جديد:

```javascript
Collection: orders
Document ID: order_test_002  // اكتبه يدوياً

// الحقول:
orderId: "order_test_002"  (string)
status: "pending"  // ⚠️ مهم جداً! pending وليس delivered
marketId: "68be993c-ad74-40f7-b350-c13ce8232c34"  // ⚠️ نفس marketId السابق
customerId: "customer_456"  (string)
driverId: null  // اختر null من القائمة

items: []  // array
  [Add item] → type: map
    productId: "prod3"  (string)
    name: "شاورما"  (string)
    quantity: 1  (number)
    price: 20  (number)

subtotal: 20  (number)
deliveryFee: 10  (number)
total: 30  (number)

pickupAddress: "مطعمك"  (string)
deliveryAddress: "شارع الملك عبدالله، الرياض"  (string)

customerNotes: "بدون ثوم"  (string)

paymentMethod: "cash"  (string)
paymentStatus: "pending"  (string)

createdAt: [timestamp] ← اضغط "Now"
acceptedAt: null
deliveredAt: null
pickedUpAt: null

// Optional (يمكن تركها):
pickupLocation: null
deliveryLocation: null
```

---

### **Option 3: غيّر حالة الطلب الموجود**

في Firestore:

1. افتح `orders/order_test_001`
2. غيّر `status` من `"delivered"` إلى `"pending"`
3. احفظ
4. ارجع للتطبيق
5. ✅ سيظهر في تبويب **"جديدة"**

---

## 📋 مراحل الطلب:

| الحالة (Status) | التبويب | الوصف |
|----------------|---------|-------|
| `pending` | **جديدة** | طلب جديد للقبول |
| `accepted` | **نشطة** | تم القبول |
| `preparing` | **نشطة** | قيد التحضير |
| `ready` | **نشطة** | جاهز للاستلام |
| `picked_up` | - | السائق استلمه (لا يظهر للتاجر) |
| `delivering` | - | جاري التوصيل (لا يظهر للتاجر) |
| `delivered` | **مكتملة** | تم التسليم ✅ |

---

## 🧪 الاختبار الكامل:

### **الخطوة 1: افتح التطبيق**

```bash
flutter run
```

### **الخطوة 2: سجل دخول كتاجر**

### **الخطوة 3: تحقق من الطلبات**

#### **تبويب "جديدة":**

- يظهر الطلبات بحالة `status: "pending"`
- زر "قبول" و "رفض"

#### **تبويب "نشطة":**

- يظهر الطلبات بحالة `status: ["accepted", "preparing", "ready"]`
- أزرار التقدم

#### **تبويب "مكتملة":**

- يظهر الطلبات بحالة `status: "delivered"`
- الطلب `order_test_001` يجب أن يظهر هنا ✅

---

## ⚠️ ملاحظات مهمة:

### **1. marketId يجب أن يطابق:**

```
marketId في الطلب = uid المتجر في markets collection
```

**كيف تتحقق:**

```
1. Firestore → markets
2. افتح document متجرك
3. انسخ الـ Document ID (UID)
4. استخدمه في marketId للطلبات
```

في حالتك:

```
marketId: "68be993c-ad74-40f7-b350-c13ce8232c34"
```

### **2. Stream Error Fixed:**

✅ تم إصلاح مشكلة "Stream already listened to"

- الآن كل tab لديه Stream منفصل
- استخدام `AutomaticKeepAliveClientMixin`

### **3. الطلب الموجود (order_test_001):**

✅ يجب أن يظهر في تبويب "مكتملة"

- لأن `status: "delivered"`

---

## 🎯 التوقعات:

بعد التحديث:

```
✅ لا Stream errors
✅ تبويب "جديدة" - يعمل
✅ تبويب "نشطة" - يعمل
✅ تبويب "مكتملة" - يعرض order_test_001
✅ إذا أضفت طلب جديد بـ pending - سيظهر في "جديدة"
```

---

## 🐛 إذا لم يظهر الطلب:

### **1. تحقق من marketId:**

```
orders → order_test_001 → marketId
يجب أن يساوي
markets → [your_market] → Document ID
```

### **2. تحقق من الـ Tab الصحيح:**

- `status: "delivered"` → تبويب **"مكتملة"**
- `status: "pending"` → تبويب **"جديدة"**
- `status: "accepted"` → تبويب **"نشطة"**

### **3. أعد تشغيل التطبيق:**

```bash
# Hot Restart
R

# أو أعد التشغيل بالكامل
Ctrl+C
flutter run
```

---

**جرب الآن!** 🚀
