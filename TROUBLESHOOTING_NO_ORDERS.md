# 🔧 حل مشكلة: "لا توجد طلبات متاحة"

## ❌ المشكلة:
- **طلبات التوصيل:** "لا توجد طلبات متاحة حاليا"
- **طلبات النقل:** "لا توجد طلبات نقل متاحة حاليا"

---

## 🔍 التشخيص الكامل (خطوة بخطوة)

### ✅ **الخطوة 1: تحقق من Console Logs**

شغل التطبيق وراقب الـ Console:

```bash
flutter run
```

**ابحث عن هذه الرسائل:**

#### **أ) إذا وجدت:**
```
[ERROR:flutter/runtime/...] 
Unhandled Exception: [cloud_firestore/failed-precondition] 
The query requires an index. You can create it here:
https://console.firebase.google.com/v1/r/project/...
```

**معنى هذا:** الـ Index غير موجود!

**الحل:**
1. انسخ الرابط من الرسالة
2. افتحه في المتصفح
3. Create Index
4. انتظر حتى Status: Enabled
5. أعد تشغيل التطبيق

#### **ب) إذا وجدت:**
```
[cloud_firestore/permission-denied]
```

**معنى هذا:** القواعد غير صحيحة!

**الحل:**
1. Firebase Console → Firestore → Rules
2. انسخ من `firestore.rules`
3. Publish

#### **ج) إذا لم تجد أي أخطاء:**

**معنى هذا:** البيانات في Firestore غير صحيحة!

---

### ✅ **الخطوة 2: تحقق من Firestore Indexes**

```
Firebase Console
    ↓
Firestore Database
    ↓
Indexes (تبويب)
    ↓
Composite (تبويب فرعي)
```

**يجب أن تجد:**

#### **Index 1: orders**
```
Collection: orders
Fields indexed:
  - status (Ascending)
  - driverId (Ascending)
  - createdAt (Descending)

Status: ✅ Enabled
```

#### **Index 2: ride_requests**
```
Collection: ride_requests
Fields indexed:
  - status (Ascending)
  - driverId (Ascending)
  - createdAt (Descending)

Status: ✅ Enabled
```

**⚠️ إذا كان Status = "Building":**
- انتظر 2-5 دقائق
- أعد تحميل الصفحة
- عندما يصبح "Enabled"، أعد تشغيل التطبيق

**❌ إذا لم تجدهم:**
- راجع الخطوة 3 أدناه لإنشائهم

---

### ✅ **الخطوة 3: إنشاء Indexes يدوياً**

#### **Index لـ Orders:**

```
Firebase Console → Firestore → Indexes → Create Index

┌─────────────────────────────────────────────────┐
│ Collection ID: orders                           │
├─────────────────────────────────────────────────┤
│ Fields to index:                                │
│                                                 │
│ 1. Field path:    status                        │
│    Query scope:   Collection                    │
│    Order:         Ascending                     │
│                                                 │
│ 2. Field path:    driverId                      │
│    Query scope:   Collection                    │
│    Order:         Ascending                     │
│                                                 │
│ 3. Field path:    createdAt                     │
│    Query scope:   Collection                    │
│    Order:         Descending                    │
├─────────────────────────────────────────────────┤
│ Query scope: Collection                         │
└─────────────────────────────────────────────────┘

→ Create
```

#### **Index لـ Ride Requests:**

```
نفس الخطوات لكن:
Collection ID: ride_requests

نفس الـ fields:
  - status (Ascending)
  - driverId (Ascending)
  - createdAt (Descending)
```

**⏳ انتظر حتى يصبح Status: Enabled**

---

### ✅ **الخطوة 4: تحقق من البيانات في Firestore**

#### **أ) تحقق من Orders Collection:**

```
Firebase Console → Firestore → orders
```

**افتح أي document وتحقق:**

