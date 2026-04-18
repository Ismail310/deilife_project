# 📦 كيفية إضافة المنتجات في Firebase

## 🔥 الخطوات:

### **1. افتح Firebase Console**

```
https://console.firebase.google.com/
```

### **2. اذهب إلى Firestore Database**

### **3. أنشئ Collection جديد**

- اسم Collection: `products`

### **4. أضف Document جديد**

#### **⚠️ مهم جداً:**

- ✅ استخدم **Auto-ID** أو أي ID فريد
- ✅ **يجب** أن يكون `isTodayDeal: true` لكي يظهر في Carousel
- ✅ **يجب** أن يكون `dealEndsAt` في المستقبل (ليس الماضي)

---

## 📝 البيانات المطلوبة (نسخ ولصق):

```json
{
  "productId": "prod_001",
  "marketId": "YOUR_MARKET_ID",
  "marketName": "Test Restaurant",
  "name": "Deluxe Burger Meal",
  "description": "Fresh beef burger with cheese, lettuce, and fries",
  "price": 45.00,
  "discountPercentage": 30,
  "images": [
    "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800"
  ],
  "category": "Food",
  "stock": 100,
  "isAvailable": true,
  "isTodayDeal": true,
  "isBestSeller": false,
  "isNewArrival": false,
  "isFeatured": false,
  "dealEndsAt": "2025-12-31T23:59:59.000Z",
  "salesCount": 0,
  "rating": 4.5,
  "createdAt": "2024-11-19T10:00:00.000Z",
  "updatedAt": "2024-11-19T10:00:00.000Z"
}
```

---

## 🎯 منتجات إضافية (للتجربة):

### **Product 2: Pizza**

```json
{
  "productId": "prod_002",
  "marketId": "YOUR_MARKET_ID",
  "marketName": "Test Restaurant",
  "name": "Supreme Pizza",
  "description": "Large pizza with all toppings",
  "price": 60.00,
  "discountPercentage": 25,
  "images": [
    "https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800"
  ],
  "category": "Food",
  "stock": 50,
  "isAvailable": true,
  "isTodayDeal": true,
  "isBestSeller": true,
  "isNewArrival": false,
  "isFeatured": true,
  "dealEndsAt": "2025-12-31T23:59:59.000Z",
  "salesCount": 150,
  "rating": 4.8,
  "createdAt": "2024-11-19T10:00:00.000Z",
  "updatedAt": "2024-11-19T10:00:00.000Z"
}
```

### **Product 3: Pasta**

```json
{
  "productId": "prod_003",
  "marketId": "YOUR_MARKET_ID",
  "marketName": "Test Restaurant",
  "name": "Creamy Pasta",
  "description": "Pasta with white sauce and chicken",
  "price": 35.00,
  "discountPercentage": 15,
  "images": [
    "https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800"
  ],
  "category": "Food",
  "stock": 75,
  "isAvailable": true,
  "isTodayDeal": true,
  "isBestSeller": false,
  "isNewArrival": true,
  "isFeatured": false,
  "dealEndsAt": "2025-12-31T23:59:59.000Z",
  "salesCount": 45,
  "rating": 4.3,
  "createdAt": "2024-11-19T10:00:00.000Z",
  "updatedAt": "2024-11-19T10:00:00.000Z"
}
```

---

## ✅ بعد إضافة المنتجات:

```bash
flutter run
```

### **ستظهر المنتجات في:**

1. ✅ **Today's Deals Carousel** - الصفحة الرئيسية
2. ✅ **Auto-scroll** كل 3 ثواني
3. ✅ **Countdown timer** يعد تنازلياً
4. ✅ **صور من Unsplash** جميلة ومجانية

---

## 🐛 استكشاف الأخطاء:

### **المنتجات لا تظهر؟**

**تحقق من:**

1. ✅ Collection name = `products` (بالضبط)
2. ✅ `isTodayDeal: true`
3. ✅ `dealEndsAt` في المستقبل (ليس 2024)
4. ✅ `isAvailable: true`
5. ✅ التطبيق متصل بالإنترنت
6. ✅ Firestore Rules تسمح بالقراءة

---

## 🔐 Firestore Rules (إذا لزم الأمر):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /products/{productId} {
      allow read: if true;  // السماح للجميع بقراءة المنتجات
      allow write: if request.auth != null;
    }
  }
}
```

---

## 📌 ملاحظات مهمة:

1. **لا تنسى** تغيير `YOUR_MARKET_ID` إلى ID متجر حقيقي من collection `markets`
2. **التاريخ** `dealEndsAt` يجب أن يكون في المستقبل (2025 أو أكثر)
3. **الصور** من Unsplash مجانية ولا تحتاج API key
4. **السعر** `price` رقم عشري (double)
5. **الخصم** `discountPercentage` رقم صحيح (int) من 0 إلى 100

---

**الآن أضف المنتجات وشغّل التطبيق! 🚀**
