# 📦 Template طلب بدون GeoPoint (جاهز للنسخ)

## ✅ استخدم هذا Template للتجربة الآن

**لا يحتوي على GeoPoint - سيعمل 100%!**

---

## 🛍️ Order 1 - طلب توصيل

```
Collection: orders
Document ID: order_test_001
```

### **الحقول:**

```
1. orderId
   Type: string
   Value: order_test_001

2. status
   Type: string
   Value: pending

3. driverId
   Type: null
   (اختر null من القائمة!)

4. customerId
   Type: string
   Value: customer_123

5. marketId
   Type: string
   Value: market_001

6. deliveryFee
   Type: number
   Value: 15

7. subtotal
   Type: number
   Value: 60

8. total
   Type: number
   Value: 75

9. pickupAddress
   Type: string
   Value: مطعم البيك - شارع العليا، الرياض

10. deliveryAddress
    Type: string
    Value: برج الفيصلية - شارع الملك فهد، الرياض

11. paymentMethod
    Type: string
    Value: cash

12. paymentStatus
    Type: string
    Value: pending

13. createdAt
    Type: timestamp
    [اضغط Now]

14. acceptedAt
    Type: null

15. deliveredAt
    Type: null

16. customerNotes
    Type: string
    Value: من فضلك اتصل عند الوصول

17. items
    Type: array
    
    [Add item]
    Item 0:
      Type: map
      
      productId:
        Type: string
        Value: prod1
      
      name:
        Type: string
        Value: برجر دجاج
      
      quantity:
        Type: number
        Value: 2
      
      price:
        Type: number
        Value: 25
```

**⚠️ لا تضيف:**
- ~~pickupLocation~~
- ~~deliveryLocation~~

---

## 🚗 Ride Request 1 - طلب نقل

```
Collection: ride_requests
Document ID: ride_test_001
```

### **الحقول:**

```
1. rideId
   Type: string
   Value: ride_test_001

2. status
   Type: string
   Value: pending

3. driverId
   Type: null

4. customerId
   Type: string
   Value: customer_456

5. estimatedPrice
   Type: number
   Value: 45

6. distance
   Type: number
   Value: 15.5

7. estimatedDuration
   Type: number
   Value: 25

8. pickupAddress
   Type: string
   Value: مطار الملك خالد الدولي، الرياض

9. destinationAddress
   Type: string
   Value: برج المملكة، الرياض

10. paymentMethod
    Type: string
    Value: cash

11. paymentStatus
    Type: string
    Value: pending

12. createdAt
    Type: timestamp
    [Now]

13. acceptedAt
    Type: null

14. startedAt
    Type: null

15. completedAt
    Type: null

16. finalPrice
    Type: null

17. customerNotes
    Type: string
    Value: أمتعة كبيرة
```

**⚠️ لا تضيف:**
- ~~pickupLocation~~
- ~~destinationLocation~~

---

## ✅ Checklist قبل Save:

```
☑ driverId = null (وليس "null")
☑ status = "pending" (حرف صغير)
☑ الأرقام = number (وليس string)
☑ createdAt = timestamp (وليس string)
☑ لا يوجد pickupLocation
☑ لا يوجد deliveryLocation
```

---

## 🎯 بعد الحفظ:

**شغل التطبيق:**

```bash
flutter run
```

**في التطبيق:**
1. سجل دخول كسائق
2. Online
3. ✅ **الطلبات ستظهر!**

---

**هذا Template نظيف ومضمون 100%!** ✅