```javascript
{
  "orderId": "order_test_001",
  
  // ✅ مهم جداً - يجب أن تكون EXACTLY هكذا:
  "status": "pending",        // ← حرف صغير! ليس "Pending"
  "driverId": null,           // ← null وليس "" أو غير موجود
  
  "customerId": "customer_123",
  "marketId": "market_001",
  
  "items": [
    {
      "productId": "prod1",
      "name": "برجر دجاج",
      "quantity": 2,
      "price": 25
    }
  ],
  
  "subtotal": 60,
  "deliveryFee": 15,
  "total": 75,
  
  "pickupAddress": "مطعم البيك - شارع العليا",
  "deliveryAddress": "برج الفيصلية",
  
  "paymentMethod": "cash",
  "paymentStatus": "pending",
  
  // ✅ مهم - يجب أن يكون Timestamp وليس String!
  "createdAt": [Timestamp - November 11, 2025 at 2:30:00 PM]
}
```

**⚠️ تحقق من:**

| الحقل | القيمة الصحيحة | ❌ خطأ شائع |
|-------|----------------|-------------|
| `status` | `"pending"` (حرف صغير) | `"Pending"` أو `"PENDING"` |
| `driverId` | `null` | `""` أو غير موجود |
| `createdAt` | Timestamp | String أو غير موجود |

#### **ب) تحقق من Ride Requests:**

```
Firebase Console → Firestore → ride_requests
```

**نفس التحقق:**
```javascript
{
  "rideId": "ride_test_001",
  
  "status": "pending",      // ← حرف صغير
  "driverId": null,         // ← null
  
  "customerId": "customer_456",
  
  "estimatedPrice": 45,
  "distance": 15.5,
  "estimatedDuration": 25,
  
  "pickupAddress": "مطار الملك خالد",
  "destinationAddress": "برج المملكة",
  
  "paymentMethod": "cash",
  "paymentStatus": "pending",
  
  "createdAt": [Timestamp]  // ← مهم!
}
```

---

### ✅ **الخطوة 5: إنشاء بيانات صحيحة**

إذا كانت بياناتك غير صحيحة، احذفها وأنشئها من جديد:

#### **طريقة سهلة - Copy/Paste:**

**1. احذف الطلبات القديمة:**
```
Firestore → orders → [احذف كل الطلبات]
Firestore → ride_requests → [احذف كل الطلبات]
```

**2. أنشئ طلب جديد (orders):**

```
Firestore → orders → Add document

Document ID: order_test_001

Fields (اضغط Add field لكل واحد):
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Field:  orderId
Type:   string
Value:  order_test_001

Field:  status
Type:   string
Value:  pending           ← تأكد: حرف صغير!

Field:  driverId
Type:   null              ← اختر null من القائمة!
Value:  (leave empty)

Field:  customerId
Type:   string
Value:  customer_123

Field:  marketId
Type:   string
Value:  market_001

Field:  items
Type:   array
Value:  [اضغط Add item]
        ┌─────────────────┐
        │ Type: map       │
        │ Fields:         │
        │   productId: prod1        │
        │   name: برجر دجاج         │
        │   quantity: 2             │
        │   price: 25               │
        └─────────────────┘

Field:  subtotal
Type:   number
Value:  60

Field:  deliveryFee
Type:   number
Value:  15

Field:  total
Type:   number
Value:  75

Field:  pickupAddress
Type:   string
Value:  مطعم البيك - شارع العليا، الرياض

Field:  deliveryAddress
Type:   string
Value:  برج الفيصلية - شارع الملك فهد، الرياض

Field:  paymentMethod
Type:   string
Value:  cash

Field:  paymentStatus
Type:   string
Value:  pending

Field:  createdAt
Type:   timestamp         ← مهم: اختر timestamp!
Value:  [اضغط "Now"]     ← سيضع الوقت الحالي

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

→ Save
```

**3. أنشئ طلب نقل (ride_requests):**

```
Firestore → ride_requests → Add document

Document ID: ride_test_001

Fields:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

rideId:              ride_test_001
status:              pending         ← حرف صغير!
driverId:            null            ← اختر null!
customerId:          customer_456

estimatedPrice:      45
distance:            15.5
estimatedDuration:   25

pickupAddress:       مطار الملك خالد الدولي، الرياض
destinationAddress:  برج المملكة، الرياض

paymentMethod:       cash
paymentStatus:       pending

createdAt:           [timestamp - Now]  ← مهم!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

→ Save
```

---

### ✅ **الخطوة 6: تأكد أنك Online في التطبيق**

