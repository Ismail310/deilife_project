# 🛍️ Sample Products Data - للتجربة

## 📝 كيفية إضافة المنتجات:

### **الطريقة 1: Firebase Console (يدوياً)**

1. افتح Firebase Console
2. اذهب إلى **Firestore Database**
3. أنشئ Collection اسمها: `products`
4. أضف Documents بالبيانات التالية:

---

## 🔥 عرض اليوم 1:

```json
{
  "productId": "prod_001",
  "marketId": "market_123",
  "marketName": "amine restaurant",
  "name": "برجر لحم فاخر",
  "description": "برجر لحم بقري طازج مع الخضروات والصوصات الخاصة",
  "price": 45.00,
  "discountPrice": 31.50,
  "discountPercentage": 30,
  "images": [
    "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800"
  ],
  "category": "مطاعم",
  "stock": 50,
  "isAvailable": true,
  "isFeatured": false,
  "isBestSeller": false,
  "isNewArrival": false,
  "isTodayDeal": true,
  "featuredUntil": null,
  "dealEndsAt": "2025-11-20T23:59:59.000Z",
  "salesCount": 156,
  "rating": 4.8,
  "reviewsCount": 45,
  "viewsCount": 230,
  "createdAt": "2025-11-19T10:00:00.000Z",
  "updatedAt": "2025-11-19T10:00:00.000Z"
}
```

---

## 🔥 عرض اليوم 2:

```json
{
  "productId": "prod_002",
  "marketId": "market_123",
  "marketName": "amine restaurant",
  "name": "بيتزا مارجريتا كبيرة",
  "description": "بيتزا إيطالية أصلية بالجبن والطماطم الطازجة",
  "price": 65.00,
  "discountPrice": 39.00,
  "discountPercentage": 40,
  "images": [
    "https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800"
  ],
  "category": "مطاعم",
  "stock": 30,
  "isAvailable": true,
  "isFeatured": false,
  "isBestSeller": false,
  "isNewArrival": false,
  "isTodayDeal": true,
  "featuredUntil": null,
  "dealEndsAt": "2025-11-20T23:59:59.000Z",
  "salesCount": 98,
  "rating": 4.9,
  "reviewsCount": 32,
  "viewsCount": 180,
  "createdAt": "2025-11-19T10:00:00.000Z",
  "updatedAt": "2025-11-19T10:00:00.000Z"
}
```

---

## ⭐ الأكثر مبيعاً 1:

```json
{
  "productId": "prod_003",
  "marketId": "market_123",
  "marketName": "amine restaurant",
  "name": "شاورما دجاج",
  "description": "شاورما دجاج مع الثوم والمخللات",
  "price": 25.00,
  "discountPrice": null,
  "discountPercentage": 0,
  "images": [
    "https://images.unsplash.com/photo-1529006557810-274b9b2fc783?w=800"
  ],
  "category": "مطاعم",
  "stock": 100,
  "isAvailable": true,
  "isFeatured": false,
  "isBestSeller": true,
  "isNewArrival": false,
  "isTodayDeal": false,
  "featuredUntil": null,
  "dealEndsAt": null,
  "salesCount": 450,
  "rating": 4.7,
  "reviewsCount": 120,
  "viewsCount": 890,
  "createdAt": "2025-11-15T10:00:00.000Z",
  "updatedAt": "2025-11-19T10:00:00.000Z"
}
```

---

## 💎 منتج مميز 1:

```json
{
  "productId": "prod_004",
  "marketId": "market_123",
  "marketName": "amine restaurant",
  "name": "وجبة ستيك مشوي",
  "description": "ستيك لحم مشوي فاخر مع البطاطس والخضار",
  "price": 120.00,
  "discountPrice": 96.00,
  "discountPercentage": 20,
  "images": [
    "https://images.unsplash.com/photo-1588168333986-5078d3ae3976?w=800"
  ],
  "category": "مطاعم",
  "stock": 25,
  "isAvailable": true,
  "isFeatured": true,
  "isBestSeller": false,
  "isNewArrival": false,
  "isTodayDeal": false,
  "featuredUntil": "2025-12-31T23:59:59.000Z",
  "dealEndsAt": null,
  "salesCount": 78,
  "rating": 4.9,
  "reviewsCount": 34,
  "viewsCount": 456,
  "createdAt": "2025-11-18T10:00:00.000Z",
  "updatedAt": "2025-11-19T10:00:00.000Z"
}
```

---

## 🆕 منتج جديد 1:

```json
{
  "productId": "prod_005",
  "marketId": "market_123",
  "marketName": "amine restaurant",
  "name": "باستا كاربونارا",
  "description": "باستا إيطالية بالكريمة واللحم المقدد",
  "price": 55.00,
  "discountPrice": null,
  "discountPercentage": 0,
  "images": [
    "https://images.unsplash.com/photo-1612874742237-6526221588e3?w=800"
  ],
  "category": "مطاعم",
  "stock": 40,
  "isAvailable": true,
  "isFeatured": false,
  "isBestSeller": false,
  "isNewArrival": true,
  "isTodayDeal": false,
  "featuredUntil": null,
  "dealEndsAt": null,
  "salesCount": 12,
  "rating": 4.6,
  "reviewsCount": 5,
  "viewsCount": 89,
  "createdAt": "2025-11-19T08:00:00.000Z",
  "updatedAt": "2025-11-19T10:00:00.000Z"
}
```

---

## 📝 ملاحظات مهمة:

### **التواريخ:**

- استخدم تاريخ اليوم + 1 يوم لـ `dealEndsAt` لترى العداد يعمل
- مثال: إذا اليوم 19 نوفمبر → ضع 20 نوفمبر

### **الصور:**

- استخدمت Unsplash (مجاني)
- يمكنك تغيير الروابط
- أو رفع صورك الخاصة

### **marketId:**

- غيّر `market_123` إلى ID المتجر الحقيقي عندك
- أو ضعه كما هو للتجربة

---

## 🚀 بعد إضافة البيانات:

```bash
flutter run
```

**ستري:**

- 🔥 عروض اليوم (2 منتجات)
- ⭐ الأكثر مبيعاً (1 منتج) - قريباً
- 💎 منتجات مميزة (1 منتج) - قريباً
- 🆕 منتجات جديدة (1 منتج) - قريباً

---

## 💡 نصيحة:

للتجربة السريعة، أضف على الأقل:

- ✅ 2-3 منتجات بـ `isTodayDeal: true`
- ✅ ضع `dealEndsAt` = غداً
- ✅ ضع صور من Unsplash

**ثم جرّب التطبيق! 🎉**