```
في DriverHomeScreen:
┌─────────────────────────────────┐
│ 🟢 متصل الآن                   │
│    يمكنك استقبال الطلبات      │
│    [Switch → ON] ←             │
└─────────────────────────────────┘
```

**إذا كان Switch = OFF:**
- اضغط عليه لتفعيل Online
- سيتحول إلى أخضر

---

### ✅ **الخطوة 7: اختبر الآن**

```bash
# 1. أوقف التطبيق
Ctrl+C

# 2. شغله مرة أخرى
flutter run

# 3. في التطبيق:
- سجل دخول
- Online ← ON
- انتظر 2-3 ثواني
```

**النتيجة المتوقعة:**
```
✅ طلبات التوصيل → طلب يظهر!
✅ طلبات النقل → طلب يظهر!
```

---

## 🐛 إذا لم تظهر بعد:

### **تشخيص متقدم:**

#### **1. افتح Flutter DevTools:**

```bash
flutter run
# ثم اضغط 'd' لفتح DevTools
```

**في DevTools:**
- Network → راقب الـ requests
- ابحث عن errors

#### **2. تحقق من Firebase Console:**

```
Firestore → Data → orders

هل الطلب موجود؟
  ✅ نعم → تحقق من القيم
  ❌ لا → أنشئه من جديد
```

#### **3. أضف Logs للكود:**

افتح `driver_service.dart` وأضف print:

```dart
Stream<List<OrderModel>> getAvailableOrders() {
  return _firestore
      .collection('orders')
      .where('status', isEqualTo: 'pending')
      .where('driverId', isNull: true)
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots()
      .map((snapshot) {
        print('📦 Orders fetched: ${snapshot.docs.length}'); // ← أضف هذا
        return snapshot.docs
            .map((doc) => OrderModel.fromSnapshot(doc))
            .toList();
      });
}
```

**شغل التطبيق وراقب Console:**
```
إذا ظهر: "Orders fetched: 0"
  → البيانات غير موجودة أو غير صحيحة

إذا ظهر: "Orders fetched: 1"
  → البيانات موجودة، المشكلة في UI
```

---

## ✅ Checklist نهائي:

قبل أن تقول "لا يعمل"، تأكد من:

```
☑ القواعد منشورة في Firestore
☑ Indexes موجودة وبحالة "Enabled"
☑ الطلبات موجودة في Firestore
☑ status = "pending" (حرف صغير)
☑ driverId = null (وليس "" أو غير موجود)
☑ createdAt = Timestamp (وليس string)
☑ السائق Online في التطبيق
☑ انتظرت 2-3 ثواني بعد فتح التطبيق
☑ لا أخطاء في Console
```

---

## 📸 صورة للبيانات الصحيحة:

**في Firestore Console عند فتح الطلب:**

```
orders / order_test_001

orderId          string      "order_test_001"
status           string      "pending"           ← حرف صغير!
driverId         null        null                ← null!
customerId       string      "customer_123"
marketId         string      "market_001"
items            array       [1 item]
  0              map
    productId    string      "prod1"
    name         string      "برجر دجاج"
    quantity     number      2
    price        number      25
deliveryFee      number      15
total            number      75
pickupAddress    string      "مطعم البيك..."
deliveryAddress  string      "برج الفيصلية..."
paymentMethod    string      "cash"
paymentStatus    string      "pending"
createdAt        timestamp   November 11, 2025 at 2:30:00 PM  ← timestamp!
```

---

## 🎯 الخلاصة:

**السبب الأشهر لعدم ظهور الطلبات:**

1. **80% من الحالات:** البيانات غير صحيحة
   - `status` ليس "pending"
   - `driverId` ليس null
   - `createdAt` ليس timestamp

2. **15% من الحالات:** Index غير موجود أو Building

3. **5% من الحالات:** القواعد غير منشورة أو السائق Offline

---

**بعد تطبيق هذا الدليل، يجب أن تظهر الطلبات 100%!** ✅

إذا لم تظهر، شارك معي:
1. Screenshot من Firestore للطلب
2. Screenshot من Indexes
3. رسائل الأخطاء من Console (إن وجدت)
